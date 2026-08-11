import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'info_screen.dart';
import 'profile_screen.dart';
import 'saved_reports_screen.dart';
import 'scan_screen.dart';
import '../widgets/chatbot_floating_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _heroController;
  late AnimationController _cardsController;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;
  late Animation<double> _cardsFade;

  Future<void> _startAnimations() async {
    await _heroController.forward();

    if (!mounted) return;

    await _cardsController.forward();
  }

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _heroFade = CurvedAnimation(parent: _heroController, curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _heroController, curve: Curves.easeOut));
    _cardsFade = CurvedAnimation(
      parent: _cardsController,
      curve: Curves.easeOut,
    );

    _startAnimations();
  }

  @override
  void dispose() {
    _heroController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Hero App Bar ──────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: AppTheme.primaryGreen,
                flexibleSpace: FlexibleSpaceBar(
                  background: _HeroBanner(
                    fadeAnim: _heroFade,
                    slideAnim: _heroSlide,
                  ),
                  collapseMode: CollapseMode.parallax,
                ),
                title: const Text('MaizeScan'),
                actions: [
                  IconButton(
                    tooltip: 'Profile',
                    icon: const Icon(
                      Icons.account_circle_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'About Diseases',
                    icon: const Icon(Icons.info_outline, color: Colors.white),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const InfoScreen()),
                    ),
                  ),
                ],
              ),

              // ── Body Content ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _cardsFade,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _ScanStatisticsCard(),
                        const SizedBox(height: 28),
                        const _SectionLabel('Quick Actions'),
                        // const SizedBox(height: 12),
                        const _QuickActionsGrid(),
                        const SizedBox(height: 28),
                        const _SectionLabel('Disease Guide'),
                        // const SizedBox(height: 12),
                        _DiseaseGuideGrid(),
                        const SizedBox(height: 28),
                        const _SectionLabel('Tips & Alerts'),
                        const SizedBox(height: 12),
                        const _TipsBanner(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const ChatbotFloatingButton(bottom: 92),
        ],
      ),

      // ── FAB Scan Button ───────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Scan Maize Leaf',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScanScreen()),
        ),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 8,
        icon: const Icon(Icons.document_scanner_rounded, size: 22),
        label: const Text(
          'Scan Leaf',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ── Hero Banner ────────────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;

  const _HeroBanner({required this.fadeAnim, required this.slideAnim});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B4332), Color(0xFF40916C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative corn leaf pattern
          const Positioned(
            right: -20,
            top: -10,
            child: Opacity(
              opacity: 0.12,
              child: Text('🌽', style: TextStyle(fontSize: 160)),
            ),
          ),
          const Positioned(
            left: -10,
            bottom: -20,
            child: Opacity(
              opacity: 0.08,
              child: Text('🌿', style: TextStyle(fontSize: 130)),
            ),
          ),
          // Main hero text
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 70, 24, 24),
              child: FadeTransition(
                opacity: fadeAnim,
                child: SlideTransition(
                  position: slideAnim,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'AI-Powered Detection',
                          style: TextStyle(
                            color: AppTheme.accentAmber,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Detect Maize\nDiseases Instantly',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Scan a leaf photo and get diagnosis\n& treatment suggestions in seconds.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanStatisticsCard extends StatelessWidget {
  const _ScanStatisticsCard();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('scan_history')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Container(
            height: 105,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(
              color: AppTheme.primaryGreen,
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        final totalScans = docs.length;

        final Set<String> detectedDiseases = {};

        double totalConfidence = 0;
        int confidenceCount = 0;

        for (final document in docs) {
          final data = document.data();

          final diseaseName = (
            data['name'] ??
            data['diseaseName'] ??
            ''
          )
              .toString()
              .trim();

          if (diseaseName.isNotEmpty &&
              diseaseName.toLowerCase() !=
                  'healthy' &&
              diseaseName.toLowerCase() !=
                  'healthy leaf' &&
              diseaseName.toLowerCase() !=
                  'unknown disease') {
            detectedDiseases.add(
              diseaseName.toLowerCase(),
            );
          }

          final rawConfidence =
              data['confidence'];

          double? confidence;

          if (rawConfidence is num) {
            confidence =
                rawConfidence.toDouble();
          } else {
            confidence = double.tryParse(
              rawConfidence?.toString() ?? '',
            );
          }

          if (confidence != null) {
            totalConfidence += confidence;
            confidenceCount++;
          }
        }

        final averageConfidence =
            confidenceCount == 0
                ? 0.0
                : totalConfidence /
                    confidenceCount;

        return Container(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryGreen,
                AppTheme.primaryGreen
                    .withValues(alpha: 0.88),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen
                    .withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _StatisticItem(
                  value: '$totalScans',
                  label: 'Total\nScans',
                ),
              ),

              _verticalDivider(),

              Expanded(
                child: _StatisticItem(
                  value:
                      '${detectedDiseases.length}',
                  label: 'Diseases\nDetected',
                ),
              ),

              _verticalDivider(),

              Expanded(
                child: _StatisticItem(
                  value:
                      '${averageConfidence.toStringAsFixed(1)}%',
                  label: 'Average\nConfidence',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 48,
      width: 1,
      color: Colors.white.withValues(
        alpha: 0.25,
      ),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatisticItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(
              alpha: 0.8,
            ),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

// ── Section Label ──────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: AppTheme.deepBrown,
        letterSpacing: 0.2,
      ),
    );
  }
}

// ── Quick Actions ──────────────────────────────────────────────────────────────
class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(
        icon: Icons.camera_alt_rounded,
        label: 'Camera\nScan',
        color: AppTheme.primaryGreen,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ScanScreen()),
          );
        },
      ),
      _ActionItem(
        icon: Icons.photo_library_rounded,
        label: 'Gallery\nUpload',
        color: AppTheme.lightGreen,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ScanScreen(fromGallery: true),
            ),
          );
        },
      ),
      _ActionItem(
        icon: Icons.history_rounded,
        label: 'Scan\nHistory',
        color: AppTheme.warningOrange,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HistoryScreen()),
          );
        },
      ),
      _ActionItem(
        icon: Icons.menu_book_rounded,
        label: 'Disease\nGuide',
        color: AppTheme.deepBrown,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InfoScreen()),
          );
        },
      ),
      _ActionItem(
        icon: Icons.bookmark_rounded,
        label: 'Saved\nReports',
        color: AppTheme.accentAmber,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SavedReportsScreen()),
          );
        },
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        return actions[index];
      },
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Disease Guide Grid ─────────────────────────────────────────────────────────
class _DiseaseGuideGrid extends StatelessWidget {
  static const _diseases = [
    {'name': 'Northern Leaf Blight', 'color': 0xFF6B7C4A},
    {'name': 'Gray Leaf Spot', 'color': 0xFF8C8C7A},
    {'name': 'Common Rust', 'color': 0xFFB85C38},
    {'name': 'Healthy Leaf', 'color': 0xFF2D6A4F},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: _diseases.length,
      itemBuilder: (context, i) {
        final d = _diseases[i];
        final color = Color(d['color'] as int);
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InfoScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.eco_rounded, color: color, size: 26),
                Text(
                  d['name'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Tips Banner ────────────────────────────────────────────────────────────────
class _TipsBanner extends StatelessWidget {
  const _TipsBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentAmber.withValues(alpha: 0.2),
            AppTheme.accentAmber.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.accentAmber.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Text('💡', style: TextStyle(fontSize: 32)),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Best Scanning Tips',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppTheme.deepBrown,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'For accurate results, scan in good natural light. Hold the camera 15–20 cm from the leaf. Ensure the lesion covers most of the frame.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5C4033),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
