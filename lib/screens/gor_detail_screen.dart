import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/gor/domain/gor_entity.dart';
import '../features/gor/presentation/gor_providers.dart';
import 'booking_screen.dart';

class GorDetailScreen extends ConsumerWidget {
  const GorDetailScreen({super.key, required this.gor});

  final GorEntity gor;

  Future<void> _toggleFavorite(WidgetRef ref) async {
    final user = ref.read(authControllerProvider).asData?.value;
    if (user == null) return;
    await ref.read(favoriteRepositoryProvider).toggle(
          userId: user.id,
          gorId: gor.id,
        );
    ref.invalidate(favoriteIdsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteIdsProvider);
    final favoriteIds = favorites.asData?.value ?? const <int>{};
    final isFavorite = favoriteIds.contains(gor.id);
    final images = gor.images.isEmpty ? [gor.coverImageUrl] : gor.images;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView(
                    children: [
                      for (final image in images)
                        Image.network(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, error, stackTrace) =>
                              const ColoredBox(
                            color: AppColors.primary,
                            child: Center(
                              child: Icon(
                                Icons.sports,
                                size: 72,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Positioned(
                    right: 16,
                    top: 52,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        onPressed: () => _toggleFavorite(ref),
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gor.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(child: Text(gor.address)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Card(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.payments_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Harga Sewa'),
                              Text(
                                '${AppFormatters.rupiah(gor.pricePerHour)} / jam',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Tentang GOR',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(gor.description),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Fasilitas',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final facility in gor.facilities)
                        Chip(
                          avatar: const Icon(
                            Icons.check_circle,
                            color: AppColors.success,
                          ),
                          label: Text(facility),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => BookingScreen(gor: gor),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('BOOKING SEKARANG'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
