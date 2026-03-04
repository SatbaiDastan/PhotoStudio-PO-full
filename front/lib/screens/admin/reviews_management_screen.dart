import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/public_feedback_model.dart';
import '../../models/review_model.dart';
import '../../providers/review_provider.dart';
import '../../services/gallery_service.dart';
import '../../widgets/rating_widget.dart';

class ReviewsManagementScreen extends StatefulWidget {
  const ReviewsManagementScreen({super.key});

  @override
  State<ReviewsManagementScreen> createState() =>
      _ReviewsManagementScreenState();
}

class _ReviewsManagementScreenState extends State<ReviewsManagementScreen>
    with SingleTickerProviderStateMixin {
  final GalleryService _galleryService = GalleryService();
  late TabController _tabController;
  List<PublicFeedbackModel> _studioFeedback = [];
  bool _studioLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    await Future.wait([
      context.read<ReviewProvider>().fetchReviews(),
      _loadStudioFeedback(),
    ]);
  }

  Future<void> _loadStudioFeedback() async {
    final data = await _galleryService.getAdminPublicFeedback();
    if (!mounted) return;
    setState(() {
      _studioFeedback = data;
      _studioLoading = false;
    });
  }

  Future<void> _deleteReview(Review review) async {
    await context.read<ReviewProvider>().deleteReview(review.id);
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
        title: const Text('Управление отзывами'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Отзывы заказов'),
            Tab(text: 'Отзывы студии'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderReviews(),
          _buildStudioFeedback(),
        ],
      ),
    );
  }

  Widget _buildOrderReviews() {
    return Consumer<ReviewProvider>(
      builder: (context, reviewProvider, child) {
        if (reviewProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (reviewProvider.reviews.isEmpty) {
          return _empty('Отзывов по заказам пока нет');
        }
        return RefreshIndicator(
          onRefresh: () => context.read<ReviewProvider>().fetchReviews(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reviewProvider.reviews.length,
            itemBuilder: (context, index) {
              final review = reviewProvider.reviews[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: RatingWidget(rating: review.rating)),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await _deleteReview(review);
                              if (mounted) setState(() {});
                            },
                          ),
                        ],
                      ),
                      Text('Клиент: ${review.clientId}',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600)),
                      Text('Фотограф: ${review.photographerId}',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600)),
                      if (review.comment?.isNotEmpty == true) ...[
                        const SizedBox(height: 8),
                        Text(review.comment!),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildStudioFeedback() {
    if (_studioLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_studioFeedback.isEmpty) {
      return _empty('Отзывов для студии пока нет');
    }

    return RefreshIndicator(
      onRefresh: _loadStudioFeedback,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _studioFeedback.length,
        itemBuilder: (context, index) {
          final f = _studioFeedback[index];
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
                  const SizedBox(height: 6),
                  Text('Фотограф: ${f.photographerName ?? "Неизвестно"}'),
                  if ((f.photographerEmail ?? '').isNotEmpty)
                    Text('Email: ${f.photographerEmail}',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade700)),
                  if (f.clientName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Клиент: ${f.clientName}',
                        style: TextStyle(color: Colors.grey.shade700)),
                  ],
                  const SizedBox(height: 8),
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
          const Icon(Icons.rate_review, size: 80, color: Colors.grey),
          const SizedBox(height: 10),
          Text(text),
        ],
      ),
    );
  }
}
