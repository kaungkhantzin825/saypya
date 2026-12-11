import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../models/course.dart';
import '../widgets/glass_card.dart';
import '../widgets/state_views.dart';
import 'lesson_screen.dart';
import 'exam_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final int courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String? _error;
  Course? _course;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchCourseDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchCourseDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService().get('/courses/${widget.courseId}');
      if (response['success'] == true) {
        setState(() {
          _course = Course.fromJson(response['course'] as Map<String, dynamic>);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = tr('failed_load_course');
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

  Future<void> _requestEnrollment() async {
    // Simulated enrollment endpoint
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.pop(context); // Close spinner

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('enrollment_requested')),
        backgroundColor: AppConstants.accentGreen,
      ),
    );
    _fetchCourseDetails();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: LoadingView());
    }

    if (_error != null || _course == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
          child: ErrorView(
            title: tr('error_loading_course'),
            message: _error ?? tr('error'),
            onRetry: _fetchCourseDetails,
            retryLabel: tr('retry'),
          ),
        ),
      );
    }

    final hasDiscount = _course!.discountPrice != null && _course!.discountPrice! > 0;

    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 220.0,
                floating: false,
                pinned: true,
                backgroundColor: AppConstants.bgDark,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      _course!.thumbnailUrl != null && _course!.thumbnailUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: _course!.thumbnailUrl!,
                              fit: BoxFit.cover,
                            )
                          : Container(color: AppConstants.cardDark, child: const Icon(Icons.school, size: 50)),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.transparent, AppConstants.bgDark.withValues(alpha: 0.95)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Tag
                      if (_course!.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppConstants.primaryTeal.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppConstants.primaryTeal.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            _course!.category!.name.toUpperCase(),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppConstants.tealDeep),
                          ),
                        ),
                      const SizedBox(height: 10),
                      // Title. This sits *below* the header image on the light
                      // scaffold, so it must be dark — it was `Colors.white`,
                      // i.e. white text on a near-white background.
                      Text(
                        _course!.title,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppConstants.textPrimary, height: 1.3),
                      ),
                      const SizedBox(height: 12),
                      
                      // Instructor & Rating row
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: _course!.instructor?.avatarUrl != null && _course!.instructor!.avatarUrl!.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: _course!.instructor!.avatarUrl!,
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) => const Icon(Icons.account_circle, size: 28),
                                  )
                                : const Icon(Icons.account_circle, size: 28, color: AppConstants.textSecondary),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _course!.instructor?.name ?? tr('instructor_label'),
                              style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                _course!.averageRating.toStringAsFixed(1),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                ' (${_course!.reviews.length})',
                                style: const TextStyle(color: AppConstants.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Course details stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDetailStat(Icons.play_circle_outline, tr('lessons_stat', args: {'count': _course!.totalLessons.toString()})),
                          _buildDetailStat(Icons.schedule, _course!.totalDuration ?? tr('not_available')),
                          _buildDetailStat(Icons.bar_chart, _course!.level ?? tr('level_all')),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Enrollment Progress bar or price tag
                      if (_course!.isEnrolled) ...[
                        GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(tr('course_completion_progress'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text('${_course!.progress}%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.tealDeep)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              LinearPercentIndicator(
                                lineHeight: 8.0,
                                percent: _course!.progress / 100.0,
                                padding: EdgeInsets.zero,
                                barRadius: const Radius.circular(4),
                                backgroundColor: AppConstants.subtleFill,
                                progressColor: _course!.progress == 100 ? AppConstants.accentGreen : AppConstants.primaryTeal,
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('price_label'), style: const TextStyle(color: AppConstants.textSecondary, fontSize: 11)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        _course!.isFree ? tr('free').toUpperCase() : AppConstants.formatPrice(_course!.currentPrice),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: _course!.isFree ? AppConstants.accentGreen : AppConstants.tealDeep,
                                        ),
                                      ),
                                      if (hasDiscount) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          AppConstants.formatPrice(_course!.price),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppConstants.textSecondary,
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                              _course!.isPending
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                                      ),
                                      child: Text(tr('pending_approval'), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
                                    )
                                  : ElevatedButton(
                                      onPressed: _requestEnrollment,
                                      child: Text(tr('enroll_now')),
                                    ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    controller: _tabController,
                    // White labels on a `bgDark` bar meant the selected tab was
                    // invisible. `tealDeep` reads against the light surface.
                    indicatorColor: AppConstants.tealDeep,
                    labelColor: AppConstants.tealDeep,
                    unselectedLabelColor: AppConstants.textSecondary,
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: tr('tab_about')),
                      Tab(text: tr('curriculum')),
                      Tab(text: tr('reviews')),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildAboutTab(),
              _buildCurriculumTab(),
              _buildReviewsTab(),
            ],
          ),
        ),
      ),
      // Exam Bottom Floating Bar if progress is 100%
      bottomNavigationBar: _course!.isEnrolled && _course!.progress >= 100
          ? Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: const BoxDecoration(color: Colors.transparent),
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: AppConstants.primaryTeal.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ExamScreen(courseId: _course!.id),
                      ),
                    ).then((_) => _fetchCourseDetails());
                  },
                  icon: const Icon(Icons.quiz_rounded),
                  label: Text(tr('take_course_exam')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildDetailStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppConstants.tealDeep, size: 16),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description
          Text(tr('description_label'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
          const SizedBox(height: 8),
          Text(
            _course!.description ?? tr('no_description'),
            style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 24),

          // What you'll learn
          if (_course!.whatYouLearn.isNotEmpty) ...[
            Text(tr('what_you_will_learn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
            const SizedBox(height: 10),
            ..._course!.whatYouLearn.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check, color: AppConstants.accentGreen, size: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 24),
          ],

          // Requirements
          if (_course!.requirements.isNotEmpty) ...[
            Text(tr('requirements'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
            const SizedBox(height: 10),
            ..._course!.requirements.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.circle, color: AppConstants.secondaryCyan, size: 8),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildCurriculumTab() {
    if (_course!.sections.isEmpty) {
      return EmptyView(icon: Icons.list_alt_rounded, title: tr('no_curriculum'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _course!.sections.length,
      itemBuilder: (context, index) {
        final section = _course!.sections[index];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 16),
          padding: EdgeInsets.zero,
          borderRadius: 12,
          child: ExpansionTile(
            shape: const Border(), // Removes bottom border line
            title: Text(
              section.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
            ),
            subtitle: Text(
              tr('lessons_count', args: {'count': section.lessons.length.toString()}),
              style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
            ),
            childrenPadding: EdgeInsets.zero,
            children: section.lessons.map((lesson) {
              final isAccessible = _course!.isEnrolled || lesson.isPreview;

              return Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppConstants.glassBorder)),
                ),
                child: ListTile(
                  dense: true,
                  onTap: () {
                    if (isAccessible) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => LessonScreen(
                            courseId: _course!.id,
                            lessonId: lesson.id,
                          ),
                        ),
                      ).then((_) => _fetchCourseDetails()); // Reload course details to fetch progress updates
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr('enroll_required_message')),
                          backgroundColor: AppConstants.accentRed,
                        ),
                      );
                    }
                  },
                  leading: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: lesson.isCompleted
                          ? AppConstants.accentGreen.withValues(alpha: 0.15)
                          : isAccessible
                              ? AppConstants.primaryTeal.withValues(alpha: 0.1)
                              : AppConstants.subtleFill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      lesson.isCompleted
                          ? Icons.check
                          : isAccessible
                              ? Icons.play_arrow_rounded
                              : Icons.lock_outline,
                      color: lesson.isCompleted
                          ? AppConstants.accentGreen
                          : isAccessible
                              ? AppConstants.secondaryCyan
                              : AppConstants.textSecondary,
                      size: 16,
                    ),
                  ),
                  title: Text(
                    lesson.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isAccessible ? FontWeight.w500 : FontWeight.normal,
                      color: isAccessible ? AppConstants.textPrimary : AppConstants.textSecondary,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (lesson.isPreview && !_course!.isEnrolled)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppConstants.secondaryCyan.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppConstants.secondaryCyan.withValues(alpha: 0.4)),
                          ),
                          child: Text(tr('preview_label'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppConstants.tealDeep)),
                        ),
                      Text(
                        lesson.formattedDuration ?? tr('video_word'),
                        style: const TextStyle(fontSize: 10, color: AppConstants.textSecondary),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildReviewsTab() {
    if (_course!.reviews.isEmpty) {
      return EmptyView(icon: Icons.rate_review_outlined, title: tr('no_reviews_yet_first'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _course!.reviews.length,
      itemBuilder: (context, index) {
        final review = _course!.reviews[index];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 12),
          borderRadius: 12,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: review.avatarUrl != null && review.avatarUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: review.avatarUrl!,
                            width: 24,
                            height: 24,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => const Icon(Icons.account_circle, size: 24),
                          )
                        : const Icon(Icons.account_circle, size: 24, color: AppConstants.textSecondary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      review.userName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppConstants.textPrimary),
                    ),
                  ),
                  if (review.createdAt != null)
                    Text(
                      review.createdAt!,
                      style: const TextStyle(fontSize: 10, color: AppConstants.textSecondary),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (starIndex) {
                  return Icon(
                    starIndex < review.rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 14,
                  );
                }),
              ),
              if (review.review != null && review.review!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  review.review!,
                  style: const TextStyle(fontSize: 12.5, color: AppConstants.textSecondary, height: 1.5),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppConstants.bgDark,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
