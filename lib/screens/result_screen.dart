import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/disease_model.dart';
import '../widgets/chatbot_floating_button.dart';

class ResultScreen extends StatefulWidget {
  final DiseaseInfo disease;
  final double confidence;
  final String? imagePath;
  final String? savedReportId;

  const ResultScreen({
    super.key,
    required this.disease,
    required this.confidence,
    this.imagePath,
    this.savedReportId,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _activeTab = 0;
  bool _isSavingReport = false;
  bool _reportSaved = false;
  String? _savedReportId;

  @override
  void initState() {
    super.initState();

    _savedReportId = widget.savedReportId;
    _reportSaved = widget.savedReportId != null;

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!mounted || _activeTab == _tabController.index) return;

      setState(() {
        _activeTab = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  File? get _resultImageFile {
    final path = widget.imagePath;

    if (path == null || path.trim().isEmpty) {
      return null;
    }

    final file = File(path);

    return file.existsSync() ? file : null;
  }

  // Color get _diseaseColor => Color(widget.disease.colorHex);
  Color get _diseaseColor => _severityColor;

  Color get _severityColor {
    switch (widget.disease.severity.toLowerCase()) {
      case 'high':
      case 'red':
        return AppTheme.errorRed;

      case 'medium':
      case 'yellow':
        return AppTheme.warningOrange;

      case 'low':
        return AppTheme.accentAmber;

      case 'none':
      case 'green':
      case 'healthy':
        return AppTheme.successGreen;

      default:
        return Colors.grey;
    }
  }

  bool get _isHealthy {
    final severity = widget.disease.severity.toLowerCase();

    return widget.disease.isHealthy ||
        widget.disease.name.toLowerCase() == 'healthy' ||
        severity == 'green' ||
        severity == 'none' ||
        severity == 'healthy';
  }

  String get _severityText {
    if (_isHealthy) {
      return 'Healthy';
    }

    return '${widget.disease.severity} Severity';
  }

  IconData get _severityIcon {
    return _isHealthy
        ? Icons.check_circle_rounded
        : Icons.warning_amber_rounded;
  }

  Future<void> _saveReport() async {
    if (_isSavingReport || _reportSaved) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to save the report.')),
      );
      return;
    }

    setState(() {
      _isSavingReport = true;
    });

    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('saved_reports')
          .add({
            'id': widget.disease.id,
            'name': widget.disease.name,
            'scientificName': widget.disease.scientificName,
            'severity': widget.disease.severity,
            'description': widget.disease.description,
            'symptoms': widget.disease.symptoms,
            'causes': widget.disease.causes,
            'suggestions': widget.disease.suggestions,
            'colorHex': widget.disease.colorHex,
            'isHealthy': widget.disease.isHealthy,
            'prevention': widget.disease.prevention,
            'treatment': widget.disease.treatment,
            'confidence': widget.confidence,
            'imagePath': widget.imagePath,
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      setState(() {
        _isSavingReport = false;
        _reportSaved = true;
        _savedReportId = document.id;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report saved successfully.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _isSavingReport = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'You do not have permission to save reports.'
                : 'Unable to save report: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSavingReport = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to save report: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _unsaveReport() async {
    if (_isSavingReport) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to unsave the report.')),
      );
      return;
    }

    if (_savedReportId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved report could not be found.')),
      );
      return;
    }

    setState(() {
      _isSavingReport = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('saved_reports')
          .doc(_savedReportId)
          .delete();

      if (!mounted) return;

      setState(() {
        _isSavingReport = false;
        _reportSaved = false;
        _savedReportId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report removed from saved reports.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _isSavingReport = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'You do not have permission to remove this report.'
                : 'Unable to unsave report: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSavingReport = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to unsave report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _toggleSavedReport() async {
    if (_reportSaved) {
      await _unsaveReport();
    } else {
      await _saveReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Result Hero ────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 380,
                pinned: true,
                backgroundColor: _diseaseColor,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share_rounded, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
                title: const Text('Diagnosis Result'),
                flexibleSpace: FlexibleSpaceBar(background: _buildResultHero()),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    // ── Confidence Bar ─────────────────────────────────
                    _ConfidenceCard(
                      confidence: widget.confidence,
                      color: _diseaseColor,
                    ),

                    // ── Tab Bar ────────────────────────────────────────
                    Container(
                      color: Colors.white,
                      child: TabBar(
                        controller: _tabController,
                        labelColor: AppTheme.primaryGreen,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: AppTheme.primaryGreen,
                        indicatorWeight: 3,
                        labelStyle: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        tabs: const [
                          Tab(text: 'Overview'),
                          Tab(text: 'Symptoms'),
                          Tab(text: 'Treatment'),
                        ],
                      ),
                    ),

                    // ── Tab Content ────────────────────────────────────
                    IndexedStack(
                      index: _activeTab,
                      children: [
                        _OverviewTab(disease: widget.disease),
                        _SymptomsTab(disease: widget.disease),
                        _TreatmentTab(disease: widget.disease),
                      ],
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
          ChatbotFloatingButton(
            // disease: widget.disease,
            // confidence: widget.confidence,
            disease: widget.disease,
            confidence: widget.confidence,
            bottom: 18,
          ),
        ],
      ),

      // ── Bottom Action Bar ──────────────────────────────────────────
      bottomNavigationBar: _BottomActionBar(
        onScanAgain: () => Navigator.pop(context),
        onSaveReport: _toggleSavedReport,
        isSaving: _isSavingReport,
        isSaved: _reportSaved,
      ),
    );
  }

  Widget _buildResultHero() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_diseaseColor, _diseaseColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background emoji watermark
          // Positioned(
          //   right: -20,
          //   bottom: -10,
          //   child: Opacity(
          //     opacity: 0.15,
          //     child: Text(
          //       widget.disease.iconEmoji,
          //       style: const TextStyle(fontSize: 150),
          //     ),
          //   ),
          // ),
          // Content
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Leaf image thumbnail if available
                  if (_resultImageFile != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _resultImageFile!,
                        width: double.infinity,
                        height: 190,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) {
                          return Container(
                            width: 60,
                            height: 60,
                            alignment: Alignment.center,
                            color: Colors.white.withValues(alpha: 0.15),
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _severityColor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _severityColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _severityIcon,
                              size: 12,
                              color: _severityColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _severityText,
                              style: TextStyle(
                                color: _severityColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.disease.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  if (widget.disease.scientificName.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.disease.scientificName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Confidence Card ────────────────────────────────────────────────────────────
class _ConfidenceCard extends StatelessWidget {
  final double confidence;
  final Color color;

  const _ConfidenceCard({required this.confidence, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Detection Confidence',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.deepBrown,
                      ),
                    ),
                    Text(
                      '${confidence.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (confidence / 100).clamp(0.0, 1.0),
                    backgroundColor: color.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  (confidence / 100).clamp(0.0, 1.0) >= 0.9
                      ? '✅ High confidence — reliable diagnosis'
                      : (confidence / 100).clamp(0.0, 1.0) >= 0.7
                      ? '⚠️ Moderate confidence — consider re-scan'
                      : '❌ Low confidence — please re-scan',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Overview Tab ───────────────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final DiseaseInfo disease;
  const _OverviewTab({required this.disease});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    // Text(disease.iconEmoji,
                    //     style: const TextStyle(fontSize: 24)),
                    SizedBox(width: 10),
                    Text(
                      'About This Disease',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepBrown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  disease.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF5C4033),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Causes
          if (disease.causes.isNotEmpty) ...[
            const Text(
              'Primary Causes',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepBrown,
              ),
            ),
            const SizedBox(height: 10),
            ...disease.causes.map(
              (c) => _BulletItem(text: c, color: AppTheme.warningOrange),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Symptoms Tab ───────────────────────────────────────────────────────────────
class _SymptomsTab extends StatelessWidget {
  final DiseaseInfo disease;
  const _SymptomsTab({required this.disease});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.warningOrange.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.warningOrange.withValues(alpha: 0.25),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_rounded,
                  color: AppTheme.warningOrange,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Compare these symptoms with your leaf for confirmation.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.warningOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (disease.symptoms.isEmpty)
            const _EmptyInformationCard(
              icon: Icons.search_off_rounded,
              message: 'No specific symptoms are available for this result.',
            )
          else
            ...List.generate(
              disease.symptoms.length,
              (i) => _NumberedSymptom(number: i + 1, text: disease.symptoms[i]),
            ),
        ],
      ),
    );
  }
}

class _EmptyInformationCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyInformationCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: Colors.grey),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _NumberedSymptom extends StatelessWidget {
  final int number;
  final String text;

  const _NumberedSymptom({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF3D2B1F),
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Treatment Tab ──────────────────────────────────────────────────────────────
class _TreatmentTab extends StatelessWidget {
  final DiseaseInfo disease;
  const _TreatmentTab({required this.disease});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.successGreen.withValues(alpha: 0.12),
                  AppTheme.lightGreen.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.successGreen.withValues(alpha: 0.3),
              ),
            ),
            child: const Row(
              children: [
                Text('🌱', style: TextStyle(fontSize: 24)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Follow these recommendations for best results. Consult a local agronomist if symptoms persist.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (disease.treatment.trim().isNotEmpty) ...[
            const Text(
              'Recommended Treatment',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepBrown,
              ),
            ),
            const SizedBox(height: 10),
            _TreatmentInformationCard(
              icon: Icons.medical_services_outlined,
              title: 'Treatment',
              text: disease.treatment,
              color: AppTheme.warningOrange,
            ),
            const SizedBox(height: 18),
          ],

          if (disease.prevention.trim().isNotEmpty) ...[
            const Text(
              'Prevention',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepBrown,
              ),
            ),
            const SizedBox(height: 10),
            _TreatmentInformationCard(
              icon: Icons.shield_outlined,
              title: 'Prevention',
              text: disease.prevention,
              color: AppTheme.successGreen,
            ),
            const SizedBox(height: 18),
          ],

          if (disease.suggestions.isNotEmpty) ...[
            const Text(
              'Suggested Actions',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepBrown,
              ),
            ),
            const SizedBox(height: 10),
            ...disease.suggestions.map(
              (suggestion) => _SuggestionCard(text: suggestion),
            ),
          ],

          if (disease.treatment.trim().isEmpty &&
              disease.prevention.trim().isEmpty &&
              disease.suggestions.isEmpty)
            const _EmptyInformationCard(
              icon: Icons.info_outline_rounded,
              message: 'No treatment information is available.',
            ),
        ],
      ),
    );
  }
}

class _TreatmentInformationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color color;

  const _TreatmentInformationCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF3D2B1F),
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

class _SuggestionCard extends StatelessWidget {
  final String text;
  const _SuggestionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(
              color: AppTheme.lightGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF3D2B1F),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bullet Item ────────────────────────────────────────────────────────────────
class _BulletItem extends StatelessWidget {
  final String text;
  final Color color;

  const _BulletItem({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF3D2B1F),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Action Bar ──────────────────────────────────────────────────────────
class _BottomActionBar extends StatelessWidget {
  final VoidCallback onScanAgain;
  final VoidCallback onSaveReport;
  final bool isSaving;
  final bool isSaved;

  const _BottomActionBar({
    required this.onScanAgain,
    required this.onSaveReport,
    required this.isSaving,
    required this.isSaved,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isSaving ? null : onScanAgain,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppTheme.primaryGreen,
                ),
                label: const Text(
                  'Scan Again',
                  style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppTheme.primaryGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isSaving ? null : onSaveReport,
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isSaved
                            ? Icons.bookmark_remove_rounded
                            : Icons.save_alt_rounded,
                      ),
                label: Text(
                  isSaving
                      ? (isSaved ? 'Removing...' : 'Saving...')
                      : isSaved
                      ? 'Unsave Report'
                      : 'Save Report',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: isSaved
                      ? Colors.red.shade600
                      : AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade400,
                  disabledForegroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
