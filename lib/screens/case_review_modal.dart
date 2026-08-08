import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/applicant_model.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/risk_badge.dart';

class CaseReviewModal extends StatelessWidget {
  final ApplicantModel applicant;

  const CaseReviewModal({Key? key, required this.applicant}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Case Review',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                RiskBadge(riskLevel: applicant.riskLevel),
              ],
            ),
            const Divider(height: 32),
            _buildInfoRow('Name', applicant.name),
            _buildInfoRow('CNIC', applicant.cnic),
            _buildInfoRow('Employment', applicant.employmentType),
            _buildInfoRow('Income (PKR)', applicant.income.toStringAsFixed(0)),
            _buildInfoRow('Expected Volume (PKR)', applicant.expectedVolume.toStringAsFixed(0)),
            _buildInfoRow('Purpose', applicant.purpose),
            _buildInfoRow('City', applicant.city),
            const SizedBox(height: 16),
            const Text(
              'AI Reasoning',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                applicant.reasoning ?? 'No reasoning provided.',
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
            const SizedBox(height: 8),
            if (applicant.confidenceScore != null)
              Text(
                'Confidence Score: ${applicant.confidenceScore}%',
                style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
              ),
            const SizedBox(height: 24),
            if (applicant.status == 'pending')
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () {
                      context.read<OnboardingProvider>().updateStatus(applicant.id!, 'approved');
                      Navigator.pop(context);
                    },
                    child: const Text('Approve'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700]),
                    onPressed: () {
                      context.read<OnboardingProvider>().updateStatus(applicant.id!, 'escalated');
                      Navigator.pop(context);
                    },
                    child: const Text('Escalate'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () {
                      context.read<OnboardingProvider>().updateStatus(applicant.id!, 'rejected');
                      Navigator.pop(context);
                    },
                    child: const Text('Reject'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
