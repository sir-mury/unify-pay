import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String? text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  final Color? iconColor;
  final BorderSide? borderSide;
  const PrimaryButton({
    super.key,
    this.text,
    this.onPressed,
    this.iconColor,
    this.icon,
    this.color,
    this.borderSide,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return icon == null
        ? ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.green,
              backgroundColor: color ?? Colors.blue.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              text ?? 'Submit',
              style: TextStyle(fontSize: 16, color: textColor ?? Colors.white),
            ),
          )
        : ElevatedButton.icon(
            icon: Icon(
              icon ?? Icons.arrow_forward,
              color: iconColor ?? Colors.white,
            ),
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? Colors.blue.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
              shape: RoundedRectangleBorder(
                side: borderSide ?? BorderSide.none,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            label: Text(
              text ?? 'Submit',
              style: TextStyle(fontSize: 16, color: textColor ?? Colors.white),
            ),
          );
  }
}
