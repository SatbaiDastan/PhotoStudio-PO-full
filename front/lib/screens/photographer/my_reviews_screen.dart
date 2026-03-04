import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/public_feedback_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/review_provider.dart';
import '../../services/gallery_service.dart';
import '../../widgets/rating_widget.dart';

class PhotographerReviewsScreen extends StatefulWidget {
  const PhotographerReviewsScreen({super.key});

  @override
  State<PhotographerReviewsScreen> createState() =>
      _PhotographerReviewsScreenState();
}

class _PhotographerReviewsScreenState extends State<PhotographerReviewsScreen>
    with SingleTickerProviderStateMixin {
  final GalleryService _galleryService = GalleryService();
  late TabController _tabController;
  List<PublicFeedbackModel> _publicFeedback = [];
  bool _publicLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    await Future.wait([_loadReviews(), _loadPublicFeedback()]);
  }

  Future<void> _loadReviews() async {
    final authProvider = context.read<AuthProvider>();
    final reviewProvider = context.read<ReviewProvider>();
    await reviewProvider.fetchReviews(photographerId: authProvider.user?.id);
  }

  Future<void> _loadPublicFeedback() async {
    final data = await _galleryService.getPhotographerPublicFeedback();
    if (!mounted) return;
    setState(() {
      _publicFeedback = data;
      _publicLoading = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои отзывы'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'По заказам'),
            Tab(text: 'Из галерей'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderReviewsTab(),
          _buildPublicFeedbackTab(),
        ],
      ),
    );
  }

  Widget _buildOrderReviewsTab() {
    return Consumer<ReviewProvider>(
      builder: (context, reviewProvider, child) {
        if (reviewProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (reviewProvider.reviews.isEmpty) {
          return _empty('У вас пока нет отзывов по заказам');
        }

        final reviews = reviewProvider.reviews;
        final avgRating = reviews.map((r) => r.rating).reduce((a, b) => a + b) /
            reviews.length;

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.blue.shade50,
              child: Column(
                children: [
                  const Text('Средний рейтинг',
                      style: TextStyle(fontSize: 15, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 34),
                      const SizedBox(width: 8),
                      Text(avgRating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 36, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Всего отзывов: ${reviews.length}',
                      style: TextStyle(color: Colors.grey.shade700)),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadReviews,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RatingWidget(rating: review.rating),
                                Text(
                                  'Заказ: ${review.orderId.substring(review.orderId.length - 6)}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                            if (review.comment != null &&
                                review.comment!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(review.comment!,
                                  style: const TextStyle(fontSize: 14)),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPublicFeedbackTab() {
    if (_publicLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_publicFeedback.isEmpty) {
      return _empty('Пока нет отзывов из shared gallery');
    }

    return RefreshIndicator(
      onRefresh: _loadPublicFeedback,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _publicFeedback.length,
        itemBuilder: (context, index) {
          final f = _publicFeedback[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          f.galleryTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        DateFormat('dd.MM.yyyy HH:mm').format(f.createdAt),
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (f.clientName.isNotEmpty)
                    Text('От: ${f.clientName}',
                        style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Text(f.message),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _empty(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.rate_review_outlined,
              size: 76, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
