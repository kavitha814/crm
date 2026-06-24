import 'package:flutter/material.dart';
import '../screens/crm_scaffold.dart';

class LogoutScreen extends StatelessWidget {
  const LogoutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const CrmScaffold(
      title: 'Logout',
      selectedIndex: 3,
      body: Center(
        child: Text('You have been logged out.', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
