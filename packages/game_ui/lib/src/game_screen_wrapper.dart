import 'package:flutter/material.dart';

class GameScreenWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? scoreWidget;
  final VoidCallback? onPause;
  final VoidCallback? onBack;
  final VoidCallback? onRules;
  final bool showBackButton;
  final bool isPaused;
  final String rulesTooltip;

  const GameScreenWrapper({
    super.key,
    required this.title,
    required this.child,
    this.scoreWidget,
    this.onPause,
    this.onBack,
    this.onRules,
    this.showBackButton = true,
    this.isPaused = false,
    this.rulesTooltip = 'Règles',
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
          if (onRules != null)
            IconButton(
              icon: const Icon(Icons.menu_book),
              tooltip: rulesTooltip,
              onPressed: onRules,
            ),
          if (scoreWidget != null) scoreWidget!,
          if (onPause != null)
            IconButton(
              icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
              onPressed: onPause,
            ),
        ],
      ),
      body: SafeArea(child: child),
    );
  }
}
