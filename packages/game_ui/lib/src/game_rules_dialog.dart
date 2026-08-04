import 'package:flutter/material.dart';

void showGameRules(
  BuildContext context,
  String title,
  String rules, {
  String rulesSuffix = 'Règles',
  String closeLabel = 'Fermer',
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.menu_book),
          const SizedBox(width: 8),
          Text('$title - $rulesSuffix'),
        ],
      ),
      content: SingleChildScrollView(
        child: Text(rules, style: const TextStyle(height: 1.5)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(closeLabel),
        ),
      ],
    ),
  );
}
