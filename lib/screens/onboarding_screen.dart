import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/applicant_model.dart';
import '../providers/onboarding_provider.dart';
import '../services/cnic_validator.dart';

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

      await context.read<OnboardingProvider>().submitApplication(applicant);
      
      setState(() {
        _submitted = true;
      });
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
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 16),
            const Text('Application Received\nUnder Review', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
            Text('Customer Onboarding', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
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
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: isLoading ? null : _submit,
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
}
