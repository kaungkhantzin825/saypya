import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/course.dart';
import '../models/enrollment.dart';
import '../widgets/stat_card.dart';
import '../widgets/course_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/state_views.dart';
import 'course_detail_screen.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  bool _isLoading = true;
  String? _error;
  
  Map<String, dynamic> _stats = {
    'total_enrolled': 0,
    'completed': 0,
    'in_progress': 0,
    'exam_attempts': 0,
    'passed_exams': 0,
  };
  List<Enrollment> _recentCourses = [];
  List<Course> _featuredCourses = [];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService().get('/dashboard');
      if (response['success'] == true) {
        final statsData = response['stats'] as Map<String, dynamic>;
        
        final recList = response['recent_courses'] as List? ?? [];
        final featList = response['featured_courses'] as List? ?? [];

        setState(() {
          _stats = statsData;
          _recentCourses = recList.map((e) => Enrollment.fromJson(e as Map<String, dynamic>)).toList();
          _featuredCourses = featList.map((e) => Course.fromJson(e as Map<String, dynamic>)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = tr('failed_load_dashboard');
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
    final user = AuthService().currentUser;

    if (_isLoading) {
      return const Scaffold(body: LoadingView());
    }

    if (_error != null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
          child: ErrorView(
            title: tr('error_loading_dashboard'),
            message: _error,
            onRetry: _fetchDashboardData,
            retryLabel: tr('retry'),
            icon: Icons.error_outline,
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: RefreshIndicator(
          onRefresh: _fetchDashboardData,
          color: AppConstants.secondaryCyan,
          backgroundColor: AppConstants.cardDark,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                GradientHeader(
                  title: tr('hello_student', args: {'name': user?.name ?? 'Student'}),
                  subtitle: tr('dashboard_subtitle'),
                ),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimationLimiter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: AnimationConfiguration.toStaggeredList(
                        duration: const Duration(milliseconds: 600),
                        childAnimationBuilder: (widget) => SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(child: widget),
                        ),
                        children: [
                          // Stats grid (2x2)
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.4,
                            children: [
                              StatCard(
                                title: tr('stat_enrolled'),
                                value: _stats['total_enrolled'].toString(),
                                icon: Icons.collections_bookmark_rounded,
                                color: AppConstants.primaryTeal,
                              ),
                              StatCard(
                                title: tr('stat_in_progress'),
                                value: _stats['in_progress'].toString(),
                                icon: Icons.pending_actions_rounded,
                                color: AppConstants.secondaryCyan,
                              ),
                              StatCard(
                                title: tr('stat_completed'),
                                value: _stats['completed'].toString(),
                                icon: Icons.check_circle_outline_rounded,
                                color: AppConstants.accentGreen,
                              ),
                              StatCard(
                                title: tr('stat_exam_attempts'),
                                value: '${_stats['passed_exams']}/${_stats['exam_attempts']}',
                                icon: Icons.quiz_rounded,
                                color: Colors.purpleAccent,
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 30),
                          
                          // Recent Enrolled Courses
                          if (_recentCourses.isNotEmpty) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tr('continue_learning'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 220,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _recentCourses.length,
                                itemBuilder: (context, index) {
                                  final enrollment = _recentCourses[index];
                                  return Container(
                                    width: 260,
                                    margin: const EdgeInsets.only(right: 16),
                                    child: CourseCard(
                                      course: enrollment.course,
                                      showProgress: true,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => CourseDetailScreen(courseId: enrollment.course.id),
                                          ),
                                        ).then((_) => _fetchDashboardData()); // Reload dashboard on return
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],

                          // Featured Courses
                          if (_featuredCourses.isNotEmpty) ...[
                            Text(
                              tr('explore_featured'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _featuredCourses.length,
                              itemBuilder: (context, index) {
                                final course = _featuredCourses[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: CourseCard(
                                    course: course,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => CourseDetailScreen(courseId: course.id),
                                        ),
                                      ).then((_) => _fetchDashboardData()); // Reload dashboard on return
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                          
                          const SizedBox(height: AppConstants.navClearance),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
