import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:unify_pay/controllers/payment_controller.dart';
import 'package:unify_pay/services/printing_services.dart';
import 'package:unify_pay/widgets/buttons.dart';

class ReceiptPage extends StatelessWidget {
  final pw.Document doc;
  const ReceiptPage({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    PaymentController paymentController = Get.find<PaymentController>();
    double selectedWidth({required double width}) {
      return (screenWidth - screenWidth * width) / 2;
    }

    // double screenHeight = MediaQuery.of(context).size.height;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Scaffold(
            body: ListView(
              padding: EdgeInsets.all(32),
              children: [
                Container(
                  // height: screenHeight,
                  width: screenWidth * 0.60,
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
        } else if (constraints.maxWidth > 600 && constraints.maxWidth <= 1200) {
          return Scaffold(
            body: ListView(
              padding: EdgeInsets.all(32),
              children: [
                Container(
                  // height: screenHeight * 0.85,
                  // width: screenWidth * 0.60,
                  margin: EdgeInsets.symmetric(
                    horizontal: selectedWidth(width: 0.80),
                  ),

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
                  // height: screenHeight * 0.85,
                  // width: screenWidth * 0.60,
                  margin: EdgeInsets.symmetric(
                    horizontal: selectedWidth(width: 0.50),
                  ),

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
    );
  }

  List<Widget> buildChildren(
    BuildContext context,
    PaymentController paymentController,
  ) {
    double screenWidth = MediaQuery.of(context).size.width;
    double selectedWidth({required double width}) {
      return (screenWidth - screenWidth * width) / 2;
    }

    PdfPageFormat previewFormat = PrintingServices().pdfPageFormat;

    return [
      SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        width: screenWidth * 0.60,
        child: PdfPreview(
          shouldRepaint: true,
          build: (PdfPageFormat format) async => doc.save(),
          allowPrinting: true,
          allowSharing: true,
          initialPageFormat: previewFormat,
          canChangePageFormat: true,
          pageFormats: const {
            'Roll 80mm': PdfPageFormat.roll80,
            'A4': PdfPageFormat.a4,
            'Letter': PdfPageFormat.letter,
          },
          onPageFormatChanged: (value) {
            previewFormat = value;
          },
          actionBarTheme: PdfActionBarTheme(
            backgroundColor: Colors.green.shade600,
            iconColor: Colors.white,
          ),
        ),
      ),
      // Add more receipt details here using paymentController.newPay
      SizedBox(height: 16),
      PrimaryButton(
        text: "Go back",
        color: Colors.green.shade600,
        onPressed: () {
          Get.back();
        },
      ),
    ];
  }

  Widget buildFauxReceipt() {
    return SizedBox(
      height: 800,
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 200,
            color: Colors.grey.shade200,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "assets/images/logo.png",
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Unify Pay",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  "Transforming HealthCare Payments",
                  style: TextStyle(fontSize: 6, fontWeight: FontWeight.normal),
                ),
                SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Payment Receipt".toUpperCase(),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Divider(thickness: 1, color: Colors.grey.shade400),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "PatientID:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Date:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8),
            color: Colors.green.shade200,
            height: 20,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Service Description",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Amount",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Divider(thickness: 1, color: Colors.grey.shade400),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total Paid(NGN)",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Amount",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(16),
              color: Colors.grey.shade200,
            ),
            padding: EdgeInsets.symmetric(horizontal: 20),
            // height: 20,
            width: double.infinity,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                          "Settlement Details\n(Solana Network)",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "@ 1NGN = 0.0025 USDC",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          "Settled Amount",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "20.00 USDC",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Reference",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "uihsuhcuihusahuihasuuichwuhu29832hucdiuwhu",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
