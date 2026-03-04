import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: theme.colorScheme.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.background,
                      theme.colorScheme.outline.withOpacity(0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.translate('welcome_back'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        letterSpacing: 2,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.name ?? 'Administrative',
                      style: theme.textTheme.displayMedium,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/admin-profile'),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onBackground.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_outline_rounded, size: 22),
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatSection(context, l10n),
                  const SizedBox(height: 48),

                  // News Slider Section
                  _buildSectionHeader(context, l10n.translate('news_industry')),
                  const SizedBox(height: 16),
                  _buildNewsSlider(context),
                  const SizedBox(height: 48),

                  _buildSectionHeader(context, l10n.translate('management')),
                  const SizedBox(height: 24),
                  _buildQuickActions(context, l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title.toUpperCase(),
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.secondary.withOpacity(0.5),
        fontSize: 10,
        letterSpacing: 3,
      ),
    );
  }

  Widget _buildNewsSlider(BuildContext context) {
    final news = [
      {
        'title': 'New Lens Tech 2026',
        'image':
            'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?q=80&w=500'
      },
      {
        'title': 'Color Grading Mastery',
        'image':
            'https://images.unsplash.com/photo-1452784444945-3f422708bc34?q=80&w=500'
      },
      {
        'title': 'Golden Hour Tips',
        'image':
            'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=500'
      },
    ];

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: news.length,
        itemBuilder: (context, index) {
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              image: DecorationImage(
                image: NetworkImage(news[index]['image']!),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.3), BlendMode.darken),
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  news[index]['title']!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _buildMiniStat(
                    context, l10n.translate('total_rev'), '1.2M ₸', '+12%')),
            const SizedBox(width: 16),
            Expanded(
                child: _buildMiniStat(
                    context, l10n.translate('orders'), '142', '+5%')),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniStat(
      BuildContext context, String title, String value, String growth) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 8,
                    color: theme.colorScheme.secondary,
                    letterSpacing: 1),
              ),
              Text(
                growth,
                style: const TextStyle(
                    color: Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value,
              style: theme.textTheme.headlineLarge
                  ?.copyWith(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        _buildActionTile(
          context,
          l10n.translate('orders'),
          l10n.translate('manage_orders_desc'),
          Icons.auto_stories_outlined,
          () => Navigator.pushNamed(context, '/admin/orders'),
        ),
        _buildActionTile(
          context,
          l10n.translate('services'),
          l10n.translate('manage_services_desc'),
          Icons.grain_rounded,
          () => Navigator.pushNamed(context, '/admin/services'),
        ),
        _buildActionTile(
          context,
          l10n.translate('users'),
          l10n.translate('manage_users_desc'),
          Icons.unfold_more_rounded,
          () => Navigator.pushNamed(context, '/admin/users'),
        ),
        _buildActionTile(
          context,
          l10n.translate('reports'),
          l10n.translate('manage_reports_desc'),
          Icons.analytics_outlined,
          () => Navigator.pushNamed(context, '/admin/reports'),
        ),
        _buildActionTile(
          context,
          'Отзывы',
          'Отзывы клиентов по заказам и галереям',
          Icons.rate_review_outlined,
          () => Navigator.pushNamed(context, '/admin/reviews'),
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border:
                Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    Text(subtitle,
                        style:
                            theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
