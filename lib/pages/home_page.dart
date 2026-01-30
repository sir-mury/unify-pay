import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:unify_pay/controllers/payment_controller.dart';
import 'package:unify_pay/pages/scan_qr_page.dart';
import 'package:unify_pay/widgets/buttons.dart';
import 'package:unify_pay/widgets/text_widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    PaymentController paymentController = Get.find<PaymentController>();
    double screenWidth = MediaQuery.of(context).size.width;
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
    TextEditingController descriptionController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    GlobalKey<FormState> formKey = GlobalKey<FormState>();

    return [
      SizedBox(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/logo.png', width: 100, height: 100),
            const SizedBox(width: 12),
            Text(
              "Unify Pay",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade600,
              ),
            ),
          ],
        ),
      ),
      Text(
        "Accept Payments",
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 4),
      Text(
        "Generate a Solana Pay QR code to accept payments easily.",
        style: TextStyle(fontSize: 16, color: Colors.grey),
      ),
      const SizedBox(height: 16),
      Form(
        key: formKey,
        child: Column(
          children: [
            MyTextFormField(
              controller: descriptionController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              labelText: 'Service Description',
              hintText: 'e.g Lab test, General Consultation, etc',
              keyboardType: TextInputType.text,
              validator: (String value) {
                if (value.isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
              onChanged: (value) {
                paymentController.serviceDescription.value = value;
                // print(paymentController.serviceDescription);
              },
            ),
            const SizedBox(height: 16),
            MyTextFormField(
              isCurrency: true,
              labelText: 'Amount (in NGN)',
              controller: amountController,
              hintText: 'Enter amount to receive',
              keyboardType: TextInputType.number,
              prefixText: "NGN",
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (String value) {
                if (value.isEmpty) {
                  return 'Please enter an amount';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
              onChanged: (value) {
                if (value.isNotEmpty) {
                  paymentController.amount.value = value;
                  // print(paymentController.amount.value);
                  paymentController.calculateUsdcEquivalent();
                } else {
                  paymentController.amount.value = "0.0";
                  paymentController.usdcAmount.value = "0.0";
                }
              },
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueGrey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'icons/solana.svg',
                    width: 30,
                    height: 30,
                    colorFilter: ColorFilter.mode(
                      Colors.green.shade600,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Equivalent in USDC",
                          style: TextStyle(
                            color: Colors.green.shade500,
                            fontSize: 16,
                          ),
                        ),
                        Obx(
                          () => Text(
                            "${paymentController.usdcAmount.value} USDC",
                            style: TextStyle(
                              color: Colors.green.shade600,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: PrimaryButton(
                text: 'Generate payment QR',
                icon: Icons.qr_code,
                color: Colors.green.shade600,
                onPressed: () {
                  bool isValid = formKey.currentState!.validate();
                  if (isValid) {
                    Get.to(() => ScanQrPage());
                  }
                  // Handle button press
                },
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 32),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.change_circle_outlined, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Obx(
            () => Text(
              "Rate: 1 NGN = ${paymentController.currency.value.conversionAmount} USDC",
              style: TextStyle(color: Colors.blueGrey),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(Icons.lock, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Text(
                "Secured by Solana Pay",
                style: TextStyle(color: Colors.blueGrey),
              ),
            ],
          ),
          const SizedBox(width: 36),
          Row(
            children: [
              Icon(Icons.wallet, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Text("USDC Accepted", style: TextStyle(color: Colors.blueGrey)),
            ],
          ),
        ],
      ),
    ];
  }
}
