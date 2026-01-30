import 'dart:async';
import 'dart:math';

// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/route_manager.dart';
import 'package:get/state_manager.dart';
import 'package:unify_pay/constants/payment_status.dart';
// import 'package:unify_pay/constants/payment_status.dart';
import 'package:unify_pay/models/currency_converter.dart';
import 'package:unify_pay/models/payment_model.dart';
import 'package:unify_pay/models/payment_url_model.dart';
import 'package:unify_pay/pages/payment_success_page.dart';
import 'package:unify_pay/services/api_services.dart';

class PaymentController extends GetxController {
  RxString serviceDescription = "".obs;
  RxString amount = "0.0".obs;
  RxString usdcAmount = "0.0".obs;
  RxString paymentUrl = "".obs;
  RxString linkID = "".obs;
  Rx<CurrencyConversion> currency = CurrencyConversion(
    originalCurrency: "NGN",
    newCurrency: "USDC",
    inputAmount: 0,
    conversionAmount: 0,
    timestamp: DateTime.now(),
  ).obs;

  RxBool isRun = false.obs;
  RxBool isLoading = false.obs;
  Rx<PaymentModel> payment = PaymentModel().obs;
  Rx<PaymentModel> newPay = PaymentModel().obs;

  Map<String, dynamic> payDetails = {
    "id": "",
    "reference": "8QheZLkt7BEHRoW2oMSuqqEkxzmv92bZHRWJEQPMh33a",
    "customID": "SOL-13877551-6HWZMP99",
    "createdAt": Timestamp(1769337099, 832000000),
    "processedAt": Timestamp(1769337, 143000000),
    "paymentStatus": PaymentStatus.confirmed,
    "amountNgn": 2400,
    "amountUsdc": 1.7014799999999999,
    "message": "Payment for Lab test",
  };

  Rx<PaymentModel> get somePay => PaymentModel.fromJson(payDetails).obs;

  Duration duration = Duration(hours: 1);

  @override
  onReady() async {
    await getCurrencyConversion();
    print("currency value: ${currency.value}");

    Timer.periodic(duration, (timer) async {
      await getCurrencyConversion();
    });

    super.onReady();
  }

  //run function on first open of scan qr page
  Future<void> run() async {
    if (linkID.value.isEmpty) {
      await generateQrCode();
    } else {
      null;
    }
  }

  //verify Solana transaction
  Future verifyTransaction() async {
    PaymentModel? response = await ApiServices().verifyTransaction(
      extractReferenceFromUrl(paymentUrl.value),
    );
    if (response == null) {
      print("Transaction verification failed");
      mySnackBar(
        title: "Error",
        message: "Transaction Not Verified",
        color: Colors.red[300],
        textColor: Colors.white,
      );
    } else {
      debugPrint("response: ${response.runtimeType}");
      newPay.value = response;
      // debugPrint("Transaction Verified: ${payment.value.paymentStatus}");
      mySnackBar(
        title: "Success",
        message: "Transaction Verified",
        color: Colors.green[600],
        textColor: Colors.white,
      );
      Get.offAll(() => PaymentSuccessPage());
    }
  }

  //helper function to extract reference from payment URL
  String extractReferenceFromUrl(String url) {
    String linkPart = url.replaceFirst("solana:", "");

    String decodedUrl = Uri.decodeComponent(linkPart);

    Uri uri = Uri.parse(decodedUrl);

    return uri.queryParameters["reference"].toString();
  }

  //get currency conversion
  Future<void> getCurrencyConversion() async {
    currency.value =
        (await ApiServices().convertNGNToUSDT(1)) ?? currency.value;
  }

  //calculate USDC equivalent
  void calculateUsdcEquivalent() {
    usdcAmount.value =
        (double.parse(amount.value) * currency.value.conversionAmount)
            .toString();
    // print("USDC Amount: ${usdcAmount.value}");
  }

  //generate QR Code
  Future generateQrCode() async {
    isLoading.value = true;
    Map<String, dynamic>? response = await ApiServices().getPaymentUrl(
      PaymentUrlModel(
        recipientAddress: dotenv.env["RECIPIENT_ADDRESS"] ?? "",
        amountNgn: amount.value,
        amountUsdc: usdcAmount.value,
        message: "Payment for ${serviceDescription.value}",
      ),
    );
    String? url = response?['response'];

    // print("link id: ${response?['id']}");

    if (paymentUrl.value.toLowerCase() == 'failed' || url!.isEmpty) {
      paymentUrl.value = "";
      print("Failed to generate payment URL");
      mySnackBar(
        title: "Error",
        message: "Failed to generate payment URL",
        color: Colors.red[300],
        textColor: Colors.white,
      );
      isLoading.value = false;
      // Get.close(1);
    } else {
      paymentUrl.value = url;
      linkID.value = response?['id'] ?? "";
      isLoading.value = false;
      // Get.close(1);
      //print("Payment URL: ${paymentUrl.value}");
    }
  }

  //regenerate link
  Future regenerateQrCode() async {
    isLoading.value = true;
    Map<String, dynamic>? response = await ApiServices().getPaymentUrl(
      PaymentUrlModel(
        recipientAddress: dotenv.env["RECIPIENT_ADDRESS"] ?? "",
        amountNgn: amount.value,
        amountUsdc: usdcAmount.value,
        message: "Payment for ${serviceDescription.value}",
      ),
      id: linkID.value,
    );
    String? url = response?['response'];

    if (paymentUrl.value.toLowerCase() == 'failed' || url!.isEmpty) {
      paymentUrl.value = "";
      print("Failed to generate payment URL");
      mySnackBar(
        title: "Error",
        message: "Failed to generate payment URL",
        color: Colors.red[300],
        textColor: Colors.white,
      );
      isLoading.value = false;
      // Get.close(1);
    } else {
      paymentUrl.value = url;
      linkID.value = response?['id'] ?? "";
      isLoading.value = false;
      // Get.close(1);
      //print("Payment URL: ${paymentUrl.value}");
    }
  }

  //generate transaction reference
  static String generateCustomID() {
    Random random = Random();
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const allChars = letters + numbers;

    String generateNumbers(int length) {
      return String.fromCharCodes(
        Iterable.generate(
          length,
          (_) => numbers.codeUnitAt(random.nextInt(numbers.length)),
        ),
      );
    }

    String generateLetters(int length) {
      return String.fromCharCodes(
        Iterable.generate(
          length,
          (_) => allChars.codeUnitAt(random.nextInt(allChars.length)),
        ),
      );
    }

    final firstPart = generateNumbers(8); // e.g., 898733
    final secondPart = generateLetters(8); // e.g., KMB676

    return 'SOL-$firstPart-$secondPart';
  }

  void mySnackBar({
    Color? color,
    String? title,
    String? message,
    Color? textColor,
  }) {
    double screenHeight = Get.height;
    double screenWidth = Get.width;
    Get.snackbar(
      colorText: textColor ?? Colors.white,
      title ?? "",
      message ?? "",
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 1, milliseconds: 800),
      forwardAnimationCurve: Curves.decelerate,
      reverseAnimationCurve: Curves.easeOut,
      backgroundColor: color ?? Colors.white,
      margin: EdgeInsets.only(
        left: screenWidth * 0.08,
        right: screenWidth * 0.08,
        bottom: screenHeight * 0.08,
      ),
    );
  }
}
