import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  final ValueNotifier<String> currentLanguage = ValueNotifier<String>(
    'my',
  ); // 'my' for Myanmar, 'en' for English

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('app_language') ?? 'my'; // Myanmar is default
    currentLanguage.value = lang;
  }

  Future<void> setLanguage(String lang) async {
    currentLanguage.value = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', lang);
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // General & Actions
      'app_name': 'Sanpya Learning',
      'retry': 'Retry',
      'try_again': 'Try Again',
      'cancel': 'Cancel',
      'save': 'Save',
      'saving': 'Saving...',
      'error': 'Error',
      'success': 'Success',
      'all': 'All',
      'loading': 'Loading...',
      'none_available': 'None available',

      // Connection / Error Messages
      'connection_error': 'Connection Error',
      'failed_load_dashboard': 'Failed to load dashboard data.',
      'error_loading_dashboard': 'Error Loading Dashboard',
      'failed_load_courses': 'Failed to load courses.',
      'error_loading_courses': 'Error Loading Courses',
      'failed_load_my_courses': 'Failed to load my courses.',
      'error_loading_my_courses': 'Error Loading My Courses',
      'failed_load_profile': 'Failed to load profile details.',
      'error_loading_profile': 'Error Loading Profile',
      'invalid_credentials': 'Invalid email or password.',

      // Bottom Tabs / Navigation
      'tab_courses': 'Courses',
      'tab_dashboard': 'Dashboard',
      'tab_my_courses': 'My Learning',
      'tab_profile': 'Profile',
      'tab_sign_in': 'Sign In',

      // Login Screen
      'welcome_back': 'Welcome Back',
      'login_subtitle': 'Sign in to access your academy student portal',
      'demo_credentials': 'Demo Credentials (Tap to autofill)',
      'email': 'Email',
      'enter_email': 'Enter your email',
      'email_required': 'Email is required',
      'invalid_email': 'Please enter a valid email',
      'password': 'Password',
      'enter_password': 'Enter your password',
      'password_required': 'Password is required',
      'password_too_short': 'Password must be at least 6 characters',
      'forgot_password': 'Forgot password?',
      'login_btn': 'Sign In',
      'logging_in': 'Signing in...',
      'no_account': 'Don\'t have an account?',
      'sign_up': 'Sign Up',
      'already_have_account': 'Already have an account?',

      // Register Screen
      'create_account': 'Create Account',
      'register_subtitle':
          'Join Sanpya Learning and start your learning journey',
      'full_name': 'Full Name',
      'enter_name': 'Enter your full name',
      'name_required': 'Name is required',
      'confirm_password': 'Confirm Password',
      'enter_confirm_password': 'Confirm your password',
      'passwords_not_match': 'Passwords do not match',
      'register_btn': 'Create Account',
      'registering': 'Creating account...',
      'registration_success':
          'Your email is verified. Welcome to Sanpya Learning!',

      // Dashboard
      'hello_student': 'Hello, {name}!',
      'dashboard_subtitle': 'Let\'s learn something new today.',
      'stat_enrolled': 'Enrolled Courses',
      'stat_in_progress': 'In Progress',
      'stat_completed': 'Completed Class',
      'stat_exam_attempts': 'Exam Attempts',
      'continue_learning': 'Continue Learning',
      'explore_featured': 'Explore Featured Courses',

      // Courses Tab
      'explore_courses': 'Explore Courses',
      'browse_freely': 'Browse freely',
      'courses_found': '{count} courses',
      'search_courses': 'Search courses...',
      'no_courses_found': 'No courses found.',
      'course_level': 'Level',
      'course_language': 'Language',
      'course_price': 'Price',
      'free': 'Free',
      'filter_title': 'Filter Courses',
      'reset_all': 'Reset All',
      'apply_filters': 'Apply Filters',
      'sort_by': 'Sort By',
      'sort_newest': 'Newest',
      'sort_rating': 'Rating',
      'sort_price_low': 'Price: Low to High',
      'sort_price_high': 'Price: High to Low',

      // My Courses Tab
      'my_learning_title': 'My Learning Journey',
      'my_learning_subtitle': 'Track your active courses and performance',
      'no_enrolled_courses': 'You are not enrolled in any courses yet.',
      'browse_catalogue': 'Browse Catalogue',
      'completion_percentage': '{percent}% Completed',

      // Profile Tab
      'student_profile': 'Student Profile',
      'portal_settings': 'Portal settings & details',
      'biography': 'Biography',
      'phone_number': 'Phone Number',
      'country': 'Country',
      'edit_profile': 'Edit Profile',
      'app_language': 'App Language',
      'english': 'English',
      'myanmar': 'Myanmar',
      'sign_out': 'Sign Out',
      'sign_out_confirm': 'Are you sure you want to sign out of your account?',
      'not_specified': 'Not specified',
      'update_success': 'Profile updated successfully!',
      'bio_required': 'Bio is required',
      'phone_required': 'Phone number is required',
      'country_required': 'Country is required',

      // Course Details
      'course_details': 'Course Details',
      'about_course': 'About this course',
      'what_you_will_learn': 'What you will learn',
      'requirements': 'Requirements',
      'curriculum': 'Curriculum',
      'reviews': 'Student Reviews',
      'no_reviews': 'No reviews yet for this course.',
      'lessons_count': '{count} lessons',
      'sections_count': '{count} sections',
      'start_learning': 'Start Learning Now',
      'resume_learning': 'Resume Learning',
      'pending_approval': 'Pending Enrollment Approval',
      'enroll_now': 'Enroll in this course',
      'enrolling': 'Enrolling...',
      'take_exam': 'Take Certification Exam',
      'exam_locked': 'Exam Locked (Complete all lessons first)',

      // Lesson Screen
      'lesson_details': 'Lesson Details',
      'video_lecture': 'Video Lecture',
      'study_notes': 'Study Notes / Text Content',
      'mark_as_completed': 'Mark as Completed',
      'mark_as_incomplete': 'Mark as Incomplete',

      // Exam Screen
      'quiz_duration': 'Duration: {duration} mins',
      'passing_percentage': 'Passing Score: {score}%',
      'start_exam': 'Start Exam',
      'exam_instruction':
          'Do not refresh or exit this screen. Once started, the timer will count down and submit automatically when expired.',
      'submitting_exam': 'Submitting and grading exam...',
      'question_number': 'Question {number} of {total}',
      'points_value': '{points} pts',
      'submit_exam': 'Submit Exam',

      // Exam Results
      'exam_results': 'Exam Results',
      'passed': 'PASSED',
      'failed': 'FAILED',
      'exam_passed_congrats':
          'Congratulations! You have successfully passed the exam.',
      'exam_failed_msg':
          'You did not reach the passing score. Please review the material and try again.',
      'score_achieved': 'Score: {score}/{total} ({percent}%)',
      'passing_required': 'Passing Score Required: {score}%',
      'back_to_course': 'Back to Course',
      'your_answers': 'Your Answers Summary',
      'correct': 'Correct',
      'incorrect': 'Incorrect',
      'correct_answer_was': 'Correct answer: {answer}',

      // Courses Tab (additional)
      'try_adjusting_filters': 'Try adjusting your filters or search keywords.',
      'clear_filters': 'Clear Filters',
      'sort_popular': 'Popular',
      'difficulty_level': 'Difficulty Level',
      'level_all': 'All Levels',
      'level_beginner': 'Beginner',
      'level_intermediate': 'Intermediate',
      'level_advanced': 'Advanced',
      'loading_catalogue': 'Loading catalogue...',
      'course_count_available': '{count} courses available · Browse freely',

      // Course Details (additional)
      'error_loading_course': 'Error Loading Course',
      'failed_load_course': 'Failed to load course details.',
      'no_description': 'No description available for this course.',
      'description_label': 'Description',
      'course_completion_progress': 'Course Completion Progress',
      'price_label': 'Price',
      'instructor_label': 'Instructor',
      'lessons_stat': '{count} Lessons',
      'tab_about': 'About',
      'no_curriculum': 'No curriculum sections available.',
      'video_word': 'Video',
      'preview_label': 'PREVIEW',
      'enroll_required_message':
          'Please enroll in the course to access this lesson.',
      'no_reviews_yet_first': 'No reviews yet. Be the first to review!',
      'take_course_exam': 'TAKE COURSE EXAM',
      'enrollment_requested':
          'Enrollment requested successfully! Please wait for admin approval.',

      // Lesson Screen (additional)
      'error_loading_lesson': 'Error Loading Lesson',
      'failed_load_lesson': 'Failed to load lesson details.',
      'loading_lesson': 'Loading lesson...',
      'lesson_description_label': 'Lesson Description',
      'study_material': 'Study Material',
      'duration_unknown': 'Duration unknown',
      'completed_label': 'COMPLETED',
      'incomplete_label': 'INCOMPLETE',
      'overall_course_progress': 'Overall Course Progress: {percent}%',
      'lesson_marked_complete': 'Lesson marked as completed!',
      'lesson_marked_incomplete': 'Lesson marked as incomplete.',
      'update_status_failed': 'Failed to update status: {error}',

      // Exam Screen (additional)
      'tab_exams': 'Exams',
      'course_exams_title': 'Course Exams',
      'failed_load_exams': 'Failed to load exams list.',
      'error_loading_exams': 'Failed to load exams',
      'no_exams_published': 'No exams have been published for this course yet.',
      'best_score_label': 'Best score: {score}%',
      'attempts_count': '({count} attempts)',
      'no_attempts_yet': 'No attempts yet',
      'complete_course_first': 'Complete course first',
      'limit_reached': 'Limit reached',
      'passed_badge': 'PASSED',
      'exam_stat_questions': '{count} Qs',
      'exam_stat_points': '{count} Pts',
      'exam_stat_minutes': '{count} Mins',
      'exam_stat_pass': '{count}% Pass',
      'quit_exam_title': 'Quit Exam?',
      'quit_exam_message':
          'Your progress will not be saved if you leave. Are you sure you want to quit?',
      'quit_btn': 'Quit',
      'submit_exam_title': 'Submit Exam',
      'submit_exam_unanswered_confirm':
          'You have {count} unanswered questions. Are you sure you want to submit?',
      'submit_exam_confirm': 'Are you sure you want to submit your exam now?',
      'submit_btn': 'Submit',
      'time_up_message': 'Time\'s up! Submitting your exam automatically...',
      'start_exam_failed': 'Failed to start exam: {error}',
      'submit_exam_failed': 'Failed to submit exam: {error}',

      // Exam Result Screen (additional)
      'exam_result_title': 'Exam Result',
      'error_loading_results': 'Error loading results',
      'failed_load_results': 'Failed to load exam results.',
      'congratulations': 'CONGRATULATIONS!',
      'keep_learning': 'KEEP LEARNING!',
      'exam_passed_short': 'You successfully passed this exam.',
      'exam_failed_short': 'You did not achieve the required passing score.',
      'score_label': 'Score: {score}/{total}',
      'required_label': 'REQUIRED',
      'status_label': 'STATUS',
      'pending_grading': 'PENDING GRADING',
      'review_answers_count': 'Review Answers ({count} Questions)',
      'your_answer_label': 'Your Answer: ',
      'correct_answer_label': 'Correct Answer: ',
      'no_answer': 'No answer',
      'points_earned_label': 'Points: {earned}/{max}',
      'back_to_course_btn': 'BACK TO COURSE',

      // Login / Guest Home (additional)
      'login_subtitle_full':
          'Sign in to access your full student dashboard,\nmy courses, and exam results.',
      'min_password_length': 'At least 8 characters.',
      'sign_in_to_dashboard': 'Sign In to Dashboard',
      'unlock_with_account': 'Unlock with your account',
      'feature_dashboard': 'Personal Dashboard & Progress Tracking',
      'feature_courses': 'My Enrolled Courses & Lessons',
      'feature_exams': 'Exams, Results & Certificates',
      'feature_profile': 'Profile & Account Settings',
      'app_footer_version': 'Sanpya Learning Portal v1.0',
      'app_title_full': 'SANPYA LEARNING',

      // Splash / brand
      'splash_tagline': 'Online Learning Student Portal',

      // Registration — step 1 parks the signup and emails a code; step 2
      // verifies it. Accounts are created as active, so there is no approval wait.
      'registration_failed': 'Registration failed. Please try again.',
      'check_your_email': 'Check your inbox',
      'code_sent_to': 'We sent a 6-digit verification code to {email}.',
      'code_hint':
          'The code expires in 24 hours. Check your spam folder if you do not see it.',
      'verify_btn': 'Verify & Continue',
      'verifying': 'Verifying...',
      'resend_code': 'Resend code',
      'resend_code_in': 'Resend code in {seconds}s',
      'resend_code_sent': 'A new code is on its way.',
      'use_different_email': 'Use a different email',
      'code_length_error': 'Please enter the 6-digit code from your email.',
      'verification_failed': 'We could not verify that code.',
      'optional': 'Optional',
      'password_min_8': 'At least 8 characters',

      // Shared labels
      'free_badge': 'FREE',
      'progress_label': 'Progress',
      'completed_short': 'Completed',
      'not_available': 'N/A',
      'role_label': 'Role',
      'status_active': 'Active',
      'student_label': 'Student',
    },
    'my': {
      // General & Actions
      'app_name': 'Sanpya Learning',
      'retry': 'ထပ်ကြိုးစားရန်',
      'try_again': 'ထပ်စမ်းကြည့်ရန်',
      'cancel': 'မလုပ်တော့ပါ',
      'save': 'သိမ်းဆည်းရန်',
      'saving': 'သိမ်းဆည်းနေသည်...',
      'error': 'အမှားအယွင်း',
      'success': 'အောင်မြင်ပါသည်',
      'all': 'အားလုံး',
      'loading': 'လုပ်ဆောင်နေသည်...',
      'none_available': 'မရှိသေးပါ',

      // Connection / Error Messages
      'connection_error': 'ကွန်ရက်ချိတ်ဆက်မှု အမှားအယွင်း',
      'failed_load_dashboard': 'ဒက်ရှ်ဘုတ် အချက်အလက်များ မရယူနိုင်ပါ။',
      'error_loading_dashboard': 'ဒက်ရှ်ဘုတ် ပြသရန် မအောင်မြင်ပါ',
      'failed_load_courses': 'သင်တန်းများ မရယူနိုင်ပါ။',
      'error_loading_courses': 'သင်တန်းများ ပြသရန် မအောင်မြင်ပါ',
      'failed_load_my_courses': 'ကျွန်ုပ်၏သင်တန်းများ မရယူနိုင်ပါ။',
      'error_loading_my_courses': 'ကျွန်ုပ်၏သင်တန်းများ ပြသရန် မအောင်မြင်ပါ',
      'failed_load_profile': 'ပရိုဖိုင် အချက်အလက်များ မရယူနိုင်ပါ။',
      'error_loading_profile': 'ပရိုဖိုင် ပြသရန် မအောင်မြင်ပါ',
      'invalid_credentials': 'အီးမေးလ် သို့မဟုတ် စကားဝှက် မှားယွင်းနေပါသည်။',

      // Bottom Tabs / Navigation
      'tab_courses': 'သင်တန်းများ',
      'tab_dashboard': 'ပင်မစာမျက်နှာ',
      'tab_my_courses': 'ကျွန်ုပ်သင်တန်းများ',
      'tab_profile': 'ပရိုဖိုင်',
      'tab_sign_in': 'အကောင့်ဝင်ရန်',

      // Login Screen
      'welcome_back': 'ကြိုဆိုပါသည်',
      'login_subtitle': 'သင်၏ ကျောင်းသားဝင်ပေါက်သို့ ဝင်ရောက်ရန် အကောင့်ဝင်ပါ',
      'demo_credentials': 'စမ်းသပ်အကောင့်များ (ဖြည့်စွက်ရန် နှိပ်ပါ)',
      'email': 'အီးမေးလ်လိပ်စာ',
      'enter_email': 'အီးမေးလ်လိပ်စာ ရိုက်ထည့်ပါ',
      'email_required': 'အီးမေးလ် ဖြည့်ရန် လိုအပ်ပါသည်',
      'invalid_email': 'မှန်ကန်သော အီးမေးလ်လိပ်စာ ဖြစ်ရပါမည်',
      'password': 'စကားဝှက်',
      'enter_password': 'စကားဝှက် ရိုက်ထည့်ပါ',
      'password_required': 'စကားဝှက် ဖြည့်ရန် လိုအပ်ပါသည်',
      'password_too_short': 'စကားဝှက်သည် အနည်းဆုံး ၆ လုံး ရှိရပါမည်',
      'forgot_password': 'စကားဝှက် မေ့သွားပါသလား။',
      'login_btn': 'အကောင့်ဝင်ရန်',
      'logging_in': 'အကောင့်ဝင်နေပါသည်...',
      'no_account': 'အကောင့်မရှိသေးဘူးလား။',
      'sign_up': 'အကောင့်ဖွင့်ရန်',
      'already_have_account': 'အကောင့်ရှိပြီးသား ဖြစ်ပါသလား။',

      // Register Screen
      'create_account': 'အကောင့်အသစ်ဖွင့်ရန်',
      'register_subtitle': 'Sanpya Learning ပါဝင်၍ သင်ယူမှုခရီးစဉ်ကို စတင်ပါ',
      'full_name': 'နာမည်အပြည့်အစုံ',
      'enter_name': 'နာမည်အပြည့်အစုံ ရိုက်ထည့်ပါ',
      'name_required': 'နာမည် ဖြည့်ရန် လိုအပ်ပါသည်',
      'confirm_password': 'စကားဝှက် အတည်ပြုရန်',
      'enter_confirm_password': 'စကားဝှက်ကို ထပ်မံရိုက်ထည့်ပါ',
      'passwords_not_match': 'စကားဝှက်များ မကိုက်ညီပါ',
      'register_btn': 'အကောင့်ဖွင့်မည်',
      'registering': 'အကောင့်ဖွင့်နေပါသည်...',
      'registration_success': 'သင့်အီးမေးလ်ကို အတည်ပြုပြီးပါပြီ။ Sanpya Learning မှ ကြိုဆိုပါသည်!',

      // Dashboard
      'hello_student': 'မင်္ဂလာပါ {name}!',
      'dashboard_subtitle': 'ယနေ့ အသစ်သစ်သောအရာများကို လေ့လာကြစို့။',
      'stat_enrolled': 'အပ်နှံထားသော သင်တန်းများ',
      'stat_in_progress': 'သင်ယူဆဲ သင်တန်းများ',
      'stat_completed': 'ပြီးဆုံးခဲ့သော အတန်းများ',
      'stat_exam_attempts': 'စာမေးပွဲ ဖြေဆိုမှုများ',
      'continue_learning': 'ဆက်လက် လေ့လာရန်',
      'explore_featured': 'အထူးအကြံပြုထားသော သင်တန်းများ',

      // Courses Tab
      'explore_courses': 'သင်တန်းများ ရှာဖွေရန်',
      'browse_freely': 'အခမဲ့ လေ့လာကြည့်ရှုပါ',
      'courses_found': 'သင်တန်း {count} ခု',
      'search_courses': 'သင်တန်းများ ရှာဖွေပါ...',
      'no_courses_found': 'သင်တန်းများ မတွေ့ရှိပါ။',
      'course_level': 'အဆင့်အတန်း',
      'course_language': 'ဘာသာစကား',
      'course_price': 'ဈေးနှုန်း',
      'free': 'အခမဲ့',
      'filter_title': 'သင်တန်းများ စစ်ထုတ်ရန်',
      'reset_all': 'မူလအတိုင်း ပြန်လုပ်ရန်',
      'apply_filters': 'သတ်မှတ်ချက်များ အသုံးပြုရန်',
      'sort_by': 'စီစစ်ရန်',
      'sort_newest': 'အသစ်ဆုံး',
      'sort_rating': 'အဆင့်သတ်မှတ်ချက်',
      'sort_price_low': 'ဈေးနှုန်း: အနည်းမှ အများ',
      'sort_price_high': 'ဈေးနှုန်း: အများမှ အနည်း',

      // My Courses Tab
      'my_learning_title': 'ကျွန်ုပ်၏ သင်ယူမှုခရီးစဉ်',
      'my_learning_subtitle':
          'သင်ယူဆဲသင်တန်းများနှင့် စွမ်းဆောင်ရည်များကို ကြည့်ရှုပါ',
      'no_enrolled_courses': 'သင်တန်းများ မအပ်နှံရသေးပါ။',
      'browse_catalogue': 'သင်တန်းစာရင်း ရှာဖွေပါ',
      'completion_percentage': '{percent}% ပြီးစီးမှု',

      // Profile Tab
      'student_profile': 'ကျောင်းသား ပရိုဖိုင်',
      'portal_settings': 'ကျောင်းသားဝင်ပေါက် ဆက်တင်များနှင့် အချက်အလက်များ',
      'biography': 'ကိုယ်ရေးအကျဉ်း',
      'phone_number': 'ဖုန်းနံပါတ်',
      'country': 'နိုင်ငံ',
      'edit_profile': 'ပရိုဖိုင် ပြင်ဆင်ရန်',
      'app_language': 'အက်ပ် ဘာသာစကား',
      'english': 'English (အင်္ဂလိပ်)',
      'myanmar': 'မြန်မာ (Myanmar)',
      'sign_out': 'အကောင့်ထွက်ရန်',
      'sign_out_confirm': 'အကောင့်ထဲမှ ထွက်ရန် သေချာပါသလား။',
      'not_specified': 'သတ်မှတ်မထားပါ',
      'update_success': 'ပရိုဖိုင် ပြင်ဆင်ပြီးပါပြီ။',
      'bio_required': 'ကိုယ်ရေးအကျဉ်း ဖြည့်ရန် လိုအပ်ပါသည်',
      'phone_required': 'ဖုန်းနံပါတ် ဖြည့်ရန် လိုအပ်ပါသည်',
      'country_required': 'နိုင်ငံ ဖြည့်ရန် လိုအပ်ပါသည်',

      // Course Details
      'course_details': 'သင်တန်း အသေးစိတ်',
      'about_course': 'သင်တန်းအကြောင်းအရာ',
      'what_you_will_learn': 'သင်တန်းမှ လေ့လာရမည့်အရာများ',
      'requirements': 'လိုအပ်ချက်များ',
      'curriculum': 'သင်ရိုးညွှန်းတမ်း',
      'reviews': 'ကျောင်းသားများ၏ သုံးသပ်ချက်များ',
      'no_reviews': 'သုံးသပ်ချက်များ မရှိသေးပါ။',
      'lessons_count': 'သင်ခန်းစာ {count} ခု',
      'sections_count': 'အပိုင်း {count} ပိုင်း',
      'start_learning': 'ယခုပင် စတင်သင်ယူပါ',
      'resume_learning': 'ဆက်လက်သင်ယူပါ',
      'pending_approval': 'အပ်နှံမှု အတည်ပြုရန် စောင့်ဆိုင်းနေပါသည်',
      'enroll_now': 'သင်တန်းအပ်နှံမည်',
      'enrolling': 'သင်တန်းအပ်နှံနေပါသည်...',
      'take_exam': 'လက်မှတ်ရ စာမေးပွဲဖြေဆိုမည်',
      'exam_locked':
          'စာမေးပွဲ ဖြေဆိုခွင့်မရှိသေးပါ (သင်ခန်းစာအားလုံး အရင်လေ့လာပါ)',

      // Lesson Screen
      'lesson_details': 'သင်ခန်းစာ အသေးစိတ်',
      'video_lecture': 'ဗီဒီယို သင်ခန်းစာ',
      'study_notes': 'စာဖတ်ရန် သင်ခန်းစာ အကြောင်းအရာ',
      'mark_as_completed': 'ပြီးစီးကြောင်း မှတ်သားရန်',
      'mark_as_incomplete': 'မပြီးသေးကြောင်း မှတ်သားရန်',

      // Exam Screen
      'quiz_duration': 'ဖြေဆိုချိန်: {duration} မိနစ်',
      'passing_percentage': 'အောင်မှတ်သတ်မှတ်ချက်: {score}%',
      'start_exam': 'စာမေးပွဲ စတင်ဖြေဆိုမည်',
      'exam_instruction':
          'ဤစာမျက်နှာကို ပြန်လည်မဖွင့်ပါနှင့် သို့မဟုတ် မထွက်ပါနှင့်။ စတင်ပြီးပါက အချိန်သည် စတင်ရေတွက်မည်ဖြစ်ပြီး အချိန်ကုန်ဆုံးပါက အလိုအလျောက် ပေးပို့သွားမည်ဖြစ်သည်။',
      'submitting_exam': 'စာမေးပွဲ အမှတ်ခြစ်နေပါသည်...',
      'question_number': 'မေးခွန်း {number} / စုစုပေါင်း {total}',
      'points_value': '{points} မှတ်',
      'submit_exam': 'စာမေးပွဲ အဖြေများ ပေးပို့မည်',

      // Exam Results
      'exam_results': 'စာမေးပွဲ ရလဒ်များ',
      'passed': 'အောင်မြင်သည်',
      'failed': 'ကျရှုံးသည်',
      'exam_passed_congrats':
          'ဂုဏ်ယူပါသည်! စာမေးပွဲကို အောင်မြင်စွာ ဖြေဆိုပြီးစီးခဲ့ပါသည်။',
      'exam_failed_msg':
          'အောင်မှတ် သတ်မှတ်ချက်ကို မမီခဲ့ပါ။ ကျေးဇူးပြု၍ သင်ခန်းစာများကို ပြန်လည်လေ့လာပြီး ထပ်မံကြိုးစားပါ။',
      'score_achieved': 'ရမှတ်: {score}/{total} ({percent}%)',
      'passing_required': 'အောင်မှတ်သတ်မှတ်ချက်: {score}%',
      'back_to_course': 'သင်တန်းသို့ ပြန်သွားမည်',
      'your_answers': 'သင့်အဖြေများ အကျဉ်းချုပ်',
      'correct': 'မှန်ကန်သည်',
      'incorrect': 'မှားယွင်းသည်',
      'correct_answer_was': 'အဖြေမှန်: {answer}',

      // Courses Tab (additional)
      'try_adjusting_filters':
          'သင့်၏ စစ်ထုတ်မှု သို့မဟုတ် ရှာဖွေမှုစာလုံးများကို ပြောင်းလဲကြည့်ပါ။',
      'clear_filters': 'စစ်ထုတ်မှုများ ရှင်းလင်းရန်',
      'sort_popular': 'လူကြိုက်များ',
      'difficulty_level': 'အခက်အခဲ အဆင့်',
      'level_all': 'အဆင့်အားလုံး',
      'level_beginner': 'အခြေခံ',
      'level_intermediate': 'အလယ်အလတ်',
      'level_advanced': 'အဆင့်မြင့်',
      'loading_catalogue': 'သင်တန်းစာရင်း ရယူနေသည်...',
      'course_count_available':
          'သင်တန်း {count} ခု ရရှိနိုင်ပါသည် · အခမဲ့ လေ့လာကြည့်ရှုပါ',

      // Course Details (additional)
      'error_loading_course': 'သင်တန်း ပြသရန် မအောင်မြင်ပါ',
      'failed_load_course': 'သင်တန်း အသေးစိတ် မရယူနိုင်ပါ။',
      'no_description': 'ဤသင်တန်းအတွက် ဖော်ပြချက် မရှိသေးပါ။',
      'description_label': 'ဖော်ပြချက်',
      'course_completion_progress': 'သင်တန်း ပြီးစီးမှု တိုးတက်ရာ',
      'price_label': 'ဈေးနှုန်း',
      'instructor_label': 'သင်တန်းပို့ချသူ',
      'lessons_stat': 'သင်ခန်းစာ {count} ခု',
      'tab_about': 'အကြောင်းအရာ',
      'no_curriculum': 'သင်ရိုးညွှန်းတမ်း မရှိသေးပါ။',
      'video_word': 'ဗီဒီယို',
      'preview_label': 'အစမ်းကြည့်ရှုရန်',
      'enroll_required_message': 'ဤသင်ခန်းစာကို ဝင်ရောက်ရန် သင်တန်းအပ်နှံပါ။',
      'no_reviews_yet_first':
          'သုံးသပ်ချက် မရှိသေးပါ။ ပထမဆုံး သုံးသပ်သူ ဖြစ်လိုက်ပါ!',
      'take_course_exam': 'သင်တန်း စာမေးပွဲ ဖြေဆိုမည်',
      'enrollment_requested':
          'သင်တန်းအပ်နှံမှု တောင်းဆိုပြီးပါပြီ! အက်ဒမင် အတည်ပြုချက်ကို စောင့်ဆိုင်းပါ။',

      // Lesson Screen (additional)
      'error_loading_lesson': 'သင်ခန်းစာ ပြသရန် မအောင်မြင်ပါ',
      'failed_load_lesson': 'သင်ခန်းစာ အသေးစိတ် မရယူနိုင်ပါ။',
      'loading_lesson': 'သင်ခန်းစာ ရယူနေသည်...',
      'lesson_description_label': 'သင်ခန်းစာ ဖော်ပြချက်',
      'study_material': 'လေ့လာစရာ အကြောင်းအရာ',
      'duration_unknown': 'ကြာချိန် မသိရသေးပါ',
      'completed_label': 'ပြီးစီးပြီး',
      'incomplete_label': 'မပြီးသေးပါ',
      'overall_course_progress': 'သင်တန်း စုစုပေါင်း တိုးတက်မှု: {percent}%',
      'lesson_marked_complete': 'သင်ခန်းစာ ပြီးစီးကြောင်း မှတ်သားပြီးပါပြီ!',
      'lesson_marked_incomplete': 'သင်ခန်းစာ မပြီးသေးကြောင်း မှတ်သားပြီးပါပြီ။',
      'update_status_failed': 'အခြေအနေ မွမ်းမံ၍ မရပါ: {error}',

      // Exam Screen (additional)
      'tab_exams': 'စာမေးပွဲများ',
      'course_exams_title': 'သင်တန်း စာမေးပွဲများ',
      'failed_load_exams': 'စာမေးပွဲစာရင်း မရယူနိုင်ပါ။',
      'error_loading_exams': 'စာမေးပွဲများ ပြသရန် မအောင်မြင်ပါ',
      'no_exams_published':
          'ဤသင်တန်းအတွက် စာမေးပွဲများ ထုတ်ပြန်ထားခြင်း မရှိသေးပါ။',
      'best_score_label': 'အကောင်းဆုံး ရမှတ်: {score}%',
      'attempts_count': '(ကြိမ် {count} ကြိုးစားခဲ့သည်)',
      'no_attempts_yet': 'ဖြေဆိုမှု မရှိသေးပါ',
      'complete_course_first': 'သင်တန်းအရင် ပြီးအောင် လုပ်ပါ',
      'limit_reached': 'အကြိမ်ရေ ပြည့်သွားပါပြီ',
      'passed_badge': 'အောင်မြင်သည်',
      'exam_stat_questions': 'မေးခွန်း {count} ခု',
      'exam_stat_points': '{count} မှတ်',
      'exam_stat_minutes': '{count} မိနစ်',
      'exam_stat_pass': 'အောင်မှတ် {count}%',
      'quit_exam_title': 'စာမေးပွဲမှ ထွက်မည်လား?',
      'quit_exam_message':
          'သင် ထွက်ခွာပါက တိုးတက်မှုကို မသိမ်းဆည်းနိုင်ပါ။ သေချာပါသလား?',
      'quit_btn': 'ထွက်မည်',
      'submit_exam_title': 'စာမေးပွဲ ပေးပို့ရန်',
      'submit_exam_unanswered_confirm':
          'သင့်တွင် အဖြေမပေးရသေးသော မေးခွန်း {count} ခု ရှိပါသည်။ ပေးပို့ရန် သေချာပါသလား?',
      'submit_exam_confirm': 'သင့်စာမေးပွဲကို ယခု ပေးပို့ရန် သေချာပါသလား?',
      'submit_btn': 'ပေးပို့မည်',
      'time_up_message':
          'အချိန်ကုန်ပါပြီ! သင့်စာမေးပွဲကို အလိုအလျောက် ပေးပို့နေပါသည်...',
      'start_exam_failed': 'စာမေးပွဲ စတင်၍ မရပါ: {error}',
      'submit_exam_failed': 'စာမေးပွဲ ပေးပို့၍ မရပါ: {error}',

      // Exam Result Screen (additional)
      'exam_result_title': 'စာမေးပွဲ ရလဒ်',
      'error_loading_results': 'ရလဒ်များ ပြသရန် မအောင်မြင်ပါ',
      'failed_load_results': 'စာမေးပွဲ ရလဒ်များ မရယူနိုင်ပါ။',
      'congratulations': 'ဂုဏ်ယူပါသည်!',
      'keep_learning': 'ဆက်လက် လေ့လာပါ!',
      'exam_passed_short': 'သင် ဤစာမေးပွဲကို အောင်မြင်စွာ ဖြေဆိုပြီးပါပြီ။',
      'exam_failed_short': 'လိုအပ်သော အောင်မှတ်ကို မရရှိခဲ့ပါ။',
      'score_label': 'ရမှတ်: {score}/{total}',
      'required_label': 'လိုအပ်သည်',
      'status_label': 'အခြေအနေ',
      'pending_grading': 'အမှတ်ပေးရန် စောင့်ဆိုင်းဆဲ',
      'review_answers_count': 'အဖြေများ ပြန်ကြည့်ရန် (မေးခွန်း {count} ခု)',
      'your_answer_label': 'သင့်အဖြေ: ',
      'correct_answer_label': 'မှန်ကန်သောအဖြေ: ',
      'no_answer': 'အဖြေ မရှိပါ',
      'points_earned_label': 'မှတ်: {earned}/{max}',
      'back_to_course_btn': 'သင်တန်းသို့ ပြန်သွားမည်',

      // Login / Guest Home (additional)
      'login_subtitle_full':
          'သင်၏ ကျောင်းသား ဒက်ရှ်ဘုတ်၊ သင်တန်းများနှင့် စာမေးပွဲရလဒ်များကို အပြည့်အဝ ဝင်ရောက်ရန် အကောင့်ဝင်ပါ။',
      'min_password_length': 'အနည်းဆုံး ၈ လုံး ရှိရပါမည်။',
      'sign_in_to_dashboard': 'ဒက်ရှ်ဘုတ်သို့ အကောင့်ဝင်ရန်',
      'unlock_with_account': 'သင့်အကောင့်ဖြင့် ဖွင့်ပါ',
      'feature_dashboard': 'ကိုယ်ပိုင် ဒက်ရှ်ဘုတ်နှင့် တိုးတက်မှု ခြေရာခံခြင်း',
      'feature_courses': 'ကျွန်ုပ် အပ်နှံထားသော သင်တန်းများနှင့် သင်ခန်းစာများ',
      'feature_exams': 'စာမေးပွဲများ၊ ရလဒ်များနှင့် လက်မှတ်များ',
      'feature_profile': 'ပရိုဖိုင်နှင့် အကောင့်ဆက်တင်များ',
      'app_footer_version': 'Sanpya Learning ပေါ်တယ် v1.0',
      'app_title_full': 'Sanpya Learning',

      // Splash / brand
      'splash_tagline': 'အွန်လိုင်း သင်ယူမှု ကျောင်းသား ပေါ်တယ်',

      // Registration — step 1 parks the signup and emails a code; step 2
      // verifies it. Accounts are created as active, so there is no approval wait.
      'registration_failed': 'အကောင့်ဖွင့်ခြင်း မအောင်မြင်ပါ။ ထပ်မံကြိုးစားပါ။',
      'check_your_email': 'သင့်အီးမေးလ်ကို စစ်ဆေးပါ',
      'code_sent_to':
          '{email} သို့ ဂဏန်း ၆ လုံးပါ အတည်ပြုကုဒ် ပေးပို့ထားပါသည်။',
      'code_hint':
          'ကုဒ်သည် ၂၄ နာရီ အတွင်း သက်တမ်းကုန်ပါမည်။ မတွေ့ပါက spam folder ကို စစ်ဆေးပါ။',
      'verify_btn': 'အတည်ပြု၍ ဆက်လုပ်မည်',
      'verifying': 'အတည်ပြုနေပါသည်...',
      'resend_code': 'ကုဒ် ပြန်ပို့ရန်',
      'resend_code_in': '{seconds} စက္ကန့်အကြာ ပြန်ပို့နိုင်သည်',
      'resend_code_sent': 'ကုဒ်အသစ် ပေးပို့ပြီးပါပြီ။',
      'use_different_email': 'အီးမေးလ် အခြားတစ်ခု အသုံးပြုရန်',
      'code_length_error': 'အီးမေးလ်မှ ဂဏန်း ၆ လုံးပါ ကုဒ်ကို ရိုက်ထည့်ပါ။',
      'verification_failed': 'ထိုကုဒ်ကို အတည်ပြု၍ မရပါ။',
      'optional': 'ရွေးချယ်နိုင်',
      'password_min_8': 'အနည်းဆုံး ၈ လုံး',

      // Shared labels
      'free_badge': 'အခမဲ့',
      'progress_label': 'တိုးတက်မှု',
      'completed_short': 'ပြီးစီး',
      'not_available': 'မရှိပါ',
      'role_label': 'အခန်းကဏ္ဍ',
      'status_active': 'အသုံးပြုနိုင်',
      'student_label': 'ကျောင်းသား',
    },
  };

  /// Exposed so tests can assert the two language maps stay in sync — a key
  /// added to English but not to Myanmar silently renders the raw key.
  @visibleForTesting
  static Map<String, Map<String, String>> get localizedValues => _localizedValues;

  String translate(String key, {Map<String, String>? arguments}) {
    String value = _localizedValues[currentLanguage.value]?[key] ?? key;
    if (arguments != null) {
      arguments.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }
}

// Global translator helper function
String tr(String key, {Map<String, String>? args}) {
  return LanguageService().translate(key, arguments: args);
}
