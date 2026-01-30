import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:unify_pay/constants/payment_status.dart';
import 'package:unify_pay/models/currency_converter.dart';
import 'package:unify_pay/models/payment_model.dart';
import 'package:unify_pay/models/payment_url_model.dart';
import 'package:uuid/uuid.dart';

class ApiServices {
  //conversion rate
  Future<CurrencyConversion?> convertNGNToUSDT(num amount) async {
    String? baseURL = dotenv.env["BASE_URL"]!.trim().replaceAll(
      RegExp(r'[\u200B-\u200D\uFEFF]'),
      '',
    );

    String? newUrl = "$baseURL/api/convert";

    // String? apiKey = dotenv.env["API_KEY"];

    try {
      http.Response response = await http
          .get(
            Uri.parse(newUrl).replace(queryParameters: {"amount": "$amount"}),
          )
          .timeout(Duration(seconds: 60));

      if (response.statusCode == 200) {
        Map<String, dynamic> body = jsonDecode(response.body);
        return CurrencyConversion.fromJson(body['data']);
      }
    } on http.ClientException catch (e) {
      print("An error occured: $e");
      return null;
    } catch (e) {
      print("the actual error is: $e");
    }
    return null;
  }

  //get payment URL
  Future<Map<String, dynamic>?> getPaymentUrl(
    PaymentUrlModel paymentUrlModel, {
    String? id,
  }) async {
    String? baseURL = dotenv.env["BASE_URL"]!.trim().replaceAll(
      RegExp(r'[\u200B-\u200D\uFEFF]'),
      '',
    );

    String? newUrl = "$baseURL/api/generate_payment_url";

    String? uuid = id ?? Uuid().v8();

    try {
      http.Response response = await http
          .post(
            Uri.parse(newUrl),
            body: {
              "id": uuid,
              "recipient": paymentUrlModel.recipientAddress,
              "amountUsdc": paymentUrlModel.amountUsdc,
              "amountNgn": paymentUrlModel.amountNgn,
              "label": paymentUrlModel.label,
              "message": paymentUrlModel.message,
            },
          )
          .timeout(Duration(seconds: 60));

      if (response.statusCode == 200) {
        Map<String, dynamic> body = jsonDecode(response.body);
        return {"response": body['paymentLink'], "id": uuid};
      } else {
        print("Failed to get payment URL: ${response.statusCode}");
        return {"response": "failed"};
      }
    } catch (e) {
      print("the actual error is: $e");
    }
    return null;
  }

  Future<PaymentModel?> verifyTransaction(String reference) async {
    String? baseURL = dotenv.env["BASE_URL"]!.trim().replaceAll(
      RegExp(r'[\u200B-\u200D\uFEFF]'),
      '',
    );

    String? newUrl = "$baseURL/api/verify_transaction";

    try {
      http.Response response = await http
          .post(Uri.parse(newUrl), body: {"reference": reference})
          .timeout(Duration(seconds: 60));

      if (response.statusCode == 200) {
        Map<String, dynamic> body = jsonDecode(response.body);
        // print("Verification response body: $body");
        body['transaction']["paymentStatus"] =
            body['transaction']['paymentStatus'] == "completed"
            ? PaymentStatus.confirmed
            : body['transaction']['paymentStatus'] == "failed"
            ? PaymentStatus.failed
            : PaymentStatus.processing;
        var createdAt = body['transaction']['createdAt'];
        var processedAt = body['transaction']['processedAt'];
        createdAt = createdAt != null
            ? Timestamp(createdAt['_seconds'], createdAt['_nanoseconds'])
            : null;
        processedAt = processedAt != null
            ? Timestamp(processedAt['_seconds'], processedAt['_nanoseconds'])
            : null;
        // print("Created At: $createdAt, Processed At: $processedAt");
        body['transaction']['createdAt'] = createdAt;
        body['transaction']['processedAt'] = processedAt;
        return PaymentModel.fromJson(body['transaction']);
      } else {
        print("Failed to verify transaction: ${response.statusCode}");
        print("Error: ${jsonDecode(response.body)["error"]}");
        return null;
      }
    } catch (e) {
      print("the actual error is: $e");
      return null;
    }
  }
}
