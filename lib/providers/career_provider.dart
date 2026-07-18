import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/groq_service.dart';
import '../services/prompt_service.dart';

class CareerProvider extends ChangeNotifier {
  final GroqService _groqService = GroqService();
  final PromptService _promptService = PromptService();

  Map<String, dynamic>? assessmentResult;
  Map<String, dynamic>? recommendationResult;
  Map<String, dynamic>? roadmap;
  Map<String, dynamic>? careerTrends;
  Map<String, dynamic>? collegeRecommendations;
  Map<String, dynamic>? scholarshipRecommendations;
  Map<String, dynamic>? skillGapResult;
  Map<String, dynamic>? courseRecommendations;
  Map<String, dynamic>? resumeAnalysis;
  Map<String, dynamic>? mockInterview;
  Map<String, dynamic>? careerComparison;
  Map<String, dynamic>? dailyTip;
  Map<String, dynamic>? careerReport;
  List<Map<String, dynamic>> chatMessages = [];
  List<Map<String, dynamic>> savedCareers = [];
  Map<String, dynamic>? lastAssessmentAnswers;

  Map<String, dynamic> userProfile = {
    'displayName': 'Demo User',
    'email': 'demo@nextpath.ai',
    'university': '',
    'phone': '',
    'classYear': '',
    'gpa': '',
    'twoFactorAuth': false,
    'aiDataUsage': true,
  };

  List<Map<String, String>> academicHistory = [];
  List<Map<String, String>> certificates = [];

  bool isLoadingAssessment = false;
  bool isLoadingRoadmap = false;
  bool isLoadingTrends = false;
  bool isLoadingChat = false;
  bool isLoadingColleges = false;
  bool isLoadingScholarships = false;
  bool isLoadingSkillGap = false;
  bool isLoadingCourses = false;
  bool isLoadingResume = false;
  bool isLoadingInterview = false;
  bool isLoadingComparison = false;
  bool isLoadingDailyTip = false;
  bool isLoadingReport = false;
  String? errorMessage;

  void _setError(String? message) {
    errorMessage = message;
    notifyListeners();
  }

  void updateProfile(Map<String, dynamic> updates) {
    userProfile = {...userProfile, ...updates};
    notifyListeners();
  }

  void addAcademicEntry(String institution, String degree, String period) {
    academicHistory.add({
      'institution': institution,
      'degree': degree,
      'period': period,
    });
    notifyListeners();
  }

  void addCertificate(String name, String issuer, String expiry) {
    certificates.add({
      'name': name,
      'issuer': issuer,
      'expiry': expiry,
    });
    notifyListeners();
  }

  void saveCareer(Map<String, dynamic> career) {
    final title = career['title'] as String? ?? '';
    if (title.isEmpty) return;
    if (savedCareers.any((c) => c['title'] == title)) return;
    savedCareers.add(Map<String, dynamic>.from(career));
    notifyListeners();
  }

  void removeSavedCareer(String title) {
    savedCareers.removeWhere((c) => c['title'] == title);
    notifyListeners();
  }

  bool isCareerSaved(String title) {
    return savedCareers.any((c) => c['title'] == title);
  }

  Future<void> takeAssessment(Map<String, dynamic> answers) async {
    isLoadingAssessment = true;
    _setError(null);

    try {
      lastAssessmentAnswers = Map<String, dynamic>.from(answers);
      final assessmentPrompt = _promptService.getCareerAssessmentPrompt(answers);
      assessmentResult = await _groqService.getChatCompletion(assessmentPrompt);

      final profileForRecommendations = {
        ...answers,
        ...assessmentResult!,
      };
      final recommendationsPrompt =
          _promptService.getCareerRecommendationsPrompt(profileForRecommendations);
      recommendationResult = await _groqService.getChatCompletion(recommendationsPrompt);
    } catch (e) {
      _setError('Assessment failed: $e');
      if (kDebugMode) {
        print('Error in assessment: $e');
      }
      rethrow;
    } finally {
      isLoadingAssessment = false;
      notifyListeners();
    }
  }

  Future<void> generateRoadmap(
    String currentSkills,
    String targetCareer,
    String timeline,
  ) async {
    if (targetCareer.trim().isEmpty) {
      throw Exception('Please enter a target career.');
    }

    isLoadingRoadmap = true;
    _setError(null);

    try {
      final prompt = _promptService.getLearningRoadmapPrompt(
        currentSkills,
        targetCareer,
        timeline.isEmpty ? '6 months' : timeline,
      );
      roadmap = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Roadmap generation failed: $e');
      rethrow;
    } finally {
      isLoadingRoadmap = false;
      notifyListeners();
    }
  }

  Future<void> getSkillGap(String currentSkills, String targetCareer) async {
    if (targetCareer.trim().isEmpty) {
      throw Exception('Please enter a target career.');
    }

    isLoadingSkillGap = true;
    _setError(null);

    try {
      final prompt = _promptService.getSkillGapPrompt(currentSkills, targetCareer);
      skillGapResult = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Skill gap analysis failed: $e');
      rethrow;
    } finally {
      isLoadingSkillGap = false;
      notifyListeners();
    }
  }

  Future<void> getCourseRecommendations(String career, String skillLevel) async {
    if (career.trim().isEmpty) {
      throw Exception('Please enter a career or field.');
    }

    isLoadingCourses = true;
    _setError(null);

    try {
      final prompt = _promptService.getCourseRecommendationsPrompt(
        career,
        skillLevel.isEmpty ? 'Beginner' : skillLevel,
      );
      courseRecommendations = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Course search failed: $e');
      rethrow;
    } finally {
      isLoadingCourses = false;
      notifyListeners();
    }
  }

  Future<void> analyzeResume(String resumeText, String targetCareer) async {
    if (resumeText.trim().isEmpty) {
      throw Exception('Please paste your resume text.');
    }

    isLoadingResume = true;
    _setError(null);

    try {
      final prompt = _promptService.getResumeAnalysisPrompt(
        resumeText,
        targetCareer.isEmpty ? 'General' : targetCareer,
      );
      resumeAnalysis = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Resume analysis failed: $e');
      rethrow;
    } finally {
      isLoadingResume = false;
      notifyListeners();
    }
  }

  Future<void> generateMockInterview(String career, String experienceLevel) async {
    if (career.trim().isEmpty) {
      throw Exception('Please enter a career title.');
    }

    isLoadingInterview = true;
    _setError(null);

    try {
      final prompt = _promptService.getMockInterviewPrompt(
        career,
        experienceLevel.isEmpty ? 'Entry Level' : experienceLevel,
      );
      mockInterview = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Interview generation failed: $e');
      rethrow;
    } finally {
      isLoadingInterview = false;
      notifyListeners();
    }
  }

  Future<void> compareCareers(String career1, String career2) async {
    if (career1.trim().isEmpty || career2.trim().isEmpty) {
      throw Exception('Please enter both career titles.');
    }

    isLoadingComparison = true;
    _setError(null);

    try {
      final prompt = _promptService.getCareerComparisonPrompt(career1, career2);
      careerComparison = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Career comparison failed: $e');
      rethrow;
    } finally {
      isLoadingComparison = false;
      notifyListeners();
    }
  }

  Future<void> fetchDailyTip() async {
    isLoadingDailyTip = true;
    _setError(null);

    try {
      final profile = lastAssessmentAnswers ?? userProfile;
      final prompt = _promptService.getDailyTipPrompt(profile);
      dailyTip = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Failed to load daily tip: $e');
      rethrow;
    } finally {
      isLoadingDailyTip = false;
      notifyListeners();
    }
  }

  Future<void> generateCareerReport() async {
    isLoadingReport = true;
    _setError(null);

    try {
      final profile = lastAssessmentAnswers ?? userProfile;
      final recommendations = recommendationResult?['recommendations'] as List? ?? [];
      final prompt = _promptService.getCareerReportPrompt(
        profile,
        assessmentResult,
        recommendations,
      );
      careerReport = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Report generation failed: $e');
      rethrow;
    } finally {
      isLoadingReport = false;
      notifyListeners();
    }
  }

  Future<void> downloadCareerReportPdf() async {
    if (careerReport == null) {
      await generateCareerReport();
    }
    if (careerReport == null) return;

    final report = careerReport!;
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              report['title'] ?? 'Career Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Executive Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Text(report['executiveSummary'] ?? ''),
          pw.SizedBox(height: 20),
          if (report['topCareers'] != null) ...[
            pw.Text('Top Career Matches', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            ...(report['topCareers'] as List).map((c) => pw.Bullet(
                  text: '${c['title']} (${c['match']}%): ${c['summary']}',
                )),
            pw.SizedBox(height: 20),
          ],
          if (report['skillDevelopmentPlan'] != null) ...[
            pw.Text('Skill Development Plan', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            ...(report['skillDevelopmentPlan'] as List).map((s) => pw.Bullet(text: s.toString())),
            pw.SizedBox(height: 20),
          ],
          if (report['nextSteps'] != null) ...[
            pw.Text('Next Steps', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            ...(report['nextSteps'] as List).map((s) => pw.Bullet(text: s.toString())),
            pw.SizedBox(height: 20),
          ],
          if (report['timeline'] != null) ...[
            pw.Text('Timeline', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Text(report['timeline']),
          ],
          pw.SizedBox(height: 40),
          pw.Text(
            'Generated by NextPath AI',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  Future<void> getCareerTrends(String career) async {
    if (career.trim().isEmpty) {
      throw Exception('Please enter a career title.');
    }

    isLoadingTrends = true;
    _setError(null);

    try {
      final prompt = _promptService.getFutureTrendsPrompt(career);
      careerTrends = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Failed to load career insights: $e');
      rethrow;
    } finally {
      isLoadingTrends = false;
      notifyListeners();
    }
  }

  Future<void> getCollegeRecommendations(
    String career,
    String location,
    String budget,
    String educationLevel,
  ) async {
    if (career.trim().isEmpty) {
      throw Exception('Please enter a field of study or career.');
    }

    isLoadingColleges = true;
    _setError(null);

    try {
      final prompt = _promptService.getCollegeRecommendationsPrompt(
        career,
        location,
        budget,
        educationLevel,
      );
      collegeRecommendations = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('College search failed: $e');
      rethrow;
    } finally {
      isLoadingColleges = false;
      notifyListeners();
    }
  }

  Future<void> getScholarshipRecommendations(
    String field,
    String educationLevel,
  ) async {
    if (field.trim().isEmpty) {
      throw Exception('Please enter a field of study.');
    }

    isLoadingScholarships = true;
    _setError(null);

    try {
      final prompt = _promptService.getScholarshipRecommendationsPrompt(
        field,
        educationLevel.isEmpty ? 'High School' : educationLevel,
      );
      scholarshipRecommendations = await _groqService.getChatCompletion(prompt);
    } catch (e) {
      _setError('Scholarship search failed: $e');
      rethrow;
    } finally {
      isLoadingScholarships = false;
      notifyListeners();
    }
  }

  Future<void> sendChatMessage(String message) async {
    chatMessages.add({
      'text': message,
      'isUser': true,
    });
    isLoadingChat = true;
    _setError(null);
    notifyListeners();

    try {
      final List<Map<String, String>> history = chatMessages.map((m) {
        return {
          'role': (m['isUser'] as bool) ? 'user' : 'assistant',
          'content': m['text'] as String,
        };
      }).toList();
      final response = await _groqService.getChatbotResponse(message, history);
      chatMessages.add({
        'text': response,
        'isUser': false,
      });
    } catch (e) {
      chatMessages.add({
        'text': 'Sorry, I encountered an error. Please try again.',
        'isUser': false,
      });
      _setError('Chat error: $e');
    } finally {
      isLoadingChat = false;
      notifyListeners();
    }
  }

  void clearChat() {
    chatMessages = [
      {
        'text': 'Chat cleared. How can I help with your career today?',
        'isUser': false,
      },
    ];
    notifyListeners();
  }

  void ensureWelcomeMessage() {
    if (chatMessages.isEmpty) {
      chatMessages.add({
        'text':
            'Hi! I\'m your NextPath AI career guide. Ask me about careers, skills, colleges, or your learning path.',
        'isUser': false,
      });
      notifyListeners();
    }
  }

  String? get topRecommendedCareer {
    final recs = recommendationResult?['recommendations'] as List?;
    if (recs == null || recs.isEmpty) return null;
    return recs[0]['title'] as String?;
  }

  List<String> get suggestedSkills {
    final recs = recommendationResult?['recommendations'] as List?;
    if (recs != null && recs.isNotEmpty) {
      final skills = recs[0]['requiredSkills'] as List?;
      if (skills != null && skills.isNotEmpty) {
        return skills.take(3).map((s) => s.toString()).toList();
      }
    }
    final strengths = assessmentResult?['strengths'] as List?;
    if (strengths != null && strengths.isNotEmpty) {
      return strengths.take(3).map((s) => s.toString()).toList();
    }
    return ['Communication', 'Problem Solving', 'Teamwork'];
  }
}
