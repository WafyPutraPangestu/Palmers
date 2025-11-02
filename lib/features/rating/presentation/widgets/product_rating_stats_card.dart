import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/rating/domain/entities/rating_stats_entity.dart';

class ProductRatingStatsCard extends StatelessWidget {
  final RatingStatsEntity stats;
  final int productId;
  final String productName;

  const ProductRatingStatsCard({
    super.key,
    required this.stats,
    required this.productId,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rating & Ulasan',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(flex: 2, child: _buildOverallRating(context)),
                  const SizedBox(width: 20),
                  Expanded(flex: 3, child: _buildRatingDistribution(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverallRating(BuildContext context) {
    return Column(
      children: [
        Text(
          stats.averageRating.toStringAsFixed(1),
          style: context.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: context.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return Icon(
              index < stats.averageRating.round()
                  ? Icons.star
                  : Icons.star_border,
              color: Colors.amber,
              size: 20,
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          '${stats.totalRatings} ulasan',
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildRatingDistribution(BuildContext context) {
    return Column(
      children: List.generate(5, (index) {
        final rating = 5 - index;
        final distribution = stats.ratingDistribution[rating];
        final count = distribution?.count ?? 0;
        final percentage = distribution?.percentage ?? 0.0;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Text('$rating', style: context.textTheme.bodySmall),
              const SizedBox(width: 4),
              const Icon(Icons.star, color: Colors.amber, size: 12),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: context.colorScheme.surfaceContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.colorScheme.primary,
                  ),
                  minHeight: 6,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 30,
                child: Text(
                  '$count',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
