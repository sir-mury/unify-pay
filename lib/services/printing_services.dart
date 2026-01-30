import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:unify_pay/constants/payment_status.dart';
import 'package:unify_pay/controllers/payment_controller.dart';
import 'package:unify_pay/models/payment_model.dart';

class PrintingServices {
  final PdfPageFormat pdfPageFormat = PdfPageFormat.roll80;

  // Add your printing related methods here

  Future<pw.Document> createDocument() async {
    PaymentController paymentController = Get.find<PaymentController>();

    PaymentModel payment = paymentController.newPay.value;

    final doc = pw.Document();

    String formatDate(Timestamp dateTime) {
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

    final image = await imageFromAssetBundle('assets/images/logo.png');

    final lato = await fontFromAssetBundle("fonts/Lato-Regular.ttf");

    double headerFontSize = 6;
    double textfontSize = 5;

    doc.addPage(
      pw.Page(
        pageFormat: pdfPageFormat,
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Center(
                child: pw.Container(
                  width: 100,
                  color: PdfColor.fromHex("#f5f5f5"),
                  child: pw.Column(
                    // crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Image(
                            image,
                            width: 20,
                            height: 20,
                            fit: pw.BoxFit.contain,
                          ),
                          pw.SizedBox(width: 4),
                          pw.Text(
                            "Unify Pay",
                            style: pw.TextStyle(
                              fontSize: 11,
                              fontWeight: pw.FontWeight.bold,
                              font: lato,
                            ),
                          ),
                        ],
                      ),
                      pw.Text(
                        "Transforming Health Care Payments",
                        style: pw.TextStyle(
                          fontSize: 6,
                          fontWeight: pw.FontWeight.normal,
                          font: lato,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Align(
                alignment: pw.Alignment.center,
                child: pw.Text(
                  "Payment Receipt".toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 8,
                    font: lato,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              // pw.SizedBox(height: 1),
              pw.Divider(
                thickness: 1,
                height: 8,
                color: PdfColor.fromInt(0xFFEEEEEE),
              ),
              pw.Container(
                width: double.infinity,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: PdfColor.fromInt(0xFFBDBDBD),
                    width: 0.2,
                  ),
                  borderRadius: pw.BorderRadius.circular(6),
                  color: PdfColor.fromHex("#f5f5f5"),
                ),
                padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                // color: PdfColor.fromHex("#f5f5f5"),
                child: pw.Column(
                  // mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "PatientID:",
                      style: pw.TextStyle(
                        fontSize: headerFontSize,
                        font: lato,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          "Date: ${formatDate(payment.createdAt!)}",
                          style: pw.TextStyle(
                            fontSize: headerFontSize,
                            font: lato,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        // pw.SizedBox(height: 6),
                        pw.Text(
                          "Status: ${handlePayment(payment.paymentStatus!)}",
                          style: pw.TextStyle(
                            fontSize: headerFontSize,
                            font: lato,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 4),
              pw.Container(
                padding: pw.EdgeInsets.symmetric(horizontal: 8),
                color: PdfColor.fromInt(0xFFC8E6C9),
                height: 20,
                width: double.infinity,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Service Description".toUpperCase(),
                      style: pw.TextStyle(
                        font: lato,
                        fontSize: headerFontSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "Amount".toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: headerFontSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "${payment.message}",
                      style: pw.TextStyle(
                        fontSize: headerFontSize,
                        font: lato,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "${payment.amountNgn}",
                      style: pw.TextStyle(
                        fontSize: headerFontSize,
                        font: lato,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Divider(thickness: 1, color: PdfColor.fromInt(0xFFEEEEEE)),
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(horizontal: 8.0),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Total Paid (NGN)",
                      style: pw.TextStyle(
                        fontSize: headerFontSize,
                        font: lato,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "${payment.amountNgn}",
                      style: pw.TextStyle(
                        fontSize: headerFontSize,
                        font: lato,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Divider(thickness: 1, color: PdfColor.fromInt(0xFFEEEEEE)),
              pw.SizedBox(height: 4),
              pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: PdfColor.fromInt(0xFFBDBDBD),
                    width: 0.3,
                  ),
                  borderRadius: pw.BorderRadius.circular(8),
                  color: PdfColor.fromHex("#f5f5f5"),
                ),
                padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                // height: 20,
                width: double.infinity,
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.start,
                      children: [
                        // pw.Icon(Icon)
                        pw.Text(
                          "Settlement Details (Solana Network)".toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: headerFontSize,
                            font: lato,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 6),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              "Conversion Rate",
                              style: pw.TextStyle(
                                fontSize: textfontSize,
                                color: PdfColor.fromInt(0xFF728370),
                                font: lato,
                                fontWeight: pw.FontWeight.normal,
                              ),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              "@ 1NGN = ${paymentController.currency.value.conversionAmount.toStringAsFixed(5)}USDC",
                              style: pw.TextStyle(
                                fontSize: textfontSize,
                                font: lato,
                                fontWeight: pw.FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              "Settled Amount",
                              style: pw.TextStyle(
                                fontSize: textfontSize,
                                color: PdfColor.fromInt(0xFF728370),

                                font: lato,
                                fontWeight: pw.FontWeight.normal,
                              ),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              "${payment.amountUsdc}USDC",
                              style: pw.TextStyle(
                                fontSize: textfontSize,
                                font: lato,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.Divider(
                      thickness: 1,
                      height: 6,
                      color: PdfColor.fromInt(0xFFEEEEEE),
                    ),
                    pw.SizedBox(height: 1),
                    pw.Align(
                      alignment: pw.Alignment.centerLeft,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "Reference",
                            style: pw.TextStyle(
                              font: lato,
                              fontSize: textfontSize,
                              color: PdfColor.fromInt(0xFF728370),
                              fontWeight: pw.FontWeight.normal,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            "${payment.reference}",
                            style: pw.TextStyle(
                              fontSize: textfontSize,
                              font: lato,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc;
  }

  Future<void> printDocument(pw.Document doc) async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  String generateFileName() {
    PaymentController paymentController = Get.find<PaymentController>();
    return "document ${paymentController.somePay.value.customID}";
  }

  void previewDocument(pw.Document doc) {
    double screenWidth = Get.width;
    double screenHeight = Get.height;
    Get.dialog(
      AlertDialog(
        elevation: 0,
        backgroundColor: Colors.white,
        content: Container(
          width: screenWidth * 0.4,
          height: screenHeight * 0.8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            border: Border.all(color: Colors.green.shade600, width: 0.5),
          ),
          child: PdfPreview(
            canChangeOrientation: false,
            canDebug: false,
            shouldRepaint: true,
            build: (PdfPageFormat format) async => doc.save(),
            allowPrinting: true,
            allowSharing: true,
            pdfFileName: generateFileName(),
            // onShared: (context) => Get.back(),
            loadingWidget: CircularProgressIndicator(
              color: Colors.green.shade600,
            ),
            // initialPageFormat: previewFormat,
            canChangePageFormat: false,
            // pageFormats: const {
            //   'Roll 80mm': PdfPageFormat.roll80,
            //   'A4': PdfPageFormat.a4,
            //   'Letter': PdfPageFormat.letter,
            // },
            // onPageFormatChanged: (value) {
            //   previewFormat = value;
            // },
            actionBarTheme: PdfActionBarTheme(
              backgroundColor: Colors.green.shade600,
              iconColor: Colors.white,
            ),
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Preview Document".toUpperCase(),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            IconButton(
              onPressed: () {
                Get.back();
              },
              // style: IconButton.styleFrom(backgroundColor: Colors.red.shade300),
              icon: Icon(
                Icons.cancel_outlined,
                size: 28,
                color: Colors.red.shade300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
