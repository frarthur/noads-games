import 'package:flutter/material.dart';

Future<T?> showGameDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget> actions = const [],
  bool barrierDismissible = false,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) => PopScope(
      canPop: true,
      child: AlertDialog(
        title: Row(children: [
          IconButton(icon: const Icon(Icons.close), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => Navigator.of(ctx).pop()),
          const SizedBox(width: 8),
          Expanded(child: Text(title)),
        ]),
        content: content,
        actions: actions,
      ),
    ),
  );
}
