import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/course.dart';
import '../widgets/course_card.dart';
import '../widgets/glass_bottom_nav.dart';
import '../widgets/glass_card.dart';
import '../widgets/state_views.dart';
import 'course_detail_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class GuestHomeScreen extends StatefulWidget {
  const GuestHomeScreen({super.key});

  @override
  State<GuestHomeScreen> createState() => _GuestHomeScreenState();
}

class _GuestHomeScreenState extends State<GuestHomeScreen> {
  int _currentIndex = 0; // 0 = Courses, 1 = Sign In

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _currentIndex == 0
          ? const _PublicCoursesPage()
          : _LoginPage(onLoginSuccess: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }),
      bottomNavigationBar: GlassBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        destinations: [
          NavDestination(
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: tr('tab_courses'),
          ),
          NavDestination(
            icon: Icons.login_outlined,
            activeIcon: Icons.login_rounded,
            label: tr('tab_sign_in'),
          ),
        ],
      ),
    );
  }
}

// ─── Public Courses Page ────────────────────────────────────────────────────

class _PublicCoursesPage extends StatefulWidget {
  const _PublicCoursesPage();

  @override
  State<_PublicCoursesPage> createState() => _PublicCoursesPageState();
}

class _PublicCoursesPageState extends State<_PublicCoursesPage> {
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  List<Course> _courses = [];
  List<dynamic> _categories = [];

  String _searchQuery = '';
  int? _selectedCategoryId;
  String _selectedSort = 'newest';
  String? _selectedLevel;

  int _currentPage = 1;
  int _lastPage = 1;
  int _totalCourses = 0;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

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
      if (_searchQuery.isNotEmpty) queryParams['search'] = _searchQuery;
      if (_selectedCategoryId != null) queryParams['category_id'] = _selectedCategoryId.toString();
      if (_selectedLevel != null) queryParams['level'] = _selectedLevel!;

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
    setState(() => _isLoadingMore = true);
    _currentPage++;
    await _fetchCourses(reset: false);
    setState(() => _isLoadingMore = false);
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
    return Container(
      decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
      child: Column(
        children: [
          // ── Hero Header ──────────────────────────────────────────────────
          _buildHeroHeader(),

          const SizedBox(height: 16),

          // ── Search Bar ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    onSubmitted: (_) => _fetchCourses(),
                    decoration: InputDecoration(
                      hintText: tr('search_courses'),
                      prefixIcon: const Icon(Icons.search, color: AppConstants.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppConstants.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                                _fetchCourses();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _showFilterBottomSheet(context),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: (_selectedLevel != null || _selectedSort != 'newest')
                          ? AppConstants.cyanTealGradient
                          : LinearGradient(
                              colors: [
                                AppConstants.primaryTeal.withValues(alpha: 0.15),
                                AppConstants.secondaryCyan.withValues(alpha: 0.15),
                              ],
                            ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (_selectedLevel != null || _selectedSort != 'newest')
                            ? AppConstants.secondaryCyan
                            : AppConstants.primaryTeal.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppConstants.primaryTeal.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.filter_list_rounded,
                      color: (_selectedLevel != null || _selectedSort != 'newest')
                          ? Colors.white
                          : AppConstants.primaryTeal,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Category Pills ────────────────────────────────────────────────
          if (_categories.isNotEmpty) ...[
            SizedBox(
              height: 38,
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
                        onSelected: (_) {
                          setState(() => _selectedCategoryId = null);
                          _fetchCourses();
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
                        setState(() => _selectedCategoryId = selected ? catId : null);
                        _fetchCourses();
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],

          // ── Course List ───────────────────────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _fetchCourses(reset: true),
              color: AppConstants.secondaryCyan,
              child: _isLoading
                  ? const LoadingView()
                  : _error != null
                      ? _buildErrorState()
                      : _courses.isEmpty
                          ? _buildEmptyState()
                          : AnimationLimiter(
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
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
                                    duration: const Duration(milliseconds: 450),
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
                                                  builder: (_) => CourseDetailScreen(courseId: course.id),
                                                ),
                                              );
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
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppConstants.primaryTeal.withValues(alpha: 0.3),
            AppConstants.bgDark.withValues(alpha: 0.1),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: AppConstants.glassBorder, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Logo Image
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppConstants.secondaryCyan.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/sanpya_logo.png',
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tr('app_title_full'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppConstants.tealDeep,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tr('explore_courses'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppConstants.textPrimary,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLoading
                      ? tr('loading_catalogue')
                      : tr('course_count_available', args: {'count': _totalCourses.toString()}),
                  style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
                ),
              ],
            ),
          ),
          // Sign In CTA
          GestureDetector(
            onTap: () {
              final parentState = context.findAncestorStateOfType<_GuestHomeScreenState>();
              parentState?.setState(() => parentState._currentIndex = 1);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppConstants.cyanTealGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.primaryTeal.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.login_rounded, color: Colors.white, size: 15),
                  const SizedBox(width: 5),
                  Text(
                    tr('tab_sign_in'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return ErrorView(
      title: tr('connection_error'),
      message: _error!,
      onRetry: () => _fetchCourses(),
      retryLabel: tr('retry'),
      icon: Icons.wifi_off_rounded,
    );
  }

  Widget _buildEmptyState() {
    return EmptyView(
      icon: Icons.search_off_rounded,
      title: tr('no_courses_found'),
      message: tr('try_adjusting_filters'),
      action: TextButton(
        onPressed: _clearFilters,
        child: Text(tr('clear_filters'), style: const TextStyle(color: AppConstants.tealDeep)),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setSheetState) {
          Widget chip<T>(String label, T value, T current, Function(T) onSel) {
            final sel = value == current;
            return Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: sel,
                onSelected: (v) {
                  if (v) setSheetState(() => onSel(value));
                },
              ),
            );
          }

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
                    Text(tr('filter_title'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
                    TextButton(
                      onPressed: () => setSheetState(() {
                        _selectedLevel = null;
                        _selectedSort = 'newest';
                      }),
                      child: Text(tr('reset_all'), style: const TextStyle(color: AppConstants.accentRed)),
                    ),
                  ],
                ),
                const Divider(color: AppConstants.glassBorder),
                const SizedBox(height: 12),
                Text(tr('sort_by'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
                const SizedBox(height: 8),
                Wrap(children: [
                  chip(tr('sort_newest'), 'newest', _selectedSort, (v) => _selectedSort = v),
                  chip(tr('sort_popular'), 'popular', _selectedSort, (v) => _selectedSort = v),
                  chip(tr('sort_rating'), 'rating', _selectedSort, (v) => _selectedSort = v),
                  chip(tr('sort_price_low'), 'price_low', _selectedSort, (v) => _selectedSort = v),
                  chip(tr('sort_price_high'), 'price_high', _selectedSort, (v) => _selectedSort = v),
                ]),
                const SizedBox(height: 12),
                Text(tr('difficulty_level'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary)),
                const SizedBox(height: 8),
                Wrap(children: [
                  chip(tr('level_all'), null, _selectedLevel, (v) => _selectedLevel = v),
                  chip(tr('level_beginner'), 'beginner', _selectedLevel, (v) => _selectedLevel = v),
                  chip(tr('level_intermediate'), 'intermediate', _selectedLevel, (v) => _selectedLevel = v),
                  chip(tr('level_advanced'), 'advanced', _selectedLevel, (v) => _selectedLevel = v),
                ]),
                const SizedBox(height: 20),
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
        });
      },
    );
  }
}

// ─── Embedded Login Page ─────────────────────────────────────────────────────

class _LoginPage extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  const _LoginPage({required this.onLoginSuccess});

  @override
  State<_LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<_LoginPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = AuthService();
      final success = await authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      if (success) {
        widget.onLoginSuccess();
      } else {
        setState(() => _errorMessage = tr('invalid_credentials'));
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 24,
          left: 24,
          right: 24,
          bottom: 100,
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // App Logo
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppConstants.primaryTeal.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppConstants.primaryTeal.withValues(alpha: 0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.primaryTeal.withValues(alpha: 0.2),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.school_rounded, size: 52, color: AppConstants.secondaryCyan),
            ),

            const SizedBox(height: 20),

            Text(
              tr('welcome_back'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppConstants.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              tr('login_subtitle_full'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary, height: 1.5),
            ),

            const SizedBox(height: 28),

            // Error
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppConstants.accentRed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConstants.accentRed.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppConstants.accentRed, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 12, color: AppConstants.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Form Card
            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: tr('email'),
                        hintText: tr('enter_email'),
                        prefixIcon: const Icon(Icons.email_outlined, color: AppConstants.textSecondary),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return tr('email_required');
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) {
                          return tr('invalid_email');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _handleLogin(),
                      decoration: InputDecoration(
                        labelText: tr('password'),
                        hintText: tr('enter_password'),
                        prefixIcon: const Icon(Icons.lock_outlined, color: AppConstants.textSecondary),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppConstants.textSecondary,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return tr('password_required');
                        if (v.length < 6) return tr('min_password_length');
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: AppConstants.cyanTealGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppConstants.primaryTeal.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.login_rounded, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    tr('sign_in_to_dashboard'),
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Features info
            GlassCard(
              borderRadius: 16,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    tr('unlock_with_account'),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  _featureRow(Icons.dashboard_rounded, tr('feature_dashboard')),
                  _featureRow(Icons.book_rounded, tr('feature_courses')),
                  _featureRow(Icons.assignment_rounded, tr('feature_exams')),
                  _featureRow(Icons.person_rounded, tr('feature_profile')),
                ],
              ),
            ),

            const SizedBox(height: 24),
            
            // Register Section
            Column(
              children: [
                Text(
                  tr('no_account'),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppConstants.secondaryCyan,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.secondaryCyan.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.person_add_rounded,
                          color: AppConstants.secondaryCyan,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tr('create_account'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.secondaryCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Text(
              tr('app_footer_version'),
              style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: AppConstants.tealDeep, size: 16),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
          ),
        ],
      ),
    );
  }
}
