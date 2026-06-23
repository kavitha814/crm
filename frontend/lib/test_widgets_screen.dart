import 'package:flutter/material.dart';
import 'widgets/primary_button.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/card_widget.dart';
import 'widgets/status_badge.dart';

class TestWidgetsScreen extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text("Event & Vendor CRM")),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Center( 
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: CustomCard(
            child: Padding( 
              padding: const EdgeInsets.all(20.0), 
              child: Column(
                mainAxisSize: MainAxisSize.min, 
                children: [
                  const Text(
                    "Testing Widgets", 
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black)
                  ),
                  const SizedBox(height: 16),
                  
                  // Text Field
                  CustomTextField(label: "Enter Name", controller: _controller),
                  const SizedBox(height: 16),
                  
                  // Primary Button
                  PrimaryButton(text: "Click Me", onPressed: () {}),
                  const SizedBox(height: 20),
                  
                  //  Status Badges!
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center, 
                    children: [
                      StatusBadge(status: 'Paid'),
                      const SizedBox(width: 5),
                      StatusBadge(status: 'Partial'),
                      const SizedBox(width: 5),
                      StatusBadge(status: 'Pending'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
}