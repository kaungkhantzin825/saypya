class Lesson {
  final int id;
  final String title;
  final String? description;
  final String type;
  final String? videoUrl;
  final String? youtubeEmbedUrl;
  final String? videoUrlFull;
  final String? content;
  final int? videoDuration;
  final String? formattedDuration;
  final bool isPreview;
  final bool isCompleted;

  Lesson({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    this.videoUrl,
    this.youtubeEmbedUrl,
    this.videoUrlFull,
    this.content,
    this.videoDuration,
    this.formattedDuration,
    required this.isPreview,
    required this.isCompleted,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: _toInt(json['id']),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      type: json['type'] as String? ?? 'video',
      videoUrl: json['video_url'] as String?,
      youtubeEmbedUrl: json['youtube_embed_url'] as String?,
      videoUrlFull: json['video_url_full'] as String?,
      content: json['content'] as String?,
      videoDuration: json['video_duration'] != null ? _toInt(json['video_duration']) : null,
      formattedDuration: json['formatted_duration'] as String?,
      isPreview: (json['is_preview'] as bool? ?? false) || (json['is_preview'] is int && json['is_preview'] == 1) || (json['is_preview']?.toString() == '1'),
      isCompleted: (json['is_completed'] as bool? ?? false) || (json['is_completed'] is int && json['is_completed'] == 1) || (json['is_completed']?.toString() == '1'),
    );
  }
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
