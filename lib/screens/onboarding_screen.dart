import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/applicant_model.dart';
import '../providers/onboarding_provider.dart';
import '../services/cnic_validator.dart';
import '../app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _cnicController = TextEditingController();
  final _incomeController = TextEditingController();
  final _volumeController = TextEditingController();
  final _cityController = TextEditingController();

  String _employmentType = 'salaried';
  String _purpose = 'personal';
  bool _submitted = false;
  bool _isScanning = false;
  bool _isVerified = false;

  void _simulateScan() async {
    setState(() => _isScanning = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isScanning = false;
        _isVerified = true;
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final applicant = ApplicantModel(
        name: _nameController.text,
        cnic: _cnicController.text,
        income: double.parse(_incomeController.text),
        employmentType: _employmentType,
        purpose: _purpose,
        expectedVolume: double.parse(_volumeController.text),
        city: _cityController.text,
      );

      final success = await context.read<OnboardingProvider>().submitApplication(applicant);
      
      if (success) {
        setState(() {
          _submitted = true;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Database Error: RLS Policy is blocking the save!'),
              backgroundColor: Colors.red,
            )
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<OnboardingProvider>().isLoading;

    if (_submitted && !isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80).animate().scale(curve: Curves.easeOutBack),
            const SizedBox(height: 16),
            const Text('Application Received\nUnder Review', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)).animate().fade().slideY(),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _submitted = false;
                  _formKey.currentState?.reset();
                  _nameController.clear();
                  _cnicController.clear();
                  _incomeController.clear();
                  _volumeController.clear();
                  _cityController.clear();
                  _isVerified = false;
                });
              },
              child: const Text('Start New Application'),
            )
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStep(1, 'Identify', true),
                Container(width: 40, height: 2, color: AppTheme.primaryColor),
                _buildStep(2, 'Business', false),
                Container(width: 40, height: 2, color: Colors.white24),
                _buildStep(3, 'Review', false),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Business Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            const Text('Please provide the core operational details of your entity to establish baseline compliance parameters.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cnicController,
              decoration: const InputDecoration(labelText: 'CNIC (XXXXX-XXXXXXX-X)'),
              validator: CnicValidator.validate,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _employmentType,
              decoration: const InputDecoration(labelText: 'Employment Type'),
              items: const [
                DropdownMenuItem(value: 'salaried', child: Text('Salaried')),
                DropdownMenuItem(value: 'self_employed', child: Text('Self Employed')),
                DropdownMenuItem(value: 'unemployed', child: Text('Unemployed')),
                DropdownMenuItem(value: 'student', child: Text('Student')),
              ],
              onChanged: (v) => setState(() => _employmentType = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _incomeController,
              decoration: const InputDecoration(labelText: 'Declared Monthly Income (PKR)'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _volumeController,
              decoration: const InputDecoration(labelText: 'Expected Monthly Volume (PKR)'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _purpose,
              decoration: const InputDecoration(labelText: 'Purpose of Account'),
              items: const [
                DropdownMenuItem(value: 'personal', child: Text('Personal Use')),
                DropdownMenuItem(value: 'business', child: Text('Business Transactions')),
                DropdownMenuItem(value: 'receiving_payments', child: Text('Receiving Payments')),
                DropdownMenuItem(value: 'savings', child: Text('Savings')),
              ],
              onChanged: (v) => setState(() => _purpose = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(labelText: 'City'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            
            // Document Scan Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isVerified ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _isVerified ? Colors.green : Colors.grey.withOpacity(0.5))
              ),
              child: Row(
                children: [
                  Icon(_isVerified ? Icons.verified_user : Icons.document_scanner, color: _isVerified ? Colors.green : Colors.grey),
                  const SizedBox(width: 16),
                  Expanded(child: Text(_isVerified ? 'Identity Verified via NADRA' : 'Scan CNIC required')),
                  if (!_isVerified)
                    TextButton(
                      onPressed: _isScanning ? null : _simulateScan,
                      child: _isScanning 
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Scan Now'),
                    )
                ],
              ),
            ).animate().fadeIn(),
            
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: (isLoading || !_isVerified) ? null : _submit,
              child: isLoading 
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                      SizedBox(width: 12),
                      Text('Evaluating application...')
                    ],
                  )
                : const Text('Submit Application', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primaryColor : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: isActive ? AppTheme.primaryColor : Colors.white24, width: 2),
          ),
          child: Center(
            child: isActive 
                ? const Icon(Icons.check, size: 16, color: Colors.black)
                : Text(step.toString(), style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, color: isActive ? Colors.white : Colors.white54)),
      ],
    );
  }
}
