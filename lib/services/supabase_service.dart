import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/applicant_model.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> insertApplication(ApplicantModel applicant) async {
    try {
      final response = await _supabase.from('applications').insert(applicant.toJson()).select('id').single();
      return response['id'] as String;
    } catch (e) {
      print('Supabase Error (insertApplication): \$e');
      return null;
    }
  }

  Future<bool> updateApplicationRisk(String id, String riskLevel, double confidenceScore, String reasoning, bool eddRecommended) async {
    try {
      await _supabase.from('applications').update({
        'risk_level': riskLevel,
        'confidence_score': confidenceScore,
        'reasoning': reasoning,
        'edd_recommended': eddRecommended,
      }).eq('id', id);
      return true;
    } catch (e) {
      print('Supabase Error (updateApplicationRisk): \$e');
      return false;
    }
  }

  Future<bool> updateApplicationStatus(String id, String status) async {
    try {
      await _supabase.from('applications').update({
        'status': status,
      }).eq('id', id);
      return true;
    } catch (e) {
      print('Supabase Error (updateApplicationStatus): \$e');
      return false;
    }
  }

  Future<List<ApplicantModel>?> fetchAllApplications() async {
    try {
      final response = await _supabase.from('applications').select().order('created_at', ascending: false);
      final List<dynamic> data = response;
      return data.map((json) => ApplicantModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Supabase Error (fetchAllApplications): \$e');
      return null;
    }
  }
}
