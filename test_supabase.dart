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
  
  print('Attempting to insert test record...');
  try {
    final response = await supabase.from('applications').insert({
      'name': 'Test User',
      'cnic': '12345-1234567-1',
      'income': 50000,
      'employment_type': 'salaried',
      'expected_volume': 10000,
      'purpose': 'personal',
      'city': 'Lahore',
      'status': 'pending',
      'risk_level': 'Pending',
      'confidence_score': 0.0,
      'reasoning': '',
      'edd_recommended': false,
    }).select('id').single();
    final id = response['id'];
    print('SUCCESS! Inserted ID: $id');
  } catch (e) {
    print('INSERTION FAILED: $e');
  }
  exit(0);
}
