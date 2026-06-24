import 'package:flutter/material.dart';
import '../screens/crm_scaffold.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const CrmScaffold(
      title: 'Settings',
      selectedIndex: 3,
      body: Center(
        child: Text('Settings Screen', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
