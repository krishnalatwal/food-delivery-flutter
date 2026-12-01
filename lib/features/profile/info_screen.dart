import 'package:flutter/material.dart';

/// A small generic screen used by the Profile settings rows.
/// Mock content only — no backend.
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: lines
            .map(
              (line) => Card(
                child: ListTile(title: Text(line)),
              ),
            )
            .toList(),
      ),
    );
  }
}
