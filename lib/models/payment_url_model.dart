class PaymentUrlModel {
  String? recipientAddress;
  String? amountUsdc;
  String? amountNgn;
  String label = "Unify Pay";
  String? message;

  PaymentUrlModel({
    this.recipientAddress,
    this.amountUsdc,
    this.amountNgn,
    this.message,
    this.label = "Unify Pay",
  });
}
