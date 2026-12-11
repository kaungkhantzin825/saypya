import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../models/exam.dart';
import '../widgets/glass_card.dart';
import '../widgets/state_views.dart';

class ExamResultScreen extends StatefulWidget {
  final int attemptId;

  const ExamResultScreen({super.key, required this.attemptId});

  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> {
  bool _isLoading = true;
  String? _error;
  ExamResultDetail? _result;

  @override
  void initState() {
    super.initState();
    _fetchResult();
  }

  Future<void> _fetchResult() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService().get('/exam-attempts/${widget.attemptId}/result');
      if (response['success'] == true) {
        setState(() {
          _result = ExamResultDetail.fromJson(response['result'] as Map<String, dynamic>);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = tr('failed_load_results');
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('exam_result_title'))),
        body: const LoadingView(),
      );
    }

    if (_error != null || _result == null) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('exam_result_title'))),
        body: Container(
          decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
          child: ErrorView(
            title: tr('error_loading_results'),
            message: _error,
            onRetry: _fetchResult,
            retryLabel: tr('retry'),
            icon: Icons.error_outline,
          ),
        ),
      );
    }

    final isPassed = _result!.passed;
    final isGraded = _result!.status == 'graded';

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('exam_result_title')),
        automaticallyImplyLeading: false, // Force them to use bottom "Back to Course" button
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Result Status Card
              GlassCard(
                borderRadius: 24,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      isPassed ? Icons.emoji_events_rounded : Icons.sentiment_very_dissatisfied,
                      color: isPassed ? Colors.amber : AppConstants.accentRed,
                      size: 80,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isPassed ? tr('congratulations') : tr('keep_learning'),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isPassed ? AppConstants.accentGreen : AppConstants.accentRed,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isPassed
                          ? tr('exam_passed_short')
                          : tr('exam_failed_short'),
                      style: const TextStyle(color: AppConstants.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    
                    // Score Circle
                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isPassed ? AppConstants.accentGreen : AppConstants.accentRed,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isPassed ? AppConstants.accentGreen : AppConstants.accentRed).withValues(alpha: 0.15),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${_result!.percentage.toStringAsFixed(1)}%',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppConstants.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tr('score_label', args: {'score': _result!.score.toString(), 'total': _result!.totalPoints.toString()}),
                              style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    const Divider(color: AppConstants.glassBorder),
                    const SizedBox(height: 12),
                    
                    // Passing parameters details
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem(tr('required_label'), '${_result!.passingScore.toStringAsFixed(0)}%'),
                        _buildSummaryItem(tr('status_label'), isGraded ? (isPassed ? tr('passed') : tr('failed')) : tr('pending_grading')),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Detailed Question Reviews (only if answers are returned)
              if (_result!.answers.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr('review_answers_count', args: {'count': _result!.answers.length.toString()}),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _result!.answers.length,
                  itemBuilder: (context, index) {
                    final ans = _result!.answers[index];
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      borderRadius: 12,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: ans.isCorrect
                                      ? AppConstants.accentGreen.withValues(alpha: 0.15)
                                      : AppConstants.accentRed.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  ans.isCorrect ? Icons.check : Icons.close,
                                  color: ans.isCorrect ? AppConstants.accentGreen : AppConstants.accentRed,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${index + 1}. ${ans.question}',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          
                          // Student answer details
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppConstants.subtleFill,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppConstants.glassBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(tr('your_answer_label'), style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary)),
                                    Expanded(
                                      child: Text(
                                        ans.yourAnswer.isEmpty ? tr('no_answer') : ans.yourAnswer,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: ans.isCorrect ? AppConstants.accentGreen : AppConstants.accentRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (ans.correctAnswer != null && !ans.isCorrect) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(tr('correct_answer_label'), style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary)),
                                      Expanded(
                                        child: Text(
                                          ans.correctAnswer!,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppConstants.accentGreen,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Points display
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              tr('points_earned_label', args: {'earned': ans.pointsEarned.toString(), 'max': ans.maxPoints.toString()}),
                              style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],

              // Back to course details
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Go back to course detail screen
                  },
                  child: Text(tr('back_to_course_btn')),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppConstants.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: AppConstants.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
