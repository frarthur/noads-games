import 'package:flutter/material.dart';

class GameScreenWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? scoreWidget;
  final VoidCallback? onPause;
  final VoidCallback? onBack;
  final bool showBackButton;

  const GameScreenWrapper({
    super.key,
    required this.title,
    required this.child,
    this.scoreWidget,
    this.onPause,
    this.onBack,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: onBack ?? () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(title),
        actions: [
          if (scoreWidget != null) scoreWidget!,
          if (onPause != null)
            IconButton(
              icon: const Icon(Icons.pause),
              onPressed: onPause,
            ),
        ],
      ),
      body: SafeArea(
        child: child,
      ),
    );
  }
}
