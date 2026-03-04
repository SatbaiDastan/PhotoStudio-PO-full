import 'package:flutter/material.dart';

/// Виджет для отображения скелетона загрузки (shimmer effect) в премиальном стиле
class SkeletonLoader extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonLoader({
    super.key,
    this.width,
    this.height = 20,
    this.borderRadius,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(2),
            gradient: LinearGradient(
              begin: Alignment(_animation.value, 0),
              end: const Alignment(1, 0),
              colors: [
                theme.colorScheme.outline.withOpacity(0.1),
                theme.colorScheme.outline.withOpacity(0.05),
                theme.colorScheme.outline.withOpacity(0.1),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Скелетон для карточки заказа в стиле Memoire
class OrderCardSkeleton extends StatelessWidget {
  const OrderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                SkeletonLoader(width: 140, height: 28),
                SkeletonLoader(width: 60, height: 12),
              ],
            ),
            const SizedBox(height: 32),
            const SkeletonLoader(width: double.infinity, height: 1),
            const SizedBox(height: 24),
            Row(
              children: const [
                SkeletonLoader(width: 16, height: 16),
                SizedBox(width: 16),
                SkeletonLoader(width: 180, height: 12),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                SkeletonLoader(width: 16, height: 16),
                SizedBox(width: 16),
                SkeletonLoader(width: 120, height: 12),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Скелетон для списка
class ListSkeleton extends StatelessWidget {
  final int itemCount;

  const ListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      padding: const EdgeInsets.all(32),
      itemBuilder: (context, index) => const OrderCardSkeleton(),
    );
  }
}

/// Скелетон для аналитических карточек
class MetricCardSkeleton extends StatelessWidget {
  const MetricCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7E5E4).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonLoader(width: 40, height: 8),
              SkeletonLoader(width: 20, height: 8),
            ],
          ),
          SizedBox(height: 20),
          SkeletonLoader(width: 80, height: 32),
        ],
      ),
    );
  }
}
