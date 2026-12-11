class Course {
  final int id;
  final String title;
  final String slug;
  final String? shortDescription;
  final String? description;
  final String? thumbnailUrl;
  final double price;
  final double? discountPrice;
  final double currentPrice;
  final double discountPercentage;
  final String? level;
  final String? language;
  final bool isFeatured;
  final bool isFree;
  final double averageRating;
  final int totalStudents;
  final int totalLessons;
  final String? totalDuration;
  final CategoryInfo? category;
  final InstructorInfo? instructor;
  
  // Extended fields for detail
  final List<String> requirements;
  final List<String> whatYouLearn;
  final List<CourseSection> sections;
  final List<CourseReview> reviews;
  final bool isEnrolled;
  final bool isPending;
  final int progress;

  Course({
    required this.id,
    required this.title,
    required this.slug,
    this.shortDescription,
    this.description,
    this.thumbnailUrl,
    required this.price,
    this.discountPrice,
    required this.currentPrice,
    required this.discountPercentage,
    this.level,
    this.language,
    required this.isFeatured,
    required this.isFree,
    required this.averageRating,
    required this.totalStudents,
    required this.totalLessons,
    this.totalDuration,
    this.category,
    this.instructor,
    this.requirements = const [],
    this.whatYouLearn = const [],
    this.sections = const [],
    this.reviews = const [],
    this.isEnrolled = false,
    this.isPending = false,
    this.progress = 0,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    var reqList = json['requirements'];
    List<String> requirements = [];
    if (reqList is List) {
      requirements = reqList.map((e) => e.toString()).toList();
    }

    var wylList = json['what_you_learn'];
    List<String> whatYouLearn = [];
    if (wylList is List) {
      whatYouLearn = wylList.map((e) => e.toString()).toList();
    }

    var secList = json['sections'];
    List<CourseSection> sections = [];
    if (secList is List) {
      sections = secList.map((e) => CourseSection.fromJson(e as Map<String, dynamic>)).toList();
    }

    var revList = json['reviews'];
    List<CourseReview> reviews = [];
    if (revList is List) {
      reviews = revList.map((e) => CourseReview.fromJson(e as Map<String, dynamic>)).toList();
    }

    return Course(
      id: _toInt(json['id']),
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      shortDescription: json['short_description'] as String?,
      description: json['description'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      price: _toDouble(json['price']),
      discountPrice: _toNullableDouble(json['discount_price']),
      currentPrice: _toDouble(json['current_price']),
      discountPercentage: _toDouble(json['discount_percentage']),
      level: json['level'] as String?,
      language: json['language'] as String?,
      isFeatured: (json['is_featured'] as bool?) ?? false,
      isFree: (json['is_free'] as bool?) ?? false,
      averageRating: _toDouble(json['average_rating']),
      totalStudents: _toInt(json['total_students']),
      totalLessons: _toInt(json['total_lessons']),
      totalDuration: json['total_duration']?.toString(),
      category: json['category'] != null ? CategoryInfo.fromJson(json['category'] as Map<String, dynamic>) : null,
      instructor: json['instructor'] != null ? InstructorInfo.fromJson(json['instructor'] as Map<String, dynamic>) : null,
      requirements: requirements,
      whatYouLearn: whatYouLearn,
      sections: sections,
      reviews: reviews,
      isEnrolled: json['is_enrolled'] as bool? ?? false,
      isPending: json['is_pending'] as bool? ?? false,
      progress: _toInt(json['progress']),
    );
  }
}

class CategoryInfo {
  final int? id;
  final String name;

  CategoryInfo({this.id, required this.name});

  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['id'] != null ? _toInt(json['id']) : null,
      name: json['name'] as String? ?? '',
    );
  }
}

class InstructorInfo {
  final int? id;
  final String name;
  final String? avatarUrl;

  InstructorInfo({this.id, required this.name, this.avatarUrl});

  factory InstructorInfo.fromJson(Map<String, dynamic> json) {
    return InstructorInfo(
      id: json['id'] != null ? _toInt(json['id']) : null,
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class CourseSection {
  final int id;
  final String title;
  final int sortOrder;
  final List<LessonSummary> lessons;

  CourseSection({
    required this.id,
    required this.title,
    required this.sortOrder,
    required this.lessons,
  });

  factory CourseSection.fromJson(Map<String, dynamic> json) {
    var lesList = json['lessons'];
    List<LessonSummary> lessons = [];
    if (lesList is List) {
      lessons = lesList.map((e) => LessonSummary.fromJson(e as Map<String, dynamic>)).toList();
    }
    return CourseSection(
      id: _toInt(json['id']),
      title: json['title'] as String? ?? '',
      sortOrder: _toInt(json['sort_order']),
      lessons: lessons,
    );
  }
}

class LessonSummary {
  final int id;
  final String title;
  final String type;
  final int? videoDuration;
  final String? formattedDuration;
  final bool isPreview;
  final bool isCompleted;
  final int sortOrder;

  LessonSummary({
    required this.id,
    required this.title,
    required this.type,
    this.videoDuration,
    this.formattedDuration,
    required this.isPreview,
    required this.isCompleted,
    required this.sortOrder,
  });

  factory LessonSummary.fromJson(Map<String, dynamic> json) {
    return LessonSummary(
      id: _toInt(json['id']),
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? 'video',
      videoDuration: json['video_duration'] != null ? _toInt(json['video_duration']) : null,
      formattedDuration: json['formatted_duration'] as String?,
      isPreview: (json['is_preview'] as bool? ?? false) || (json['is_preview'] is int && json['is_preview'] == 1) || (json['is_preview']?.toString() == '1'),
      isCompleted: (json['is_completed'] as bool? ?? false) || (json['is_completed'] is int && json['is_completed'] == 1) || (json['is_completed']?.toString() == '1'),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class CourseReview {
  final int id;
  final int rating;
  final String? review;
  final String userName;
  final String? avatarUrl;
  final String? createdAt;

  CourseReview({
    required this.id,
    required this.rating,
    this.review,
    required this.userName,
    this.avatarUrl,
    this.createdAt,
  });

  factory CourseReview.fromJson(Map<String, dynamic> json) {
    return CourseReview(
      id: _toInt(json['id']),
      rating: _toInt(json['rating']),
      review: json['review'] as String?,
      userName: json['user_name'] as String? ?? 'Anonymous',
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
