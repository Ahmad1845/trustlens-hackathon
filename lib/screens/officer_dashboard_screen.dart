import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/applicant_model.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/risk_badge.dart';
import '../widgets/risk_distribution_chart.dart';
import 'case_review_modal.dart';
import '../app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
class OfficerDashboardScreen extends StatefulWidget {
  const OfficerDashboardScreen({Key? key}) : super(key: key);

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen> {
  String _selectedFilter = 'All';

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
    final distribution = provider.riskDistribution;

    List<ApplicantModel> filteredList = allApps;
    if (_selectedFilter != 'All') {
      filteredList = allApps.where((app) => app.riskLevel == _selectedFilter).toList();
    }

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
                  value: provider.eddQueue.length.toString(),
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
          
          // Filters Section
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'High', 'Medium', 'Low'].map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(filter == 'All' ? 'All Applications' : '$filter Risk'),
                    selected: _selectedFilter == filter,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedFilter = filter);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Applications List
          if (filteredList.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(LucideIcons.shieldCheck, size: 64, color: AppTheme.primaryColor.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    const Text('All clear! 🎉', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                    const SizedBox(height: 8),
                    const Text('No applications match this filter.', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ).animate().fade().scale()
          else
            ...filteredList.map((app) => _buildApplicationCard(context, app)),
        ],
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, ApplicantModel app) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.surfaceColor,
          child: Icon(LucideIcons.user, color: AppTheme.primaryColor),
        ),
        title: Text(app.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Row(
          children: [
            Text('Risk Level: '),
            Text(app.riskLevel?.toUpperCase() ?? 'UNKNOWN', style: TextStyle(
              color: app.riskLevel == 'High' ? AppTheme.riskHigh : (app.riskLevel == 'Medium' ? AppTheme.riskMedium : AppTheme.riskLow),
              fontWeight: FontWeight.bold,
            )),
          ],
        ),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.1),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          onPressed: () => _showCaseReview(context, app),
          child: const Text('Review'),
        ),
      ),
    ).animate().fade(duration: 400.ms).slideX(begin: 0.1);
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
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.premiumGradient(color),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }
}
