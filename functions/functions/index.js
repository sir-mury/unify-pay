/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const {setGlobalOptions} = require("firebase-functions");
const {onRequest} = require("firebase-functions/https");
const logger = require("firebase-functions/logger");

// import firestore
// ✅ Correct way for modern Admin SDK
const {initializeApp} = require("firebase-admin/app");
const {
  getFirestore,
  FieldValue,
  Timestamp,
} = require("firebase-admin/firestore");

initializeApp();
const db = getFirestore();

// install base58
// const BASE58 = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
// const baseX = require("base-x").default;
// const bs58 = baseX(BASE58);

// solana imports
const {findReference, FindReferenceError} = require("@solana/pay");
const {
  PublicKey,
  Keypair,
  Connection,
  clusterApiUrl,
  Transaction,
} = require("@solana/web3.js");
const BigNumber = require("bignumber.js");
const {
  createTransferCheckedInstruction,
  getAssociatedTokenAddress,
  getMint,
} = require("@solana/spl-token");
const connection = new Connection(clusterApiUrl("devnet"), "confirmed");

// express imports
const express = require("express");
const axios = require("axios");
const {json} = require("body-parser");
const cors = require("cors");
// const { Timestamp } = require('firebase-admin/firestore')

const app = express();

app.use(cors({origin: true}));
app.use(json());

const BASE_URL = process.env.CMC_BASE_URL;
const API_KEY = process.env.CMC_API_KEY;
const MINT_ADDRESS_DEV = process.env.MINT_ADDRESS_DEV;
const IMAGE_LINK = process.env.IMAGE_LINK;
// const MINT_ADDRESS_PROD = process.env.MINT_ADDRESS_PROD;

// endpoint 1, get conversion from coin market
app.get("/api/convert", async (req, res) => {
  req.params = {
    amount: req.query.amount,
    id: "2819",
    convert: "USDC",
  };
  try {
    const response = await axios.get(BASE_URL, {
      params: req.params,
      headers: {"X-CMC_PRO_API_KEY": API_KEY},
    });

    if (response.status == 200) {
      return res.status(200).send(response.data);
    } else {
      return res
          .status(response.status)
          .send({error: "Error fetching conversion data"});
    }
  } catch (error) {
    logger.error("Error fetching conversion data:", error);
    return res.status(500).send({error: "Internal Server Error"});
  }
});

// endpoint 2, generate solana pay payment link
app.post("/api/generate_payment_url", async (req, res) => {
  const {recipient, amountUsdc, reference, label, message, amountNgn, id} =
    req.body;

  try {
    const generateCustomID = () => {
      const letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
      const numbers = "0123456789";
      const allChars = letters + numbers;

      // Helper to get random characters from a string
      const getRandomChars = (source, length) => {
        let result = "";
        for (let i = 0; i < length; i++) {
          const randomIndex = Math.floor(Math.random() * source.length);
          result += source.charAt(randomIndex);
        }
        return result;
      };

      const firstPart = getRandomChars(numbers, 8); // e.g., "57291034"
      const secondPart = getRandomChars(allChars, 8); // e.g., "A7Z9KM2L"

      return `SOL-${firstPart}-${secondPart}`;
    };

    const generatedReference = Keypair.generate().publicKey;

    // let referencePublicKey = new PublicKey(reference)
    // let generatedReferencePublicKey = new PublicKey(generatedReference)

    const actualReference = reference ?
      new PublicKey(reference) :
      new PublicKey(generatedReference);

    const params = new URLSearchParams({
      amount: amountUsdc.toString(),
      reference: actualReference.toString(),
      label: label ? label : "Unify Pay",
      message: message ? message : "Payment for services",
      recipient: recipient,
    });

    const apiBase = `${process.env.BASE_URL}/api/pay`;
    const fullApiUrl = `${apiBase}?${params.toString()}`;

    const finalUrl = `solana:${encodeURIComponent(fullApiUrl)}`;

    // console.log('Generated Payment URL:', finalUrl)

    const convertedUrl = new URL(fullApiUrl);
    // save transaction into firestore database
    try {
      // let id = generateCustomID()
      await db
          .collection("transactions")
          .doc(id)
          .set(
              {
                id: id,
                amountUsdc: parseFloat(amountUsdc),
                amountNgn: amountNgn ? parseFloat(amountNgn) : 0.0,
                customID: generateCustomID(),
                reference: convertedUrl.searchParams.get("reference"),
                message: message ? message : "",
                paymentStatus: "pending",
                createdAt: FieldValue.serverTimestamp(),
                processedAt: null,
              },
              {merge: true},
          );
    } catch (error) {
      logger.error("Error saving transaction to Firestore:", error);
      return res
          .status(500)
          .send({error: "Error saving transaction to database"});
    }

    return res.status(200).send({paymentLink: finalUrl.toString()});
  } catch (error) {
    logger.error("Error generating payment link:", error);
    return res.status(500).send({error: "Internal Server Error"});
  }
});

// endpoint 3: Verify transaction from reference provided
app.post("/api/verify_transaction", async (req, res) => {
  const {reference} = req.body;

  try {
    const signatureInfo = await findReference(
        connection,
        new PublicKey(reference),
        {
          finality: "confirmed",
        },
    );

    // 2. NOW you have the real signature!
    const signature = signatureInfo.signature;
    console.log("Found Signature:", signature);

    const config = {
      commitment: "finalized",
      maxSupportedTransactionVersion: 0,
    };

    const transaction = await connection.getTransaction(signature, config);
    if (transaction) {
      // fetch transaction details from firestore
      const snapshot = await db
          .collection("transactions")
          .where("reference", "==", reference)
          .get();
      if (!snapshot.empty) {
        const doc = snapshot.docs[0];
        await doc.ref.update({
          paymentStatus: "completed",
          processedAt: transaction.blockTime ?
            Timestamp.fromMillis(transaction.blockTime) :
            FieldValue.serverTimestamp(),
        });

        const data = snapshot.docs[0].data();

        const paymentModel = {
          amountUsdc: data["amountUsdc"] ? data["amountUsdc"] : 0.0,
          amountNgn: data["amountNgn"] ? data["amountNgn"] : 0.0,
          reference: reference,
          message: data["message"] ? data["message"] : "",
          customID: data["customID"] ? data["customID"] : "",
          paymentStatus: "completed",
          createdAt: data["createdAt"],
          processedAt: transaction.blockTime ?
            Timestamp.fromMillis(transaction.blockTime) :
            FieldValue.serverTimestamp(),
        };
        return res
            .status(200)
            .send({verified: true, transaction: paymentModel});
      } else {
        return res.status(404).send({
          verified: false,
          error: "Error retrieving transaction from database",
        });
      }
    } else {
      return res
          .status(404)
          .send({verified: false, error: "Transaction not found"});
    }
  } catch (error) {
    if (error instanceof FindReferenceError) {
      return res
          .status(404)
          .send({verified: false, error: "Transaction not on Chain"});
    }
    logger.error("Error verifying transaction:", error);
    return res.status(500).send({error: "Internal Server Error"});
  }
});

// endpoint 4: generate payment link for transaction request

// endpoint 5: using transacton request to complete payment
app.get("/api/pay", async (req, res) => {
  // code here
  res.status(200).json({
    label: "Unify Pay",
    icon: IMAGE_LINK, // Must be a valid image URL
  });
});

app.post("/api/pay", async (req, res) => {
  // code here
  try {
    const {account} = req.body; // The user's wallet address

    const amount = req.query.amount;
    const recipient = req.query.recipient;
    if (!account || !amount || !recipient) {
      if (!account) {
        logger.error("Missing account");
      }
      if (!amount) {
        logger.error("Missing amount");
      }
      if (!recipient) {
        logger.error("Missing recipient");
      }
      return res
          .status(400)
          .json({error: "Missing account or amount or recipient"});
    }

    const customer = new PublicKey(account);
    const reference = new PublicKey(req.query.reference); // Passed in QR URL

    // 1. Get Mint info to find decimals (USDC is 6)
    const mintInfo = await getMint(connection, new PublicKey(MINT_ADDRESS_DEV));
    const amountNumber = new BigNumber(parseFloat(amount));
    const decimals = mintInfo.decimals;
    const TEN = new BigNumber(10);
    const totalAmount = amountNumber
        .times(TEN.pow(decimals))
        .integerValue(BigNumber.ROUND_FLOOR);

    const MERCHANT_WALLET = new PublicKey(
        // Example merchant wallet
        recipient,
    );

    const DEVNET_USDC_MINT = new PublicKey(MINT_ADDRESS_DEV);

    // 2. Find Associated Token Accounts (ATA)
    const customerATA = await getAssociatedTokenAddress(
        new PublicKey(MINT_ADDRESS_DEV),
        customer,
    );
    const merchantATA = await getAssociatedTokenAddress(
        new PublicKey(MINT_ADDRESS_DEV),
        MERCHANT_WALLET,
    );

    // 3. Create Transfer Instruction
    const transferInstruction = createTransferCheckedInstruction(
        customerATA, // From
        DEVNET_USDC_MINT, // Mint
        merchantATA, // To
        customer, // Owner
        totalAmount, // Amount in atoms
        decimals, // 6
    );

    // 4. IMPORTANT: Add the reference key to the instruction keys
    // This allows you to find the transaction later
    transferInstruction.keys.push({
      pubkey: reference,
      isWritable: false,
      isSigner: false,
    });

    // 5. Build Transaction
    const transaction = new Transaction();
    const {blockhash} = await connection.getLatestBlockhash();
    transaction.recentBlockhash = blockhash;
    transaction.feePayer = customer;
    transaction.add(transferInstruction);

    // 6. Serialize and send back
    const serializedTransaction = transaction.serialize({
      requireAllSignatures: false,
      verifySignatures: false,
    });
    const base64Transaction = serializedTransaction.toString("base64");

    res.status(200).json({
      transaction: base64Transaction,
      message: "Paying for General Consultation",
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({error: "Failed to create transaction"});
  }
});

// For cost control, you can set the maximum number of containers that can be
// running at the same time. This helps mitigate the impact of unexpected
// traffic spikes by instead downgrading performance. This limit is a
// per-function limit. You can override the limit for each function using the
// `maxInstances` option in the function's options, e.g.
// `onRequest({ maxInstances: 5 }, (req, res) => { ... })`.
// NOTE: setGlobalOptions does not apply to functions using the v1 API. V1
// functions should each use functions.runWith({ maxInstances: 10 }) instead.
// In the v1 API, each function can only serve one request per container, so
// this will be the maximum concurrent request count.
setGlobalOptions({maxInstances: 5});

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });

exports.api = onRequest(app);
