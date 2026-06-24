import 'package:flutter/material.dart';
import '../screens/crm_scaffold.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const CrmScaffold(
      title: 'Forgot Password',
      selectedIndex: 2,
      body: Center(
        child: Text('Forgot Password Screen', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
