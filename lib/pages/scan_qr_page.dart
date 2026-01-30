import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:unify_pay/controllers/payment_controller.dart';
import 'package:unify_pay/pages/home_page.dart';
import 'package:unify_pay/widgets/buttons.dart';

class ScanQrPage extends StatelessWidget {
  const ScanQrPage({super.key});

  @override
  Widget build(BuildContext context) {
    PaymentController paymentController = Get.find<PaymentController>();
    double screenWidth = MediaQuery.of(context).size.width;
    double selectedWidth({required double width}) {
      return (screenWidth - screenWidth * width) / 2;
    }

    paymentController.run();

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
    String generateID() {
      String numbers = "1234567890";

      String id = List.generate(
        6,
        (index) =>
            numbers[(DateTime.now().millisecondsSinceEpoch +
                    index * DateTime.now().microsecond) %
                numbers.length],
      ).join();

      return id;
    }

    double screenHeight = MediaQuery.of(context).size.height;

    String formatCurrency(String numberString) {
      final number =
          double.tryParse(numberString) ?? 0.0; // Handle non-numeric input
      final formattedNumber = number.toStringAsFixed(
        2,
      ); // Format with 2 decimals

      // Split the number into integer and decimal parts
      final parts = formattedNumber.split('.');
      final intPart = parts[0];
      final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';

      // Format the integer part with commas for every 3 digits
      final formattedIntPart = intPart.replaceAllMapped(
        RegExp(r'\d{1,3}(?=(\d{3})+(?!\d))'),
        (match) => '${match.group(0)},',
      );

      // Combine the formatted integer and decimal parts
      final formattedResult = formattedIntPart + decimalPart;

      return formattedResult;
    }

    return [
      Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Text(
              "Patient ID: ${generateID()}",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              paymentController.serviceDescription.value.capitalizeFirst!,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              "NGN ${formatCurrency(paymentController.amount.value)}",
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "(${formatCurrency(paymentController.usdcAmount.value)} USDC)",
              // textWidthBasis: TextWi,
              style: TextStyle(
                letterSpacing: 1.1,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.change_circle_rounded, color: Colors.green.shade600),
                const SizedBox(width: 8),
                Text(
                  "= ${paymentController.currency.value.conversionAmount} USDC",
                  style: TextStyle(color: Colors.green.shade600),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      Container(
        color: Colors.grey.shade50,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.3),
                    spreadRadius: 4,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              height: screenHeight * 0.40,
              width: screenHeight * 0.40,
              padding: EdgeInsets.all(12),
              child: Obx(() {
                if (paymentController.isLoading.isTrue) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Colors.green.shade600,
                    ),
                  );
                } else {
                  return PrettyQrView.data(
                    data: paymentController.paymentUrl.value,
                    decoration: PrettyQrDecoration(
                      background: Colors.orange.shade100,
                      quietZone: PrettyQrQuietZone.standart,
                      image: const PrettyQrDecorationImage(
                        // colorFilter: ColorFilter.mode(
                        //   Colors.white,
                        //   BlendMode.color,
                        // ),
                        position: PrettyQrDecorationImagePosition.embedded,
                        fit: BoxFit.contain,
                        scale: 0.2,
                        image: AssetImage('assets/images/logo.png'),
                      ),
                    ),
                  );
                }
                // await paymentController.generateQrCode();
              }),
            ),

            const SizedBox(height: 32),
            Center(
              child: Text(
                "Scan with Solana wallet to complete Payment",
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(32)),
                color: Colors.white12,
              ),

              child: Row(
                children: [
                  Icon(Icons.circle, color: Colors.green.shade600),
                  const SizedBox(width: 8),
                  Text(
                    "Awaiting Payment",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: 'Verify Payment',
              icon: Icons.check_circle,
              iconColor: Colors.green.shade600,
              borderSide: BorderSide(color: Colors.green.shade600),
              textColor: Colors.green.shade600,
              onPressed: () async {
                await paymentController.verifyTransaction();
              },
              color: Colors.white,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      Divider(color: Colors.grey.shade300, height: 2),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: PrimaryButton(
          color: Colors.green.shade600,
          textColor: Colors.white,
          text: 'Refresh QR Code',
          icon: Icons.refresh,
          onPressed: () async {
            // paymentController.isLoading.value = true;

            await paymentController.regenerateQrCode();
          },
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: PrimaryButton(
          text: 'Cancel Transaction',
          icon: null,
          onPressed: () {
            buildDialog(paymentController);
          },
          color: Colors.grey.shade100,
          textColor: Colors.black,
        ),
      ),
      const SizedBox(height: 16),
    ];
  }

  Future<dynamic> buildDialog(PaymentController paymentController) {
    return Get.dialog(
      AlertDialog(
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: Text("No", style: TextStyle(color: Colors.grey.shade700)),
          ),
          TextButton(
            onPressed: () {
              paymentController.paymentUrl.value = "";
              paymentController.usdcAmount.value = "0.0";
              paymentController.amount.value = "0.0";
              paymentController.serviceDescription.value = "";
              paymentController.linkID.value = "";
              Get.offAll(() => const HomePage());
            },
            child: Text(
              "Yes, Cancel",
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Cancel Transaction",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Are you sure you want to cancel this transaction?",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
