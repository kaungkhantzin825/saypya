import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../models/enrollment.dart';
import '../widgets/course_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/state_views.dart';
import 'course_detail_screen.dart';

class MyCoursesTab extends StatefulWidget {
  const MyCoursesTab({super.key});

  @override
  State<MyCoursesTab> createState() => _MyCoursesTabState();
}

class _MyCoursesTabState extends State<MyCoursesTab> {
  bool _isLoading = true;
  String? _error;
  List<Enrollment> _enrollments = [];

  @override
  void initState() {
    super.initState();
    _fetchMyCourses();
  }

  Future<void> _fetchMyCourses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService().get('/my-courses');
      if (response['success'] == true) {
        final enrollList = response['courses'] as List? ?? [];
        setState(() {
          _enrollments = enrollList.map((e) => Enrollment.fromJson(e as Map<String, dynamic>)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = tr('failed_load_my_courses');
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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: Column(
          children: [
            // Header
            GradientHeader(
              title: tr('my_learning_title'),
              subtitle: tr('my_learning_subtitle'),
              height: 120,
            ),

            // Enrolled courses list
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchMyCourses,
                color: AppConstants.secondaryCyan,
                child: _isLoading
                    ? const LoadingView()
                    : _error != null
                        ? ErrorView(
                            title: tr('error_loading_my_courses'),
                            message: _error!,
                            onRetry: _fetchMyCourses,
                            retryLabel: tr('retry'),
                            icon: Icons.error_outline,
                          )
                        : _enrollments.isEmpty
                            ? EmptyView(
                                icon: Icons.menu_book_rounded,
                                title: tr('no_enrolled_courses'),
                                message: tr('browse_catalogue'),
                              )
                            : AnimationLimiter(
                                child: ListView.builder(
                                  padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: AppConstants.navClearance),
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _enrollments.length,
                                  itemBuilder: (context, index) {
                                    final enrollment = _enrollments[index];
                                    return AnimationConfiguration.staggeredList(
                                      position: index,
                                      duration: const Duration(milliseconds: 500),
                                      child: SlideAnimation(
                                        verticalOffset: 50.0,
                                        child: FadeInAnimation(
                                          child: Padding(
                                            padding: const EdgeInsets.only(bottom: 16),
                                            child: CourseCard(
                                              course: enrollment.course,
                                              showProgress: true,
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => CourseDetailScreen(courseId: enrollment.course.id),
                                                  ),
                                                ).then((_) => _fetchMyCourses());
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
