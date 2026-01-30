import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MyTextFormField extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final String? initialValue;
  final String? prefixText;
  final bool? isCurrency;
  final Function(String)? onChanged;
  final Function(String)? validator;
  final TextInputType? keyboardType;
  final AutovalidateMode? autovalidateMode;
  final TextEditingController? controller;
  const MyTextFormField({
    super.key,
    this.initialValue,
    this.prefixText,
    this.labelText,
    this.controller,
    this.autovalidateMode,
    this.isCurrency = false,
    this.hintText,
    this.onChanged,
    this.validator,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText ?? 'Label', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: initialValue,
          // inputFormatters: isCurrency == true
          //     ? [
          //         FilteringTextInputFormatter.digitsOnly,
          //         CurrencyInputFormatter(symbol: 'NGN'),
          //       ]
          //     : null,
          controller: controller,
          autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
          onChanged: onChanged,
          keyboardType: keyboardType ?? TextInputType.text,
          validator: validator != null ? (value) => validator!(value!) : null,
          decoration: InputDecoration(
            prefix: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text(prefixText ?? ''), SizedBox(width: 4)],
            ),
            // prefixText: prefixText,
            fillColor: Colors.grey[100],
            filled: true,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.green.shade600),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
            hintText: hintText ?? 'Enter text',
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class CurrencyInputFormatter extends TextInputFormatter {
  final String symbol;

  CurrencyInputFormatter({
    this.symbol = '₦', // Default to Naira symbol
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Helper method to get numeric value
    try {
      if (newValue.text.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }

      // Only keep digits
      String onlyNumbers = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

      // Handle empty case after removing non-digits
      if (onlyNumbers.isEmpty) {
        return const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }

      // Convert to double
      double value = double.parse(onlyNumbers) / 100;

      // Format the number
      String formattedValue = value.toStringAsFixed(2);

      // Split into whole and decimal parts
      List<String> parts = formattedValue.split('.');
      String wholeNumber = parts[0];
      String decimal = parts[1];

      // Add thousand separators to whole number part
      final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
      wholeNumber = wholeNumber.replaceAllMapped(
        reg,
        (Match match) => '${match[1]},',
      );

      // Combine all parts
      String result = '$symbol$wholeNumber.$decimal';

      // Return formatted value
      return TextEditingValue(
        text: result,
        selection: TextSelection.collapsed(offset: result.length),
      );
    } catch (e) {
      debugPrint('Formatter error: $e');
      // Return old value if there's an error
      return oldValue;
    }
  }

  static double getNumericValue(String formattedText) {
    try {
      // Remove currency symbol and commas
      String numericString = formattedText.replaceAll(RegExp(r'[^\d.]'), '');
      return double.parse(numericString);
    } catch (e) {
      return 0.0;
    }
  }
}
