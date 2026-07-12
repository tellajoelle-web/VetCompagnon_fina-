/// Skeleton loaders (effet shimmer) pour les états de chargement.
///
/// Utilise le package `shimmer` déjà dans le pubspec.yaml.
library;

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton loader de base.
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius ?? BorderRadius.circular(8),
        ),
      ),
    );
  }
}

/// Skeleton loader pour une liste.
class ListSkeleton extends StatelessWidget {
  final int itemCount;
  final double itemHeight;
  final EdgeInsets padding;

  const ListSkeleton({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 80,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _ListItemSkeleton(
        height: itemHeight,
      ),
    );
  }
}

/// Skeleton loader pour une carte.
class CardSkeleton extends StatelessWidget {
  final double height;
  final EdgeInsets padding;

  const CardSkeleton({
    super.key,
    this.height = 120,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SkeletonLoader(
        width: double.infinity,
        height: height,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

/// Skeleton loader pour un élément de liste.
class _ListItemSkeleton extends StatelessWidget {
  final double height;

  const _ListItemSkeleton({required this.height});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SkeletonLoader(width: 56, height: 56, borderRadius: null),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonLoader(width: double.infinity, height: 16),
              const SizedBox(height: 8),
              const SkeletonLoader(width: 120, height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

/// Skeleton loader pour un profil.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          SkeletonLoader(width: 80, height: 80),
          SizedBox(height: 16),
          SkeletonLoader(width: 200, height: 20),
          SizedBox(height: 8),
          SkeletonLoader(width: 150, height: 16),
        ],
      ),
    );
  }
}

/// Skeleton loader pour un dashboard.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          SkeletonLoader(width: double.infinity, height: 120),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: SkeletonLoader(width: double.infinity, height: 100)),
              SizedBox(width: 16),
              Expanded(child: SkeletonLoader(width: double.infinity, height: 100)),
            ],
          ),
          SizedBox(height: 16),
          SkeletonLoader(width: double.infinity, height: 200),
        ],
      ),
    );
  }
}