import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isPassword;
  final IconData? icon;

  const CustomTextField({
    required this.label, 
    required this.controller,
    this.isPassword = false,
    this.icon, // Yahan comma lagana mat bhoolna
  });

 @override
Widget build(BuildContext context) {
  return TextFormField(
    controller: controller,
    obscureText: isPassword,
    decoration: InputDecoration(
      filled:true,
      fillColor: Colors.grey[50],
      labelText: label,
      labelStyle: const TextStyle(fontSize: 14),
      prefixIcon: icon != null ? Icon(icon, size:20) : null,
      // Yahan se professional look shuru hoti hai:
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 2), // Focus hone par Blue color
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  );
}
}