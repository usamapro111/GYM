import 'package:google_generative_ai/google_generative_ai.dart';
import '../constants/app_constants.dart';

class AiService {
  static final AiService _instance = AiService._();
  factory AiService() => _instance;
  AiService._();

  late GenerativeModel _model;

  void init() {
    _model = GenerativeModel(
      model: AppConstants.geminiModel,
      apiKey: AppConstants.geminiApiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 2048,
      ),
      systemInstruction: Content.text(
        'You are GymPro AI, a professional fitness coach and nutritionist. '
        'Provide helpful, safe, and evidence-based fitness advice. '
        'Be concise, motivational, and practical. '
        'Format responses with clear headings, bullet points, and emojis where appropriate. '
        'Always prioritize safety and proper form.',
      ),
    );
  }

  Future<String> chat(String message, {List<String> history = const []}) async {
    try {
      final chat = _model.startChat(
        history: history.map((m) => Content.text(m)).toList(),
      );
      final response = await chat.sendMessage(Content.text(message));
      return response.text ??
          'I couldn\'t generate a response. Please try again.';
    } catch (e) {
      return 'Error: Unable to connect to AI service. Please check your internet connection and try again.';
    }
  }

  Future<String> generateWorkoutPlan({
    required String goal,
    required String level,
    required String equipment,
    int weeks = 4,
  }) async {
    final prompt =
        '''
Generate a structured $weeks-week workout plan with these parameters:
- Goal: $goal
- Experience Level: $level
- Available Equipment: $equipment

Format the plan clearly with:
- Days of the week
- Exercise names, sets, reps, and rest times
- Tips for each week's progression
- One rest day minimum per week

Keep it practical and actionable.
''';
    return chat(prompt);
  }

  Future<String> generateDietPlan({
    required String goal,
    required double targetCalories,
    String? restrictions,
  }) async {
    final prompt =
        '''
Generate a daily meal plan:
- Goal: $goal
- Daily Calories: ${targetCalories.toInt()} kcal
${restrictions != null ? '- Dietary Restrictions: $restrictions' : ''}

Include:
- 4-5 meals throughout the day
- Macros for each meal (protein, carbs, fats)
- Simple, practical meals
- Total daily macros summary
''';
    return chat(prompt);
  }

  Future<String> getExerciseTips(String exerciseName) async {
    return chat(
      'Give me detailed tips for performing $exerciseName correctly, '
      'including proper form, common mistakes, and variations.',
    );
  }
}
