import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../models/course.dart';
import 'glass_card.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;
  final bool showProgress;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.showProgress = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasDiscount = course.discountPrice != null && course.discountPrice! > 0 && course.discountPercentage > 0;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: AppConstants.radiusLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail with Hero
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppConstants.radiusLg),
                    topRight: Radius.circular(AppConstants.radiusLg),
                  ),
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Hero(
                      tag: 'course_thumb_${course.id}_${showProgress ? "enrolled" : "catalogue"}',
                      child: course.thumbnailUrl != null && course.thumbnailUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: course.thumbnailUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: AppConstants.cardDark,
                                child: const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppConstants.cardDark,
                                child: const Icon(Icons.image, color: AppConstants.textSecondary),
                              ),
                            )
                          : Container(
                              color: AppConstants.cardDark,
                              child: const Icon(Icons.school, color: AppConstants.textSecondary, size: 40),
                            ),
                    ),
                  ),
                ),
                // Level Tag
                if (course.level != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppConstants.glassBorder, width: 0.8),
                      ),
                      child: Text(
                        course.level!.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.secondaryCyan,
                        ),
                      ),
                    ),
                  ),
                // Rating tag
                Positioned(
                  bottom: 8,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          course.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Info
                  if (course.category != null)
                    Text(
                      course.category!.name.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                    ),
                  const SizedBox(height: 4),
                  // Title
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                  ),
                  const SizedBox(height: 8),

                  // Instructor info
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: course.instructor?.avatarUrl != null && course.instructor!.avatarUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: course.instructor!.avatarUrl!,
                                width: 20,
                                height: 20,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => const Icon(Icons.account_circle, size: 20, color: AppConstants.textSecondary),
                              )
                            : const Icon(Icons.account_circle, size: 20, color: AppConstants.textSecondary),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          course.instructor?.name ?? tr('instructor_label'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Bottom Part: Progress or Price
                  if (showProgress || course.isEnrolled) ...[
                    // Progress Indicator
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              course.progress == 100 ? tr('completed_short') : tr('progress_label'),
                              style: TextStyle(
                                fontSize: 11,
                                color: course.progress == 100 ? AppConstants.accentGreen : AppConstants.textSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${course.progress}%',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppConstants.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearPercentIndicator(
                          lineHeight: 6.0,
                          percent: course.progress / 100.0,
                          padding: EdgeInsets.zero,
                          barRadius: const Radius.circular(3),
                          backgroundColor: AppConstants.surfaceContainerHigh,
                          progressColor: course.progress == 100 ? AppConstants.accentGreen : AppConstants.tealDeep,
                        ),
                      ],
                    ),
                  ] else ...[
                    // Price tag
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (course.isFree)
                              Text(
                                tr('free_badge'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppConstants.accentGreen,
                                ),
                              )
                            else ...[
                              Text(
                                AppConstants.formatPrice(course.currentPrice),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppConstants.tealDeep,
                                ),
                              ),
                              if (hasDiscount) ...[
                                const SizedBox(width: 6),
                                Text(
                                  AppConstants.formatPrice(course.price),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppConstants.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                        if (!course.isFree && hasDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppConstants.accentRed.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppConstants.accentRed.withValues(alpha: 0.3), width: 0.5),
                            ),
                            child: Text(
                              '-${course.discountPercentage.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.accentRed,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
