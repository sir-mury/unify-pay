import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unify_pay/constants/payment_status.dart';

class PaymentModel {
  String? id;
  String? message;
  num? amountNgn;
  num? amountUsdc;
  String? reference;
  String? customID;
  Timestamp? createdAt;
  Timestamp? processedAt;
  PaymentStatus? paymentStatus;

  PaymentModel({
    this.amountNgn,
    this.amountUsdc,
    this.message,
    this.customID,
    this.paymentStatus,
    this.id,
    this.reference,
    this.createdAt,
    this.processedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] ?? "",
      amountNgn: json["amountNgn"] ?? 0.0,
      amountUsdc: json["amountUsdc"] ?? 0.0,
      message: json["message"] ?? "",
      paymentStatus: json["paymentStatus"] ?? PaymentStatus.processing,
      reference: json["reference"] ?? "",
      customID: json["customID"] ?? "",
      createdAt:
          json["createdAt"] ??
          Timestamp(DateTime.now().millisecondsSinceEpoch, 1),
      processedAt:
          json["processedAt"] ??
          Timestamp(DateTime.now().millisecondsSinceEpoch, 1),
    );
  }

  Map<String, dynamic> toJson(PaymentModel paymentModel) => {
    "id": paymentModel.id,
    "reference": paymentModel.reference,
    "customID": paymentModel.customID,
    "createdAt": paymentModel.createdAt,
    "processedAt": paymentModel.processedAt,
    "paymentStatus": paymentModel.paymentStatus,
    "amountNgn": paymentModel.amountNgn,
    "amountUsdc": paymentModel.amountUsdc,
    "message": paymentModel.message,
  };
}
