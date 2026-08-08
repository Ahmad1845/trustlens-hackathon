import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/applicant_model.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/risk_badge.dart';
import '../app_theme.dart';

class CaseReviewModal extends StatelessWidget {
  final ApplicantModel applicant;

  const CaseReviewModal({Key? key, required this.applicant}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine dial color
    Color dialColor = AppTheme.riskLow;
    if (applicant.riskLevel == 'High') dialColor = AppTheme.riskHigh;
    if (applicant.riskLevel == 'Medium') dialColor = AppTheme.riskMedium;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: const Border(top: BorderSide(color: AppTheme.primaryColor, width: 2)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Case #${applicant.id.toString().substring(0, 8)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                RiskBadge(riskLevel: applicant.riskLevel),
              ],
            ),
            const SizedBox(height: 8),
            const Text('AI Deep-Case Analysis Initiated', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const Divider(height: 32, color: Colors.white12),
            
            // AI Confidence Score Dial
            if (applicant.confidenceScore != null) ...[
              const Center(child: Text('AI Confidence Score', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white))),
              const SizedBox(height: 24),
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        value: applicant.confidenceScore! / 100,
                        strokeWidth: 12,
                        backgroundColor: Colors.white12,
                        color: dialColor,
                      ),
                    ),
                    Column(
                      children: [
                        Text('${applicant.confidenceScore!.toInt()}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white)),
                        const Text('/ 100', style: TextStyle(fontSize: 12, color: Colors.white54)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  applicant.confidenceScore! > 80 ? 'High Confidence' : 'Medium Confidence', 
                  style: TextStyle(color: dialColor, fontWeight: FontWeight.bold)
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Deep Insights Section
            const Text('Deep Insights', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            const SizedBox(height: 16),
            _buildInsightCard(
              icon: Icons.analytics, 
              title: 'Pattern Analysis', 
              description: applicant.reasoning ?? 'No AI reasoning provided.',
              color: AppTheme.primaryColor
            ),
            
            const SizedBox(height: 24),
            const Text('AI Suggested Interview Guide', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (applicant.riskLevel == 'High') ...[
                    _buildGuidePoint('Request verifiable proof of business operations.'),
                    _buildGuidePoint('Verify the exact source of expected funds.'),
                    _buildGuidePoint('Check for any PEP (Politically Exposed Person) connections.'),
                  ] else if (applicant.riskLevel == 'Medium') ...[
                    _buildGuidePoint('Ask for a recent bank statement or pay slip.'),
                    _buildGuidePoint('Clarify the primary purpose of the account.'),
                  ] else ...[
                    _buildGuidePoint('Standard onboarding. No extra questions needed.'),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Decision Required
            const Center(child: Text('Decision Required', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
            const SizedBox(height: 16),
            if (applicant.status == 'pending')
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.riskHigh,
                        side: BorderSide(color: AppTheme.riskHigh.withOpacity(0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Reject', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        context.read<OnboardingProvider>().updateStatus(applicant.id!, 'rejected');
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: AppTheme.backgroundColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Approve', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        context.read<OnboardingProvider>().updateStatus(applicant.id!, 'approved');
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard({required IconData icon, required String title, required String description, required Color color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildGuidePoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.white70))),
        ],
      ),
    );
  }
}
