import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const PrimaryButton({
    required this.text, 
    required this.onPressed, 
    this.isLoading = false
  });

  @override
 @override
Widget build(BuildContext context) {
  return SizedBox(
    width:250, 
    height: 35, 
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1E3A8A), // Professional Deep Blue color
        foregroundColor: Colors.white, // Text color
        elevation: 2, // Thori si shadow
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8), // Modern rounded corners
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
          : Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600, // Text ko bold aur clear kiya
              ),
            ),
    ),
  );
}
}