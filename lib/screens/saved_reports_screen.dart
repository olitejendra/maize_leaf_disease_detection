import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/disease_model.dart';
import 'result_screen.dart';

class SavedReportsScreen extends StatelessWidget {
  const SavedReportsScreen({super.key});

  Stream<QuerySnapshot<Map<String, dynamic>>> getSavedReports() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('saved_reports')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> _clearSavedReports(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to clear saved reports.')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear Saved Reports?'),
        content: const Text(
          'This will permanently delete all saved reports. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('saved_reports')
          .get();

      if (snapshot.docs.isEmpty) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved reports are already empty.')),
        );

        return;
      }

      final batch = FirebaseFirestore.instance.batch();

      for (final document in snapshot.docs) {
        batch.delete(document.reference);
      }

      await batch.commit();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved reports cleared successfully.'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    } on FirebaseException catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'You do not have permission to clear saved reports.'
                : 'Unable to clear reports: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to clear saved reports: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,

      appBar: AppBar(
        title: const Text('Saved Reports'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Clear Saved Reports',
            icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
            onPressed: () => _clearSavedReports(context),
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: getSavedReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 52,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Unable to load saved reports',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepBrown,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const _EmptyState();
          }

          final docs = snapshot.data!.docs;

          return Column(
            children: [
              _StatsBanner(savedReports: docs),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    // -------------------------------------------------
                    // CHANGED
                    // Keep the entire Firestore document so that
                    // document.id can be passed to ResultScreen.
                    // -------------------------------------------------

                    final document = docs[index];
                    final data = document.data();

                    return _SavedReportCard(
                      data: data,
                      onTap: () {
                        final name =
                            (data['name'] ??
                                    data['diseaseName'] ??
                                    'Unknown Disease')
                                .toString();

                        final generatedId = name
                            .toLowerCase()
                            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
                            .replaceAll(RegExp(r'^_|_$'), '');

                        final confidenceValue = data['confidence'];

                        final confidence = confidenceValue is num
                            ? confidenceValue.toDouble()
                            : double.tryParse(
                                    confidenceValue?.toString() ?? '',
                                  ) ??
                                  0.0;

                        final colorValue = data['colorHex'];

                        final colorHex = colorValue is num
                            ? colorValue.toInt()
                            : 0xFF2D6A4F;

                        final isHealthy =
                            data['isHealthy'] == true ||
                            name.toLowerCase() == 'healthy';

                        final imagePath = data['imagePath']?.toString();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultScreen(
                              disease: DiseaseInfo(
                                id: (data['id'] ?? generatedId).toString(),

                                name: name,

                                scientificName: (data['scientificName'] ?? '')
                                    .toString(),

                                severity: (data['severity'] ?? 'Unknown')
                                    .toString(),

                                description:
                                    (data['description'] ??
                                            'No description available.')
                                        .toString(),

                                symptoms: _toStringList(data['symptoms']),

                                causes: _toStringList(data['causes']),

                                suggestions: _toStringList(data['suggestions']),

                                colorHex: colorHex,

                                isHealthy: isHealthy,

                                prevention: (data['prevention'] ?? '')
                                    .toString(),

                                treatment: (data['treatment'] ?? '').toString(),
                              ),

                              confidence: confidence,

                              imagePath: imagePath == null || imagePath.isEmpty
                                  ? null
                                  : imagePath,

                              // -------------------------------------
                              // NEW
                              // Tell ResultScreen that this report
                              // already exists in Firestore.
                              // -------------------------------------
                              savedReportId: document.id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

List<String> _toStringList(dynamic value) {
  if (value is! List) {
    return [];
  }

  return value
      .map((item) => item.toString().trim())
      .where((item) => item.isNotEmpty)
      .toList();
}

// ── Stats Banner ───────────────────────────────────────────────────────────────

class _StatsBanner extends StatelessWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> savedReports;

  const _StatsBanner({required this.savedReports});

  @override
  Widget build(BuildContext context) {
    final healthyCount = savedReports.where((h) {
      final data = h.data();

      final isHealthy = data['isHealthy'] == true;

      final name = (data['name'] ?? data['diseaseName'] ?? '')
          .toString()
          .toLowerCase();

      final severity = (data['severity'] ?? '').toString().toLowerCase();

      return isHealthy ||
          name == 'healthy' ||
          severity == 'none' ||
          severity == 'green' ||
          severity == 'healthy';
    }).length;

    final diseaseCount = savedReports.length - healthyCount;

    final avgConf = savedReports.isEmpty
        ? 0.0
        : savedReports.fold<double>(0.0, (sum, document) {
                final value = document.data()['confidence'];

                final confidence = value is num
                    ? value.toDouble()
                    : double.tryParse(value?.toString() ?? '') ?? 0.0;

                return sum + confidence;
              }) /
              savedReports.length;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _StatCell(label: 'Total Reports', value: '${savedReports.length}'),

          const _Divider(),

          _StatCell(
            label: 'Diseases Found',
            value: '$diseaseCount',
            valueColor: AppTheme.errorRed,
          ),

          const _Divider(),

          _StatCell(
            label: 'Healthy',
            value: '$healthyCount',
            valueColor: AppTheme.successGreen,
          ),

          const _Divider(),

          _StatCell(
            label: 'Avg Confidence',
            value: '${avgConf.toStringAsFixed(0)}%',
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCell({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: valueColor ?? AppTheme.primaryGreen,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: Colors.grey.shade200);
  }
}

// ── Saved Report Card ─────────────────────────────────────────────────────────

class _SavedReportCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _SavedReportCard({required this.data, required this.onTap});

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] ?? data['diseaseName'] ?? 'Unknown').toString();

    final description = (data['description'] ?? 'No description available.')
        .toString();

    final severity = (data['severity'] ?? 'Unknown').toString();

    final confidenceValue = data['confidence'];

    final confidence = confidenceValue is num
        ? confidenceValue.toDouble()
        : double.tryParse(confidenceValue?.toString() ?? '') ?? 0.0;

    final colorValue = data['colorHex'];

    final colorHex = colorValue is num ? colorValue.toInt() : 0xFF2D6A4F;

    final createdAt = data['createdAt'];

    String dateText = 'Just now';

    if (createdAt is Timestamp) {
      final date = createdAt.toDate();

      dateText =
          '${date.year}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    final severityColor = _severityColor(severity);

    final isHealthy =
        data['isHealthy'] == true ||
        name.toLowerCase() == 'healthy' ||
        severity.toLowerCase() == 'green' ||
        severity.toLowerCase() == 'none';

    final severityLabel = isHealthy ? 'Healthy' : '$severity Severity';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.deepBrown,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 11,
                        color: Colors.grey.shade400,
                      ),

                      const SizedBox(width: 4),

                      Text(
                        dateText,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Right side - confidence + severity
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: severityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    severityLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: severityColor,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${confidence.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(colorHex),
                  ),
                ),

                Text(
                  'confidence',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                ),
              ],
            ),

            const SizedBox(width: 4),

            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade300,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bookmark_border_rounded,
              size: 72,
              color: AppTheme.primaryGreen,
            ),

            const SizedBox(height: 16),

            const Text(
              'No Saved Reports',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepBrown,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Save a diagnosis report and it will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
