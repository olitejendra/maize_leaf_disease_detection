// import 'package:flutter/material.dart';

// import '../models/disease_model.dart';
// import '../screens/chat_screen.dart';
// import '../theme/app_theme.dart';

// class ChatbotFloatingButton extends StatelessWidget {
//   final DiseaseInfo? disease;
//   final double? confidence;
//   final double bottom;
//   final double right;

//   const ChatbotFloatingButton({
//     super.key,
//     this.disease,
//     this.confidence,
//     this.bottom = 20,
//     this.right = 16,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       right: right,
//       bottom: bottom,
//       child: SafeArea(
//         child: Tooltip(
//           message: 'Ask Maize Assistant',
//           child: InkWell(
//             borderRadius: BorderRadius.circular(32),
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) =>
//                       ChatScreen(disease: disease, confidence: confidence),
//                 ),
//               );
//             },
//             child: Container(
//               width: 62,
//               height: 62,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: const LinearGradient(
//                   colors: [AppTheme.primaryGreen, AppTheme.lightGreen],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 border: Border.all(color: Colors.white, width: 3),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppTheme.primaryGreen.withValues(alpha: 0.35),
//                     blurRadius: 16,
//                     spreadRadius: 2,
//                     offset: const Offset(0, 6),
//                   ),
//                 ],
//               ),
//               child: const Icon(
//                 Icons.smart_toy_rounded,
//                 color: Colors.white,
//                 size: 31,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';

import '../models/disease_model.dart';
import '../screens/chat_screen.dart';
import '../theme/app_theme.dart';

class ChatbotFloatingButton extends StatefulWidget {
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
  State<ChatbotFloatingButton> createState() => _ChatbotFloatingButtonState();
}

class _ChatbotFloatingButtonState extends State<ChatbotFloatingButton>
    with TickerProviderStateMixin {
  static const double _buttonSize = 62;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  late final AnimationController _labelController;
  late final Animation<double> _labelFade;
  late final Animation<double> _labelWidth;

  @override
  void initState() {
    super.initState();

    // Slow breathing ring — draws attention without being distracting.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _pulseAnim = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeOut,
    );

    // One-time "Ask AI" label: expands in, holds, then collapses away.
    _labelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _labelFade = CurvedAnimation(parent: _labelController, curve: Curves.easeOut);
    _labelWidth = CurvedAnimation(parent: _labelController, curve: Curves.easeOut);

    _playIntro();
  }

  Future<void> _playIntro() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    await _labelController.forward();

    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    await _labelController.reverse();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          disease: widget.disease,
          confidence: widget.confidence,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: widget.right,
      bottom: widget.bottom,
      child: SafeArea(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── "Ask AI" intro label ──────────────────────────────────
            FadeTransition(
              opacity: _labelFade,
              child: SizeTransition(
                sizeFactor: _labelWidth,
                axis: Axis.horizontal,
                axisAlignment: -1,
                child: GestureDetector(
                  onTap: _openChat,
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.deepBrown,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Ask AI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Main button with pulse rings ──────────────────────────
            Tooltip(
              message: 'Ask Maize Assistant',
              child: InkWell(
                borderRadius: BorderRadius.circular(_buttonSize),
                onTap: _openChat,
                child: SizedBox(
                  width: _buttonSize + 20,
                  height: _buttonSize + 20,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Two staggered expanding pulse rings.
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, _) {
                          return _PulseRing(
                            progress: _pulseAnim.value,
                            size: _buttonSize,
                          );
                        },
                      ),
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, _) {
                          final offsetProgress =
                              (_pulseAnim.value + 0.5) % 1.0;
                          return _PulseRing(
                            progress: offsetProgress,
                            size: _buttonSize,
                          );
                        },
                      ),

                      // Core button.
                      Container(
                        width: _buttonSize,
                        height: _buttonSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.accentAmber,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentAmber.withValues(alpha: 0.45),
                              blurRadius: 14,
                              spreadRadius: 1,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.chat_bubble_rounded,
                          color: AppTheme.deepBrown,
                          size: 26,
                        ),
                      ),

                      // Small sparkle badge signaling "AI-powered".
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryGreen,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pulse ring painter ─────────────────────────────────────────────────────
class _PulseRing extends StatelessWidget {
  final double progress; // 0.0 -> 1.0
  final double size;

  const _PulseRing({required this.progress, required this.size});

  @override
  Widget build(BuildContext context) {
    final scale = 1.0 + progress * 0.5;
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.35;

    return Transform.scale(
      scale: scale,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppTheme.accentAmber.withValues(alpha: opacity),
            width: 2,
          ),
        ),
      ),
    );
  }
}
