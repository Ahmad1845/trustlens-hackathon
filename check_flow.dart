import 'dart:io';
import 'package:supabase/supabase.dart';
import 'package:dio/dio.dart';

void main() async {
  print('Reading .env file...');
  final envFile = File('.env');
  final envLines = await envFile.readAsLines();
  
  String? supabaseUrl;
  String? supabaseKey;
  String? groqKey;

  for (var line in envLines) {
    if (line.startsWith('SUPABASE_URL=')) supabaseUrl = line.substring('SUPABASE_URL='.length).trim();
    if (line.startsWith('SUPABASE_ANON_KEY=')) supabaseKey = line.substring('SUPABASE_ANON_KEY='.length).trim();
    if (line.startsWith('GROQ_API_KEY=')) groqKey = line.substring('GROQ_API_KEY='.length).trim();
  }

  print('Testing Supabase Connection...');
  try {
    final supabase = SupabaseClient(supabaseUrl!, supabaseKey!);
    final res = await supabase.from('applications').select().limit(1);
    print('✅ Supabase connected successfully! (Table exists, returned ${res.length} rows)');
  } catch (e) {
    print('❌ Supabase Error: $e');
  }

  print('\nTesting Groq API Connection (llama-3.3-70b-versatile)...');
  try {
    if (groqKey == null || groqKey.isEmpty) {
      print('❌ Error: GROQ_API_KEY is empty in .env');
      exit(1);
    }
    
    final dio = Dio();
    final response = await dio.post(
      'https://api.groq.com/openai/v1/chat/completions',
      options: Options(
        headers: {
          'Authorization': 'Bearer $groqKey',
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'model': 'llama-3.3-70b-versatile',
        'messages': [
          {'role': 'user', 'content': 'Say "Groq is working!"'}
        ],
      },
    );
    final text = response.data['choices'][0]['message']['content'];
    print('✅ Groq connected! Response: "$text"');
  } catch (e) {
    if (e is DioException) {
      print('❌ Groq API Rejected the Key. Server says: ${e.response?.data ?? e.message}');
    } else {
      print('❌ Groq Error: $e');
    }
  }
  
  exit(0);
}
