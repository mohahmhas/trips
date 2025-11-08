import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/presentation/providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context , WidgetRef ref) {
    return  Scaffold(
      body: ListView(
        children: [
          ListTile(
            title:Text("info"),
          ),
          ListTile(
            title:Text("Change Theme"),
            onTap:(){
              ref.read(themeControllerProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
    )
    ;
  }
}
