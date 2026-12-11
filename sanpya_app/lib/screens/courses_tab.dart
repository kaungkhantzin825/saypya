import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../models/course.dart';
import '../widgets/course_card.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/state_views.dart';
import 'course_detail_screen.dart';

class CoursesTab extends StatefulWidget {
  const CoursesTab({super.key});

  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  List<Course> _courses = [];
  List<dynamic> _categories = [];
  
  // Filters
  String _searchQuery = '';
  int? _selectedCategoryId;
  String? _selectedLevel;
  String _selectedSort = 'newest';

  // Pagination
  int _currentPage = 1;
  int _lastPage = 1;
  int _totalCourses = 0;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  /// True when a filter other than the default is applied — drives the filter
  /// button's active styling.
  bool get _hasActiveFilters => _selectedLevel != null || _selectedSort != 'newest';

  @override
  void initState() {
    super.initState();
    _fetchCourses();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _currentPage < _lastPage) {
        _fetchMoreCourses();
      }
    }
  }

  Future<void> _fetchCourses({bool reset = true}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _currentPage = 1;
        _courses.clear();
        _error = null;
      });
    }

    try {
      final queryParams = <String, String>{
        'page': _currentPage.toString(),
        'sort': _selectedSort,
      };

      if (_searchQuery.isNotEmpty) {
        queryParams['search'] = _searchQuery;
      }
      if (_selectedCategoryId != null) {
        queryParams['category_id'] = _selectedCategoryId.toString();
      }
      if (_selectedLevel != null) {
        queryParams['level'] = _selectedLevel!;
      }

      final uriString = Uri(path: '/courses', queryParameters: queryParams).toString();
      final response = await ApiService().get(uriString);

      if (response['success'] == true) {
        final courseData = response['courses']['data'] as List? ?? [];
        final catData = response['categories'] as List? ?? [];

        setState(() {
          _categories = catData;
          final newCourses = courseData.map((e) => Course.fromJson(e as Map<String, dynamic>)).toList();
          if (reset) {
            _courses = newCourses;
          } else {
            _courses.addAll(newCourses);
          }
          _currentPage = response['courses']['current_page'] as int? ?? 1;
          _lastPage = response['courses']['last_page'] as int? ?? 1;
          _totalCourses = response['courses']['total'] as int? ?? 0;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = tr('failed_load_courses');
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

  Future<void> _fetchMoreCourses() async {
    setState(() {
      _isLoadingMore = true;
    });

    _currentPage++;
    await _fetchCourses(reset: false);

    setState(() {
      _isLoadingMore = false;
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategoryId = null;
      _selectedLevel = null;
      _selectedSort = 'newest';
    });
    _fetchCourses();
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
              title: tr('explore_courses'),
              subtitle: tr('browse_freely'),
              height: 120,
            ),

            // Search Bar & Filter options
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      onSubmitted: (_) => _fetchCourses(),
                      decoration: InputDecoration(
                        hintText: tr('search_courses'),
                        prefixIcon: const Icon(Icons.search, color: AppConstants.textSecondary),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: AppConstants.textSecondary),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                  _fetchCourses();
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Filter trigger — a real Material surface so it ripples and
                  // meets the 48dp touch target.
                  Material(
                    color: _hasActiveFilters
                        ? AppConstants.primaryContainer
                        : AppConstants.surfaceContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      side: BorderSide(
                        color: _hasActiveFilters
                            ? AppConstants.tealDeep
                            : AppConstants.outlineVariant,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => _showFilterBottomSheet(context),
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      child: SizedBox(
                        width: AppConstants.minTouchTarget,
                        height: AppConstants.minTouchTarget,
                        child: Center(
                          child: Icon(
                            Icons.tune_rounded,
                            color: _hasActiveFilters
                                ? AppConstants.tealDeep
                                : AppConstants.textSecondary,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Categories list (pills)
            if (_categories.isNotEmpty) ...[
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final isSelected = _selectedCategoryId == null;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(tr('all')),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategoryId = null;
                              });
                              _fetchCourses();
                            }
                          },
                        ),
                      );
                    }

                    final cat = _categories[index - 1];
                    final catId = cat['id'] as int;
                    final isSelected = _selectedCategoryId == catId;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat['name'] as String),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategoryId = selected ? catId : null;
                          });
                          _fetchCourses();
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Result count. `_totalCourses` is the paginator's total — using
            // `_courses.length` here would under-report on every page after
            // the first, since only loaded pages live in the list.
            if (!_isLoading && _error == null && _courses.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    tr('courses_found', args: {'count': _totalCourses.toString()}),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ),

            // Course List / Grid
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _fetchCourses(reset: true),
                color: AppConstants.secondaryCyan,
                child: _isLoading
                    ? const LoadingView()
                    : _error != null
                        ? ErrorView(
                            title: tr('error_loading_courses'),
                            message: _error!,
                            onRetry: () => _fetchCourses(),
                            retryLabel: tr('retry'),
                            icon: Icons.error_outline,
                          )
                        : _courses.isEmpty
                            ? EmptyView(
                                icon: Icons.search_off,
                                title: tr('no_courses_found'),
                                message: tr('try_adjusting_filters'),
                                action: TextButton(
                                  onPressed: _clearFilters,
                                  child: Text(tr('clear_filters'), style: const TextStyle(color: AppConstants.tealDeep)),
                                ),
                              )
                            : AnimationLimiter(
                                child: ListView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: AppConstants.navClearance),
                                  itemCount: _courses.length + (_isLoadingMore ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (index == _courses.length) {
                                      return const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 20),
                                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                      );
                                    }

                                    final course = _courses[index];
                                    return AnimationConfiguration.staggeredList(
                                      position: index,
                                      duration: const Duration(milliseconds: 500),
                                      child: SlideAnimation(
                                        verticalOffset: 50.0,
                                        child: FadeInAnimation(
                                          child: Padding(
                                            padding: const EdgeInsets.only(bottom: 16),
                                            child: CourseCard(
                                              course: course,
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => CourseDetailScreen(courseId: course.id),
                                                  ),
                                                ).then((_) => _fetchCourses(reset: false));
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

  // Filter Bottom Sheet
  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppConstants.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(24),
              color: AppConstants.cardDark,
              border: Border.all(color: Colors.transparent),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('filter_title'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            _selectedLevel = null;
                            _selectedSort = 'newest';
                          });
                        },
                        child: Text(tr('reset_all'), style: const TextStyle(color: AppConstants.accentRed)),
                      ),
                    ],
                  ),
                  const Divider(color: AppConstants.glassBorder),
                  const SizedBox(height: 16),

                  // Sort By
                  Text(tr('sort_by'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildFilterChip(setSheetState, tr('sort_newest'), 'newest', _selectedSort, (val) => _selectedSort = val),
                      _buildFilterChip(setSheetState, tr('sort_popular'), 'popular', _selectedSort, (val) => _selectedSort = val),
                      _buildFilterChip(setSheetState, tr('sort_rating'), 'rating', _selectedSort, (val) => _selectedSort = val),
                      _buildFilterChip(setSheetState, tr('sort_price_low'), 'price_low', _selectedSort, (val) => _selectedSort = val),
                      _buildFilterChip(setSheetState, tr('sort_price_high'), 'price_high', _selectedSort, (val) => _selectedSort = val),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Difficulty Level
                  Text(tr('difficulty_level'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildFilterChip(setSheetState, tr('level_all'), null, _selectedLevel, (val) => _selectedLevel = val),
                      _buildFilterChip(setSheetState, tr('level_beginner'), 'beginner', _selectedLevel, (val) => _selectedLevel = val),
                      _buildFilterChip(setSheetState, tr('level_intermediate'), 'intermediate', _selectedLevel, (val) => _selectedLevel = val),
                      _buildFilterChip(setSheetState, tr('level_advanced'), 'advanced', _selectedLevel, (val) => _selectedLevel = val),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Apply button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _fetchCourses(reset: true);
                      },
                      child: Text(tr('apply_filters')),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChip<T>(
    StateSetter setSheetState,
    String label,
    T value,
    T currentValue,
    Function(T) onSelected,
  ) {
    final isSelected = value == currentValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setSheetState(() {
            onSelected(value);
          });
        }
      },
    );
  }
}
