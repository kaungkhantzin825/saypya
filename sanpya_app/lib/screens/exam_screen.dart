import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../models/exam.dart';
import '../widgets/glass_card.dart';
import '../widgets/state_views.dart';
import 'exam_result_screen.dart';

class ExamScreen extends StatefulWidget {
  final int courseId;

  const ExamScreen({super.key, required this.courseId});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  bool _isLoading = true;
  String? _error;
  List<Exam> _exams = [];

  // Active Exam Taking state
  ExamAttemptDetail? _activeAttempt;
  Map<int, String> _selectedAnswers = {}; // question_id -> chosen_option
  Timer? _timer;
  int _secondsRemaining = 0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchExams();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchExams() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService().get('/courses/${widget.courseId}/exams');
      if (response['success'] == true) {
        final examList = response['exams'] as List? ?? [];
        setState(() {
          _exams = examList.map((e) => Exam.fromJson(e as Map<String, dynamic>)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = tr('failed_load_exams');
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

  Future<void> _startExam(int examId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final response = await ApiService().post('/exams/$examId/start', {});
      if (!mounted) return;
      Navigator.pop(context); // Close dialog spinner

      if (response['success'] == true) {
        final attempt = ExamAttemptDetail.fromJson(response);
        setState(() {
          _activeAttempt = attempt;
          _selectedAnswers = {};
          _secondsRemaining = attempt.durationMinutes * 60;
        });
        _startTimer();
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close spinner if open
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('start_exam_failed', args: {'error': e.toString()})),
          backgroundColor: AppConstants.accentRed,
        ),
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 0) {
        _timer?.cancel();
        _autoSubmitExam();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _submitExamDialog() async {
    final unansweredCount = _activeAttempt!.questions.length - _selectedAnswers.length;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('submit_exam_title')),
        content: Text(unansweredCount > 0
            ? tr('submit_exam_unanswered_confirm', args: {'count': unansweredCount.toString()})
            : tr('submit_exam_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('cancel'), style: const TextStyle(color: AppConstants.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitAnswers();
            },
            child: Text(tr('submit_btn')),
          ),
        ],
      ),
    );
  }

  Future<void> _autoSubmitExam() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('time_up_message')),
        backgroundColor: Colors.amber,
      ),
    );
    _submitAnswers();
  }

  Future<void> _submitAnswers() async {
    if (_activeAttempt == null) return;
    _timer?.cancel();

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Map answers to the format expected by StudentApiController submitExam:
      // answers: { question_id: answer_value }
      final formattedAnswers = <String, String>{};
      _selectedAnswers.forEach((key, value) {
        formattedAnswers[key.toString()] = value;
      });

      final response = await ApiService().post(
        '/exam-attempts/${_activeAttempt!.attemptId}/submit',
        {'answers': formattedAnswers},
      );

      if (response['success'] == true) {
        final attemptId = response['attempt_id'] as int;
        
        setState(() {
          _activeAttempt = null;
          _isSubmitting = false;
        });

        if (!mounted) return;
        
        // Push result screen, replace active exam view
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExamResultScreen(attemptId: attemptId),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('submit_exam_failed', args: {'error': e.toString()})),
          backgroundColor: AppConstants.accentRed,
        ),
      );
      // Restart timer if submission failed
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Loading State
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(tr('tab_exams'))),
        body: const LoadingView(),
      );
    }

    // 2. Taking Active Exam State
    if (_activeAttempt != null) {
      return PopScope(
        // Block the back gesture and ask first. PopScope cannot veto a pop
        // asynchronously, so the confirmation runs in onPopInvokedWithResult
        // and the pop is performed by hand once the student confirms.
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          final exit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(tr('quit_exam_title')),
              content: Text(tr('quit_exam_message')),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(tr('cancel'), style: const TextStyle(color: AppConstants.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(backgroundColor: AppConstants.accentRed),
                  child: Text(tr('quit_btn')),
                ),
              ],
            ),
          );

          if (exit == true && mounted) {
            _timer?.cancel();
            Navigator.of(this.context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(_activeAttempt!.examTitle),
            leading: const CloseButton(),
            actions: [
              // Display countdown timer
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _secondsRemaining < 60 ? AppConstants.accentRed.withValues(alpha: 0.2) : AppConstants.subtleFill,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _secondsRemaining < 60 ? AppConstants.accentRed : AppConstants.glassBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 16,
                        color: _secondsRemaining < 60 ? AppConstants.accentRed : AppConstants.textPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatDuration(_secondsRemaining),
                        style: TextStyle(
                          color: _secondsRemaining < 60 ? AppConstants.accentRed : AppConstants.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: Container(
            height: double.infinity,
            decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
            child: _isSubmitting
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 20),
                        Text(tr('submitting_exam'), style: const TextStyle(color: AppConstants.textSecondary)),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _activeAttempt!.questions.length,
                          itemBuilder: (context, index) {
                            final question = _activeAttempt!.questions[index];
                            return GlassCard(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(18),
                              borderRadius: 16,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Question Info header
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        tr('question_number', args: {'number': (index + 1).toString(), 'total': _activeAttempt!.questions.length.toString()}),
                                        style: const TextStyle(fontSize: 12, color: AppConstants.tealDeep, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        tr('exam_stat_points', args: {'count': question.points.toString()}),
                                        style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Question Title
                                  Text(
                                    question.question,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                                  ),
                                  const SizedBox(height: 18),
                                  
                                  // Question Options list
                                  ...question.options.map((opt) {
                                    final optVal = opt.toString();
                                    final isSelected = _selectedAnswers[question.id] == optVal;
                                    
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _selectedAnswers[question.id] = optVal;
                                          });
                                        },
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppConstants.primaryTeal.withValues(alpha: 0.15)
                                                : AppConstants.subtleFill,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: isSelected ? AppConstants.primaryTeal : AppConstants.glassBorder,
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: isSelected ? AppConstants.secondaryCyan : AppConstants.textSecondary,
                                                    width: 1.5,
                                                  ),
                                                  color: isSelected ? AppConstants.secondaryCyan : Colors.transparent,
                                                ),
                                                child: isSelected
                                                    ? const Icon(Icons.circle, size: 8, color: AppConstants.bgDark)
                                                    : null,
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: Text(
                                                  optVal,
                                                  style: TextStyle(
                                                    color: isSelected ? AppConstants.textPrimary : AppConstants.textSecondary,
                                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      // Floating submit action bar
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                        color: AppConstants.subtleFill,
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _submitExamDialog,
                            child: Text(tr('submit_exam').toUpperCase()),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }

    // 3. Exam Selection List State
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('course_exams_title')),
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: _error != null
            ? ErrorView(
                title: tr('error_loading_exams'),
                message: _error!,
                onRetry: _fetchExams,
                retryLabel: tr('retry'),
                icon: Icons.error_outline,
              )
            : _exams.isEmpty
                ? EmptyView(
                    icon: Icons.quiz_outlined,
                    title: tr('no_exams_published'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _exams.length,
                    itemBuilder: (context, index) {
                      final exam = _exams[index];

                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    exam.title,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                                  ),
                                ),
                                if (exam.passed)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppConstants.accentGreen.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: AppConstants.accentGreen.withValues(alpha: 0.4)),
                                    ),
                                    child: Text(tr('passed_badge'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppConstants.accentGreen)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (exam.description != null && exam.description!.isNotEmpty) ...[
                              Text(
                                exam.description!,
                                style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
                              ),
                              const SizedBox(height: 12),
                            ],
                            
                            // Exam Stats Grid
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildExamStatItem(Icons.help_outline, tr('exam_stat_questions', args: {'count': exam.questionsCount.toString()})),
                                _buildExamStatItem(Icons.stars_outlined, tr('exam_stat_points', args: {'count': exam.totalPoints.toString()})),
                                _buildExamStatItem(Icons.timer_outlined, tr('exam_stat_minutes', args: {'count': exam.durationMinutes.toString()})),
                                _buildExamStatItem(Icons.assignment_turned_in_outlined, tr('exam_stat_pass', args: {'count': exam.passingScore.toString()})),
                              ],
                            ),
                            const Divider(color: AppConstants.glassBorder, height: 24),
                            
                            Row(
                              children: [
                                if (exam.bestScore != null) ...[
                                  Text(
                                    tr('best_score_label', args: {'score': exam.bestScore.toString()}),
                                    style: const TextStyle(fontSize: 12, color: AppConstants.textPrimary, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    tr('attempts_count', args: {'count': exam.attemptsUsed.toString()}),
                                    style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
                                  ),
                                ] else
                                  Text(tr('no_attempts_yet'), style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary)),

                                const Spacer(),

                                if (!exam.isUnlocked)
                                  Row(
                                    children: [
                                      const Icon(Icons.lock_outline, size: 16, color: AppConstants.accentRed),
                                      const SizedBox(width: 4),
                                      Text(tr('complete_course_first'), style: const TextStyle(fontSize: 11, color: AppConstants.accentRed, fontWeight: FontWeight.bold)),
                                    ],
                                  )
                                else if (!exam.canAttempt)
                                  Text(tr('limit_reached'), style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary))
                                else
                                  ElevatedButton(
                                    onPressed: () => _startExam(exam.id),
                                    child: Text(tr('start_exam')),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildExamStatItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppConstants.tealDeep, size: 14),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary)),
      ],
    );
  }
}
