import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AiScheduleService extends ChangeNotifier {
  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;


  final String _apiKey = '';

  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> analyzeSchedule(List<TaskModel> tasks) async {
    if (_apiKey.isEmpty) {
      _errorMessage = "API Key is missing.";
      notifyListeners();
      return;
    }
    if (tasks.isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
      final taskJson = jsonEncode(tasks.map((t) => t.toJson()).toList());

      final prompt = '''
      You are an expert student scheduling assistant. The user has provided the following tasks for their day in JSON format:
      $taskJson
      
      Your job is to analyze these tasks, identify any overlaps or conflicts in their start and end times, and suggest a better plan considering
      their urgency, importance, and required energy level.
      
      Please Provide exactly 4 sections of markdown text:
      1. ### Detected Conflicts
      2. ### Ranked Tasks
      3. ### Recommended Schedule
      4. ### Explanation
      
      Ensure the markdown is well-formatted. Do not include extra text outside of these headers.
      ''';

      print('DEBUG: Sending request to Gemini API...'); // Debug log

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null) {
        print('DEBUG: Response received successfully!');
        print('DEBUG: Raw Response: ${response.text}'); // Dito mo makikita ang sagot ng AI
        _currentAnalysis = _parseResponse(response.text!);
      } else {
        _errorMessage = "Empty response from AI.";
      }

    } catch (e) {
      print('DEBUG: API Error: $e'); // Lalabas dito kung mali ang API Key o model
      _errorMessage = 'Failed to connect to AI: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ScheduleAnalysis _parseResponse(String fullText) {
    String conflicts = "", rankedTasks = "", recommendedSchedule = "", explanation = "";

    // Ginamit ang Case-insensitive matching para hindi mag-error kung nag-iba ang capitalization
    final sections = fullText.split('### ');
    for (var section in sections) {
      final lowercaseSection = section.toLowerCase();
      if (lowercaseSection.startsWith('detected conflicts')) {
        conflicts = section.replaceFirst(RegExp(r'Detected Conflicts', caseSensitive: false), '').trim();
      } else if (lowercaseSection.startsWith('ranked tasks')) {
        rankedTasks = section.replaceFirst(RegExp(r'Ranked Tasks', caseSensitive: false), '').trim();
      } else if (lowercaseSection.startsWith('recommended schedule')) {
        recommendedSchedule = section.replaceFirst(RegExp(r'Recommended Schedule', caseSensitive: false), '').trim();
      } else if (lowercaseSection.startsWith('explanation')) {
        explanation = section.replaceFirst(RegExp(r'Explanation', caseSensitive: false), '').trim();
      }
    }

    return ScheduleAnalysis(
      conflicts: conflicts,
      rankedTasks: rankedTasks,
      recommendedSchedule: recommendedSchedule,
      explanation: explanation,
    );
  }
}