import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const CustomCard({
    super.key, 
    required this.child, 
    this.padding
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2, // Shadow jo card ko screen se alag karegi
      color: Colors.white, // CRM ke liye hamesha white base achi lagti hai
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // Corners ko thoda round karein
        side: BorderSide(color: Colors.grey.shade200, width: 1), // Light border
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16.0),
        child: child,
      ),
    );
  }
}