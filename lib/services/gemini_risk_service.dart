import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:dio/dio.dart';
import '../models/applicant_model.dart';

class AssessmentResult {
  final String riskLevel;
  final double confidenceScore;
  final String reasoning;
  final bool eddRecommended;

  AssessmentResult({
    required this.riskLevel,
    required this.confidenceScore,
    required this.reasoning,
    required this.eddRecommended,
  });

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    return AssessmentResult(
      riskLevel: json['riskLevel'] as String,
      confidenceScore: (json['confidenceScore'] as num).toDouble(),
      reasoning: json['reasoning'] as String,
      eddRecommended: json['eddRecommended'] as bool,
    );
  }
}

class GeminiRiskService { // Kept name for compatibility
  final Dio _dio = Dio();

  Future<AssessmentResult> assessRisk(ApplicantModel applicant) async {
    try {
      final apiKey = dotenv.env['GROQ_API_KEY']?.trim();
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('GROQ_API_KEY is missing from .env');
      }

      final prompt = '''
You are a compliance risk analyst for a digital wallet onboarding system in Pakistan.

Analyze the following applicant information as a WHOLE, not as isolated fields:
- Name: ${applicant.name}
- Employment Type: ${applicant.employmentType}
- Declared Monthly Income (PKR): ${applicant.income}
- Expected Monthly Transaction Volume (PKR): ${applicant.expectedVolume}
- Purpose of Account: ${applicant.purpose}
- City: ${applicant.city}

IMPORTANT REASONING RULES:
1. Distinguish between signals that are UNUSUAL BUT PLAUSIBLE versus signals that are
   UNUSUAL AND INCONSISTENT.
2. Do not default to High risk purely because income is informal, low, or self-employed.
3. Your reasoning must reference the SPECIFIC field values from this applicant.
4. If signals are genuinely ambiguous or insufficient to confidently classify, say so explicitly.

Return ONLY valid JSON, no markdown formatting, no preamble, in this exact schema:
{
  "riskLevel": "Low" | "Medium" | "High",
  "confidenceScore": <number 0-100>,
  "reasoning": "<specific, field-referencing explanation, 2-3 sentences>",
  "eddRecommended": <true if riskLevel is High, false otherwise>
}
''';

      final response = await _dio.post(
        'https://api.groq.com/openai/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': 'llama-3.3-70b-versatile', // Reliable Groq model
          'messages': [
            {
              'role': 'system',
              'content': 'You are a strict JSON API that returns only valid JSON matching the requested schema. Do not include markdown code blocks.'
            },
            {
              'role': 'user',
              'content': prompt
            }
          ],
          'temperature': 0.1,
          'response_format': {'type': 'json_object'}
        },
      );

      var responseText = response.data['choices'][0]['message']['content'] as String;
      
      // Clean up markdown if returned despite instructions
      responseText = responseText.replaceAll('```json', '').replaceAll('```', '').trim();
      
      final Map<String, dynamic> jsonResponse = jsonDecode(responseText);
      return AssessmentResult.fromJson(jsonResponse);
    } catch (e) {
      if (e is DioException) {
        print('Groq API Error: ${e.response?.data ?? e.message}');
      } else {
        print('Groq API Error: $e');
      }
      return _fallbackAssessment(applicant);
    }
  }

  AssessmentResult _fallbackAssessment(ApplicantModel applicant) {
    double ratio = 0;
    if (applicant.income > 0) {
      ratio = applicant.expectedVolume / applicant.income;
    } else {
      ratio = 999;
    }

    String riskLevel;
    bool eddRecommended;
    String reasoning;

    if (ratio > 20) {
      riskLevel = 'High';
      eddRecommended = true;
      reasoning = 'Assessed via fallback logic due to connectivity issue. Expected volume is significantly higher (>20x) than declared income.';
    } else if (ratio >= 5) {
      riskLevel = 'Medium';
      eddRecommended = false;
      reasoning = 'Assessed via fallback logic due to connectivity issue. Expected volume is moderately high relative to income.';
    } else {
      riskLevel = 'Low';
      eddRecommended = false;
      reasoning = 'Assessed via fallback logic due to connectivity issue. Expected volume is consistent with declared income.';
    }

    return AssessmentResult(
      riskLevel: riskLevel,
      confidenceScore: 50.0,
      reasoning: reasoning,
      eddRecommended: eddRecommended,
    );
  }
}
