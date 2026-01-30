import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:unify_pay/constants/payment_status.dart';
import 'package:unify_pay/controllers/payment_controller.dart';
import 'package:unify_pay/models/payment_model.dart';
import 'package:unify_pay/pages/home_page.dart';
import 'package:unify_pay/services/printing_services.dart';
import 'package:unify_pay/widgets/buttons.dart';

class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    PaymentController paymentController = Get.find<PaymentController>();
    double screenWidth = MediaQuery.of(context).size.width;

    double selectedWidth({required double width}) {
      return (screenWidth - screenWidth * width) / 2;
    }

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return Scaffold(
              body: ListView(
                padding: EdgeInsets.all(32),
                children: [
                  Container(
                    // height: screenHeight,
                    width: screenWidth * 0.40,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.3),
                          spreadRadius: 4,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: buildChildren(context, paymentController),
                    ),
                  ),
                ],
              ),
            );
          } else if (constraints.maxWidth > 600 &&
              constraints.maxWidth <= 1200) {
            return Scaffold(
              body: ListView(
                padding: EdgeInsets.all(32),
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: selectedWidth(width: 0.80),
                    ),
                    // constraints: BoxConstraints(
                    //   maxWidth: screenWidth * 0.20,
                    //   minWidth: screenWidth * 0.20,
                    // ),
                    // // height: screenHeight * 0.85,
                    // width: screenWidth * 0.20,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.3),
                          spreadRadius: 4,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: buildChildren(context, paymentController),
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return Scaffold(
              body: ListView(
                padding: EdgeInsets.all(32),
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: selectedWidth(width: 0.50),
                    ),
                    // constraints: BoxConstraints(
                    //   maxWidth: screenWidth * 0.20,
                    //   minWidth: screenWidth * 0.20,
                    // ),
                    // // height: screenHeight * 0.85,
                    // width: screenWidth * 0.20,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.3),
                          spreadRadius: 4,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: buildChildren(context, paymentController),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  List<Widget> buildChildren(
    BuildContext context,
    PaymentController paymentController,
  ) {
    String text = "Transactions are settled on the Solana blockchain network";
    String formateDate(Timestamp dateTime) {
      DateTime dt = dateTime.toDate();
      String formattedDateTime = "";

      formattedDateTime = DateFormat("MMM d, y - HH:mm").format(dt);
      return formattedDateTime;
    }

    String handlePayment(PaymentStatus status) {
      String returnedStatus = "";
      if (status == PaymentStatus.confirmed) {
        returnedStatus = "Confirmed";
      } else if (status == PaymentStatus.processing) {
        returnedStatus = "Processing";
      } else {
        returnedStatus = "Failed";
      }
      return returnedStatus;
    }

    List<String> labels = [
      "Service",
      "Total Amount(NGN)",
      "Total Amount(USDC)",
      "Custom ID",
      "Created At",
      "Processed At",
      "Status",
      "Reference",
    ];
    return [
      const SizedBox(height: 16),
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(70),
          color: Colors.green.shade100,
        ),
        padding: EdgeInsets.all(12),
        child: Icon(Icons.check_circle, size: 72, color: Colors.green.shade600),
      ),
      const SizedBox(height: 16),
      Text(
        "Payment Received Successfully",
        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 4),
      Text(
        "The funds have been secured and confirmed on the network",
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade400,
        ),
      ),
      const SizedBox(height: 32),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          color: Colors.grey.shade50,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              spreadRadius: 4,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      "Transaction Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () async {
                        PrintingServices printingServices = PrintingServices();
                        final doc = await printingServices.createDocument();
                        printingServices.previewDocument(doc);
                      },
                      style: TextButton.styleFrom(
                        elevation: 0,
                        overlayColor: Colors.green.shade800,
                        // foregroundColor: Colors.red,
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.print_outlined,
                            color: Colors.green.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Print Receipt",
                            style: TextStyle(
                              color: Colors.green.shade600,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.grey.shade300),
            const SizedBox(height: 8),
            Obx(() {
              PaymentModel? paymentModel = paymentController.newPay.value;

              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[0],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          paymentModel.message ?? "message",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[1],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "NGN${paymentModel.amountNgn}",
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[2],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "${paymentModel.amountUsdc}USDC",
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                "@${paymentController.currency.value.conversionAmount.toStringAsFixed(4)} USDC/NGN",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blueGrey,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[3],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          paymentModel.customID ?? "customID",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[4],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "${formateDate(paymentModel.createdAt!)} WAT",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[5],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "${formateDate(paymentModel.processedAt!)} WAT",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[6],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color:
                              paymentModel.paymentStatus ==
                                  PaymentStatus.confirmed
                              ? Colors.green.shade100
                              : Colors.amber.shade100,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 16,
                              color:
                                  paymentModel.paymentStatus ==
                                      PaymentStatus.confirmed
                                  ? Colors.green.shade800
                                  : Colors.amber.shade800,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              handlePayment(paymentModel.paymentStatus!),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          labels[7],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            paymentModel.reference ?? "reference",
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
      const SizedBox(height: 28),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: PrimaryButton(
          color: Colors.green.shade600,
          text: 'Create New Payment',
          icon: Icons.add,
          onPressed: () {
            Get.offAll(() => HomePage());
          },
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: PrimaryButton(
          text: 'Return to Home',
          icon: null,
          onPressed: () {
            Get.offAll(() => HomePage());
          },
          color: Colors.grey.shade100,
          textColor: Colors.black,
        ),
      ),
      const SizedBox(height: 16),
      Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.blueGrey.shade300,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    ];
  }
}
