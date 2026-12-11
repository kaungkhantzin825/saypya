import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../models/lesson.dart';
import '../widgets/glass_card.dart';
import '../widgets/state_views.dart';

class LessonScreen extends StatefulWidget {
  final int courseId;
  final int lessonId;

  const LessonScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _isLoading = true;
  bool _isActionLoading = false;
  String? _error;
  Lesson? _lesson;
  int _progress = 0;

  YoutubePlayerController? _youtubeController;

  @override
  void initState() {
    super.initState();
    _fetchLessonDetails();
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  Future<void> _fetchLessonDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService().get('/courses/${widget.courseId}/lessons/${widget.lessonId}');
      if (response['success'] == true) {
        final lessonObj = Lesson.fromJson(response['lesson'] as Map<String, dynamic>);
        
        setState(() {
          _lesson = lessonObj;
          _progress = response['enrollment_progress'] as int? ?? 0;
          _isLoading = false;
        });

        // Initialize Youtube Player Controller if it is a YouTube URL
        final rawVideoUrl = _lesson!.youtubeEmbedUrl ?? _lesson!.videoUrl;
        if (rawVideoUrl != null && rawVideoUrl.isNotEmpty) {
          final videoId = YoutubePlayer.convertUrlToId(rawVideoUrl);
          if (videoId != null) {
            _youtubeController = YoutubePlayerController(
              initialVideoId: videoId,
              flags: const YoutubePlayerFlags(
                autoPlay: false,
                mute: false,
                disableDragSeek: false,
                loop: false,
                isLive: false,
                forceHD: false,
                enableCaption: true,
              ),
            );
          }
        }
      } else {
        setState(() {
          _error = tr('failed_load_lesson');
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

  Future<void> _toggleCompletion() async {
    if (_lesson == null) return;

    setState(() {
      _isActionLoading = true;
    });

    final isMarkingComplete = !_lesson!.isCompleted;
    final endpoint = isMarkingComplete
        ? '/lessons/${widget.lessonId}/complete'
        : '/lessons/${widget.lessonId}/uncomplete';

    try {
      final response = await ApiService().post(endpoint, {});
      if (response['success'] == true) {
        setState(() {
          // Re-create the lesson object with the new status
          _lesson = Lesson(
            id: _lesson!.id,
            title: _lesson!.title,
            description: _lesson!.description,
            type: _lesson!.type,
            videoUrl: _lesson!.videoUrl,
            youtubeEmbedUrl: _lesson!.youtubeEmbedUrl,
            videoUrlFull: _lesson!.videoUrlFull,
            content: _lesson!.content,
            videoDuration: _lesson!.videoDuration,
            formattedDuration: _lesson!.formattedDuration,
            isPreview: _lesson!.isPreview,
            isCompleted: isMarkingComplete,
          );
          _progress = response['progress'] as int? ?? 0;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isMarkingComplete ? tr('lesson_marked_complete') : tr('lesson_marked_incomplete')),
            backgroundColor: isMarkingComplete ? AppConstants.accentGreen : AppConstants.accentRed,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('update_status_failed', args: {'error': e.toString()})),
          backgroundColor: AppConstants.accentRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isActionLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: _youtubeController != null
          ? YoutubePlayer(
              controller: _youtubeController!,
              showVideoProgressIndicator: true,
              progressIndicatorColor: AppConstants.secondaryCyan,
              progressColors: const ProgressBarColors(
                playedColor: AppConstants.primaryTeal,
                handleColor: AppConstants.secondaryCyan,
              ),
            )
          : YoutubePlayer(controller: YoutubePlayerController(initialVideoId: '')), // Mock player if null
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_isLoading ? tr('loading_lesson') : _lesson?.title ?? tr('lesson_details')),
            backgroundColor: AppConstants.bgDark,
          ),
          body: Container(
            height: double.infinity,
            decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
            child: _isLoading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(
                        title: tr('error_loading_lesson'),
                        message: _error!,
                        onRetry: _fetchLessonDetails,
                        retryLabel: tr('retry'),
                        icon: Icons.error_outline,
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Video Player or Placeholder
                            if (_youtubeController != null)
                              player
                            else
                              AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Container(
                                  width: double.infinity,
                                  color: Colors.black45,
                                  child: const Center(
                                    child: Icon(Icons.videocam_off_outlined, color: AppConstants.textSecondary, size: 48),
                                  ),
                                ),
                              ),
                            
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Title
                                  Text(
                                    _lesson!.title,
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                                  ),
                                  const SizedBox(height: 8),
                                  
                                  // Stats line
                                  Row(
                                    children: [
                                      const Icon(Icons.timer_outlined, color: AppConstants.textSecondary, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        _lesson!.formattedDuration ?? tr('duration_unknown'),
                                        style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _lesson!.isCompleted
                                              ? AppConstants.accentGreen.withValues(alpha: 0.15)
                                              : AppConstants.primaryTeal.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          _lesson!.isCompleted ? tr('completed_label') : tr('incomplete_label'),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: _lesson!.isCompleted ? AppConstants.accentGreen : AppConstants.tealDeep,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: 20),
                                  const Divider(color: AppConstants.glassBorder),
                                  const SizedBox(height: 16),

                                  // Description Text
                                  if (_lesson!.description != null && _lesson!.description!.isNotEmpty) ...[
                                    Text(tr('lesson_description_label'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Text(
                                      _lesson!.description!,
                                      style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary, height: 1.5),
                                    ),
                                    const SizedBox(height: 20),
                                  ],

                                  // Reading Content
                                  if (_lesson!.content != null && _lesson!.content!.isNotEmpty) ...[
                                    Text(tr('study_material'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    GlassCard(
                                      padding: const EdgeInsets.all(16),
                                      borderRadius: 12,
                                      child: Text(
                                        _lesson!.content!,
                                        style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary, height: 1.5),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],

                                  // Action Buttons
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton.icon(
                                      onPressed: _isActionLoading ? null : _toggleCompletion,
                                      icon: _isActionLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                            )
                                          : Icon(_lesson!.isCompleted ? Icons.undo : Icons.check_circle),
                                      label: Text(_lesson!.isCompleted ? tr('mark_as_incomplete').toUpperCase() : tr('mark_as_completed').toUpperCase()),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _lesson!.isCompleted ? AppConstants.accentRed.withValues(alpha: 0.3) : AppConstants.accentGreen,
                                        side: _lesson!.isCompleted ? const BorderSide(color: AppConstants.accentRed, width: 1) : null,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  
                                  // Course progress info indicator
                                  Center(
                                    child: Text(
                                      tr('overall_course_progress', args: {'percent': _progress.toString()}),
                                      style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        );
      },
    );
  }
}
