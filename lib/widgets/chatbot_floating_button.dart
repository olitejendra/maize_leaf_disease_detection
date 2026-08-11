import 'package:flutter/material.dart';

import '../models/disease_model.dart';
import '../screens/chat_screen.dart';
import '../theme/app_theme.dart';

class ChatbotFloatingButton extends StatelessWidget {
  final DiseaseInfo? disease;
  final double? confidence;
  final double bottom;
  final double right;

  const ChatbotFloatingButton({
    super.key,
    this.disease,
    this.confidence,
    this.bottom = 20,
    this.right = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: right,
      bottom: bottom,
      child: SafeArea(
        child: Tooltip(
          message: 'Ask Maize Assistant',
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ChatScreen(disease: disease, confidence: confidence),
                ),
              );
            },
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryGreen, AppTheme.lightGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 2,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 31,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
