import 'dart:io';
import 'package:supabase/supabase.dart';

void main() async {
  final envFile = File('.env');
  final envLines = await envFile.readAsLines();
  
  String? supabaseUrl;
  String? supabaseKey;

  for (var line in envLines) {
    if (line.startsWith('SUPABASE_URL=')) supabaseUrl = line.substring('SUPABASE_URL='.length).trim();
    if (line.startsWith('SUPABASE_ANON_KEY=')) supabaseKey = line.substring('SUPABASE_ANON_KEY='.length).trim();
  }

  final supabase = SupabaseClient(supabaseUrl!, supabaseKey!);

  final mockData = [
    {
      'name': 'Ali Khan',
      'cnic': '35202-1234567-1',
      'income': 45000,
      'employment_type': 'salaried',
      'expected_volume': 25000,
      'purpose': 'personal',
      'city': 'Lahore',
      'status': 'pending',
      'risk_level': 'Low',
      'confidence_score': 95.0,
      'reasoning': 'Income perfectly matches expected volume. Standard salaried profile.',
      'edd_recommended': false,
    },
    {
      'name': 'Usman Tariq',
      'cnic': '42101-7654321-9',
      'income': 15000,
      'employment_type': 'unemployed',
      'expected_volume': 800000,
      'purpose': 'business',
      'city': 'Karachi',
      'status': 'pending',
      'risk_level': 'High',
      'confidence_score': 98.0,
      'reasoning': 'Extremely suspicious ratio. Expected volume is 50x declared income. Claims unemployed but opening a business account.',
      'edd_recommended': true,
    },
    {
      'name': 'Fatima Ahmed',
      'cnic': '61101-1122334-4',
      'income': 120000,
      'employment_type': 'self_employed',
      'expected_volume': 300000,
      'purpose': 'receiving_payments',
      'city': 'Islamabad',
      'status': 'pending',
      'risk_level': 'Medium',
      'confidence_score': 75.0,
      'reasoning': 'Self-employed receiving payments. Volume is slightly high but plausible for a freelancer.',
      'edd_recommended': false,
    }
  ];

  print('Attempting to seed \${mockData.length} mock applications...');

  try {
    for (var app in mockData) {
      await supabase.from('applications').insert(app);
      final name = app['name'];
      print('✅ Inserted: $name');
    }
    print('Seed complete! Refresh the app to see the data and the pie chart!');
  } catch (e) {
    print('❌ FAILED TO SEED: $e');
    print('Make sure Row Level Security (RLS) is disabled on the applications table!');
  }

  exit(0);
}
