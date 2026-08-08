import 'package:flutter/material.dart';
import '../models/applicant_model.dart';
import '../services/supabase_service.dart';
import '../services/gemini_risk_service.dart';

class OnboardingProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final GeminiRiskService _geminiService = GeminiRiskService();

  List<ApplicantModel> _applications = [];
  bool _isLoading = false;

  List<ApplicantModel> get applications => _applications;
  bool get isLoading => _isLoading;

  List<ApplicantModel> get pendingApplications =>
      _applications.where((app) => app.status == 'pending').toList();

  List<ApplicantModel> get eddQueue =>
      _applications.where((app) => app.riskLevel == 'High' && app.status == 'pending').toList();

  Map<String, int> get riskDistribution {
    int low = 0;
    int medium = 0;
    int high = 0;

    for (var app in _applications) {
      if (app.riskLevel == 'Low') low++;
      else if (app.riskLevel == 'Medium') medium++;
      else if (app.riskLevel == 'High') high++;
    }

    return {'Low': low, 'Medium': medium, 'High': high};
  }

  OnboardingProvider() {
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    _setLoading(true);
    final data = await _supabaseService.fetchAllApplications();
    if (data != null) {
      _applications = data;
    }
    _setLoading(false);
  }

  Future<bool> submitApplication(ApplicantModel applicant) async {
    _setLoading(true);

    // 1. Insert to Supabase to get ID
    final insertedId = await _supabaseService.insertApplication(applicant);
    if (insertedId == null) {
      // Error handling logic could go here, e.g. throw an exception
      _setLoading(false);
      return false;
    }

    final savedApplicant = applicant.copyWith(id: insertedId);
    
    // Add to local list optimistically as pending assessment
    _applications.insert(0, savedApplicant);
    notifyListeners();

    // 2. Call Gemini
    final assessment = await _geminiService.assessRisk(savedApplicant);

    // 3. Update Supabase
    final success = await _supabaseService.updateApplicationRisk(
      insertedId,
      assessment.riskLevel,
      assessment.confidenceScore,
      assessment.reasoning,
      assessment.eddRecommended,
    );

    if (success) {
      // 4. Update local list
      final index = _applications.indexWhere((app) => app.id == insertedId);
      if (index != -1) {
        _applications[index] = _applications[index].copyWith(
          riskLevel: assessment.riskLevel,
          confidenceScore: assessment.confidenceScore,
          reasoning: assessment.reasoning,
          eddRecommended: assessment.eddRecommended,
        );
      }
    }
    
    _setLoading(false);
    return true;
  }

  Future<void> updateStatus(String id, String newStatus) async {
    _setLoading(true);
    final success = await _supabaseService.updateApplicationStatus(id, newStatus);
    if (success) {
      final index = _applications.indexWhere((app) => app.id == id);
      if (index != -1) {
        _applications[index] = _applications[index].copyWith(status: newStatus);
      }
    }
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
