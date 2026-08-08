import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/applicant_model.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/risk_badge.dart';
import '../widgets/risk_distribution_chart.dart';
import 'case_review_modal.dart';
import '../app_theme.dart';

class OfficerDashboardScreen extends StatelessWidget {
  const OfficerDashboardScreen({Key? key}) : super(key: key);

  void _showCaseReview(BuildContext context, ApplicantModel applicant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: MediaQuery.of(context).padding.top + 40,
        ),
        child: CaseReviewModal(applicant: applicant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final allApps = provider.applications;
    final eddQueue = provider.eddQueue;
    final distribution = provider.riskDistribution;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Compliance Dashboard', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          // Summary Cards Row
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Total\nApplications',
                  value: allApps.length.toString(),
                  icon: LucideIcons.fileText,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: 'EDD\nQueue',
                  value: eddQueue.length.toString(),
                  icon: LucideIcons.alertTriangle,
                  color: AppTheme.riskHigh,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Chart Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Risk Distribution', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: RiskDistributionChart(distribution: distribution),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // EDD Queue Section
          const Text('Enhanced Due Diligence (EDD) Queue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.riskHigh)),
          const SizedBox(height: 12),
          if (eddQueue.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(child: Text('No cases in EDD queue. All clear! 🎉')),
            )
          else
            ...eddQueue.map((app) => _buildApplicationCard(context, app)),

          const SizedBox(height: 32),
          
          // All Applications Section
          const Text('Recent Applications (All)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ...allApps.map((app) => _buildApplicationCard(context, app)),
        ],
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, ApplicantModel app) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => _showCaseReview(context, app),
        title: Text(app.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Status: ${app.status.toUpperCase()}'),
        trailing: RiskBadge(riskLevel: app.riskLevel),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }
}
