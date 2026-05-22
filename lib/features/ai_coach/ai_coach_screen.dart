import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/ai_service.dart';
import '../../models/user_data.dart';
import '../../providers/app_providers.dart';

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});

  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _chatCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _chatCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty) return;
    _chatCtrl.clear();

    ref
        .read(chatMessagesProvider.notifier)
        .add(ChatMessage(content: text, isUser: true));
    ref.read(aiLoadingProvider.notifier).set(true);

    _scrollToBottom();

    final response = await AiService().chat(text);
    ref
        .read(chatMessagesProvider.notifier)
        .add(ChatMessage(content: response, isUser: false));
    ref.read(aiLoadingProvider.notifier).set(false);

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _generateWorkout() async {
    ref.read(aiLoadingProvider.notifier).set(true);
    final profile = ref.read(profileProvider);
    final response = await AiService().generateWorkoutPlan(
      goal: profile.goal,
      level: profile.experienceLevel,
      equipment: 'Full Gym',
    );
    ref
        .read(chatMessagesProvider.notifier)
        .add(
          ChatMessage(
            content: '🏋️ Generate a workout plan for me',
            isUser: true,
          ),
        );
    ref
        .read(chatMessagesProvider.notifier)
        .add(ChatMessage(content: response, isUser: false));
    ref.read(aiLoadingProvider.notifier).set(false);
    _tabCtrl.animateTo(2);
    _scrollToBottom();
  }

  Future<void> _generateDiet() async {
    ref.read(aiLoadingProvider.notifier).set(true);
    final profile = ref.read(profileProvider);
    final response = await AiService().generateDietPlan(
      goal: profile.goal,
      targetCalories: profile.dailyCalorieGoal.toDouble(),
    );
    ref
        .read(chatMessagesProvider.notifier)
        .add(
          ChatMessage(content: '🥗 Generate a diet plan for me', isUser: true),
        );
    ref
        .read(chatMessagesProvider.notifier)
        .add(ChatMessage(content: response, isUser: false));
    ref.read(aiLoadingProvider.notifier).set(false);
    _tabCtrl.animateTo(2);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider);
    final isLoading = ref.watch(aiLoadingProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.accentCyan],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.smart_toy, size: 20, color: Colors.black),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Coach',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Powered by Gemini',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              ref.read(chatMessagesProvider.notifier).clear();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Workout AI'),
            Tab(text: 'Diet AI'),
            Tab(text: 'Chat'),
          ],
          indicatorColor: AppTheme.primaryDark,
          labelColor: AppTheme.primaryDark,
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _WorkoutAITab(onGenerate: _generateWorkout, isLoading: isLoading),
          _DietAITab(onGenerate: _generateDiet, isLoading: isLoading),
          _ChatTab(
            messages: messages,
            isLoading: isLoading,
            chatCtrl: _chatCtrl,
            scrollCtrl: _scrollCtrl,
            onSend: _sendMessage,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _WorkoutAITab extends StatelessWidget {
  final VoidCallback onGenerate;
  final bool isLoading;
  const _WorkoutAITab({required this.onGenerate, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryDark.withValues(alpha: 0.15),
                  AppTheme.accentCyan.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 64,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'AI Workout Generator',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Get a personalized workout plan based on your goals, experience, and equipment.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onGenerate,
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                isLoading ? 'Generating...' : 'Generate Workout Plan',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _FeatureList(
            features: [
              'Personalized to your goals',
              'Based on your experience level',
              'Progressive overload built-in',
              '4-8 week structured plan',
            ],
          ),
        ],
      ),
    );
  }
}

class _DietAITab extends StatelessWidget {
  final VoidCallback onGenerate;
  final bool isLoading;
  const _DietAITab({required this.onGenerate, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.accentOrange.withValues(alpha: 0.15),
                  AppTheme.warningYellow.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.restaurant_menu,
              size: 64,
              color: AppTheme.accentOrange,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'AI Diet Planner',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Get a customized meal plan tailored to your calorie goals and preferences.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onGenerate,
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(isLoading ? 'Generating...' : 'Generate Diet Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentOrange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _FeatureList(
            features: [
              'Calorie-matched meals',
              'Macro-optimized',
              'Simple & practical recipes',
              'Multiple meals throughout the day',
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatTab extends StatelessWidget {
  final List<ChatMessage> messages;
  final bool isLoading;
  final TextEditingController chatCtrl;
  final ScrollController scrollCtrl;
  final VoidCallback onSend;
  final bool isDark;

  const _ChatTab({
    required this.messages,
    required this.isLoading,
    required this.chatCtrl,
    required this.scrollCtrl,
    required this.onSend,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 48,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ask me anything about fitness!',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _SuggestionChip(
                            'Best exercises for chest?',
                            chatCtrl,
                            onSend,
                          ),
                          _SuggestionChip(
                            'How to improve squat form?',
                            chatCtrl,
                            onSend,
                          ),
                          _SuggestionChip(
                            'Post-workout recovery tips',
                            chatCtrl,
                            onSend,
                          ),
                          _SuggestionChip(
                            'How much protein do I need?',
                            chatCtrl,
                            onSend,
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length + (isLoading ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == messages.length) return _TypingIndicator();
                    final msg = messages[i];
                    return _ChatBubble(message: msg, isDark: isDark);
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurface : Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: chatCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ask your AI coach...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.send,
                    color: isLoading ? Colors.grey : AppTheme.primaryDark,
                  ),
                  onPressed: isLoading ? null : onSend,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isDark;
  const _ChatBubble({required this.message, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: message.isUser
              ? AppTheme.primaryDark
              : isDark
              ? AppTheme.darkCard
              : const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: message.isUser ? Colors.black : null,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.darkCard
              : const Color(0xFFF0F2F5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 8,
              height: 8,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primaryDark,
              ),
            ),
            SizedBox(width: 8),
            Text('Thinking...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  final TextEditingController ctrl;
  final VoidCallback onSend;
  const _SuggestionChip(this.text, this.ctrl, this.onSend);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      onPressed: () {
        ctrl.text = text;
        onSend();
      },
      backgroundColor: AppTheme.primaryDark.withValues(alpha: 0.1),
      side: BorderSide(color: AppTheme.primaryDark.withValues(alpha: 0.3)),
    );
  }
}

class _FeatureList extends StatelessWidget {
  final List<String> features;
  const _FeatureList({required this.features});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: features
          .map(
            (f) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppTheme.primaryDark,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    f,
                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
