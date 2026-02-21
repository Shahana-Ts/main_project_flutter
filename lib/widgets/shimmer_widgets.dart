import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerLoading({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius ?? BorderRadius.circular(4),
        ),
      ),
    );
  }
}

class CourseCardShimmer extends StatelessWidget {
  const CourseCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerLoading(width: 200, height: 112), // Aspect ratio 16:9
          const SizedBox(height: 8),
          ShimmerLoading(width: 180, height: 16),
          const SizedBox(height: 4),
          ShimmerLoading(width: 120, height: 12),
          const SizedBox(height: 4),
          ShimmerLoading(width: 80, height: 14),
        ],
      ),
    );
  }
}

class MyCourseCardShimmer extends StatelessWidget {
  const MyCourseCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ShimmerLoading(
                width: 80,
                height: 80,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLoading(width: double.infinity, height: 18),
                    const SizedBox(height: 4),
                    ShimmerLoading(width: 100, height: 14),
                    const SizedBox(height: 12),
                    ShimmerLoading(width: 60, height: 14),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ShimmerLoading(
            width: double.infinity,
            height: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}
