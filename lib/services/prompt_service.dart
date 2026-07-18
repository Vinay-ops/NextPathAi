class PromptService {
  final String _indianContext = 'Note: The target audience is Indian students. Format all currencies in Indian Rupees (INR) using the ₹ symbol, and provide examples and institutions relevant to India.';

  String getCareerAssessmentPrompt(Map<String, dynamic> profile) {
    return '''
You are an AI career counselor. Analyze the following student profile and return the results as **valid JSON only** (no markdown, no extra text):

Student Profile:
- Education: ${profile['education']}
- Marks/CGPA: ${profile['marks']}
- Stream: ${profile['stream']}
- Skills: ${profile['skills']}
- Interests: ${profile['interests']}
- Hobbies: ${profile['hobbies']}
- Personality Answers: ${profile['personality']}
- Career Goals: ${profile['careerGoals']}
- Preferred Work Style: ${profile['workStyle']}

Return JSON with:
{
  "personalitySummary": "string",
  "strengths": ["string"],
  "weaknesses": ["string"],
  "careerInterests": ["string"],
  "topDomains": ["string"],
  "confidenceScore": 85,
  "careerMatchScore": 85
}
''';
  }

  String getCareerRecommendationsPrompt(Map<String, dynamic> profile) {
    return '''
You are an AI career counselor. Given the student profile, return **only valid JSON** (no markdown, no extra text):

Student Profile:
- Education: ${profile['education']}
- Marks/CGPA: ${profile['marks']}
- Stream: ${profile['stream']}
- Skills: ${profile['skills']}
- Interests: ${profile['interests']}
- Hobbies: ${profile['hobbies']}
- Personality Answers: ${profile['personality']}
- Career Goals: ${profile['careerGoals']}
- Preferred Work Style: ${profile['workStyle']}

Return JSON with:
{
  "recommendations": [
    {
      "title": "Career Name",
      "matchPercentage": 85,
      "reason": "why this career fits",
      "futureScope": "future outlook",
      "salaryRange": "approximate salary",
      "industryDemand": "demand level",
      "requiredSkills": ["skill1", "skill2"],
      "requiredDegrees": ["degree1"],
      "certifications": ["cert1"],
      "learningRoadmap": ["step1", "step2"]
    }
  ]
}
Include exactly 5 recommendations. 
IMPORTANT: If the user is in 10th grade, suggest appropriate streams (Science, Commerce, Arts) for 11th/12th as their immediate next steps. If they are in 12th grade, suggest specific undergraduate degrees and relevant entrance exams (e.g., JEE, NEET, CUET). Do not assume they are already in engineering or college unless stated.
$_indianContext
''';
  }

  String getLearningRoadmapPrompt(String currentSkills, String targetCareer, String timeline) {
    return '''
Create a learning roadmap for someone who wants to become a $targetCareer, with current skills: $currentSkills, over a timeline of $timeline. Return **only valid JSON** (no markdown, no extra text):

{
  "overview": "Brief overview of the roadmap",
  "roadmap": [
    {
      "phase": "Phase Name",
      "duration": "e.g., Week 1-2",
      "description": "What to learn in this phase",
      "keySkills": ["skill1", "skill2"],
      "resources": ["resource1", "resource2"]
    }
  ]
}
IMPORTANT: Ensure the roadmap starts from the user's current level. If they are in 10th or 12th grade, the first phases must address stream selection (11th/12th), entrance exams (JEE, NEET, etc.), and undergraduate degree selection before jumping into advanced career skills.
''';
  }

  String getFutureTrendsPrompt(String career) {
    return '''
Analyze future trends for the career: $career, return **only valid JSON**:
{
  "career": "$career",
  "overview": "Brief overview of the career",
  "salaryRange": "Salary range for this career",
  "growthOutlook": "Growth outlook description",
  "keySkills": ["skill1", "skill2"],
  "futureTrends": ["trend1", "trend2"],
  "topIndustries": ["industry1", "industry2"]
}
$_indianContext
''';
  }

  String getCollegeRecommendationsPrompt(String career, String location, String budget, String educationLevel) {
    return '''
Recommend colleges based on these criteria: Career Field: $career, Preferred Location: $location, Budget: $budget, Current Education Level: $educationLevel. Return **only valid JSON** (no markdown):
{
  "colleges": [
    {
      "name": "College Name",
      "location": "City, State",
      "description": "Description of the college",
      "programs": ["Program 1", "Program 2"],
      "tuition": "Tuition range",
      "admissionRequirements": ["Requirement 1", "Requirement 2"]
    }
  ]
}
Include at least 3 recommendations.
$_indianContext
''';
  }

  String getScholarshipRecommendationsPrompt(String field, String educationLevel) {
    return '''
Recommend scholarships for someone studying/going to study $field, with education level: $educationLevel. Return **only valid JSON** (no markdown):
{
  "scholarships": [
    {
      "name": "Scholarship Name",
      "description": "Description",
      "amount": "Amount",
      "deadline": "Deadline",
      "eligibility": ["Eligibility 1", "Eligibility 2"],
      "applicationLink": "https://example.com"
    }
  ]
}
Include at least 3 scholarships.
$_indianContext
''';
  }

  String getSkillGapPrompt(String currentSkills, String targetCareer) {
    return '''
Analyze the skill gap for someone who wants to become a $targetCareer with current skills: $currentSkills.
Return **only valid JSON** (no markdown):
{
  "targetCareer": "$targetCareer",
  "currentSkills": ["skill1", "skill2"],
  "missingSkills": ["skill1", "skill2"],
  "learningPriorities": [
    {"skill": "Skill Name", "priority": "High", "reason": "Why this matters", "estimatedTime": "2 weeks"}
  ],
  "overallReadiness": 65
}
''';
  }

  String getCourseRecommendationsPrompt(String career, String skillLevel) {
    return '''
Recommend courses for someone pursuing $career at $skillLevel level.
Return **only valid JSON** (no markdown):
{
  "courses": [
    {
      "title": "Course Name",
      "platform": "Coursera",
      "level": "Beginner",
      "duration": "6 weeks",
      "description": "Brief description",
      "isFree": false,
      "url": "https://example.com"
    }
  ]
}
Include at least 4 courses (mix of free and paid).
$_indianContext
''';
  }

  String getResumeAnalysisPrompt(String resumeText, String targetCareer) {
    return '''
Analyze this resume for ATS compatibility and career fit for $targetCareer.
Resume:
$resumeText

Return **only valid JSON** (no markdown):
{
  "atsScore": 75,
  "summary": "Overall assessment",
  "strengths": ["strength1"],
  "weaknesses": ["weakness1"],
  "missingSkills": ["skill1"],
  "improvements": ["suggestion1"],
  "keywordSuggestions": ["keyword1"]
}
''';
  }

  String getMockInterviewPrompt(String career, String experienceLevel) {
    return '''
Generate mock interview questions for a $career position at $experienceLevel level.
Return **only valid JSON** (no markdown):
{
  "career": "$career",
  "questions": [
    {
      "question": "Interview question",
      "type": "Technical",
      "modelAnswer": "Sample strong answer",
      "tips": ["tip1", "tip2"]
    }
  ]
}
Include exactly 5 questions (mix of behavioral and technical).
''';
  }

  String getCareerComparisonPrompt(String career1, String career2) {
    return '''
Compare these two careers: $career1 vs $career2.
Return **only valid JSON** (no markdown):
{
  "career1": "$career1",
  "career2": "$career2",
  "comparison": {
    "salary": {"career1": "range", "career2": "range", "winner": "career name"},
    "growth": {"career1": "description", "career2": "description", "winner": "career name"},
    "demand": {"career1": "level", "career2": "level", "winner": "career name"},
    "difficulty": {"career1": "level", "career2": "level", "winner": "career name"},
    "skills": {"career1": ["skill1"], "career2": ["skill1"]}
  },
  "recommendation": "Which career to choose and why"
}
$_indianContext
''';
  }

  String getDailyTipPrompt(Map<String, dynamic>? profile) {
    final context = profile != null
        ? 'User profile: education=${profile['education']}, interests=${profile['interests']}, goals=${profile['careerGoals']}'
        : 'General career guidance for a student';
    return '''
Generate a personalized daily career tip. $context
Return **only valid JSON** (no markdown):
{
  "tip": "The daily tip text",
  "category": "Skills",
  "actionItem": "One actionable step for today"
}
''';
  }

  String getCareerReportPrompt(Map<String, dynamic> profile, Map<String, dynamic>? assessment, List recommendations) {
    return '''
Generate a comprehensive career report summary based on:
Profile: $profile
Assessment: $assessment
Recommendations: $recommendations

Return **only valid JSON** (no markdown):
{
  "title": "Career Report for [Name]",
  "executiveSummary": "2-3 paragraph summary",
  "topCareers": [{"title": "Career", "match": 90, "summary": "Why it fits"}],
  "skillDevelopmentPlan": ["step1", "step2"],
  "nextSteps": ["action1", "action2"],
  "timeline": "Suggested 6-month timeline"
}
''';
  }
}
