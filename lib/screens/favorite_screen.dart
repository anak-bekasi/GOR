import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_skeleton.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/gor/presentation/gor_providers.dart';
import 'gor_detail_screen.dart';

class FavoriteScreen extends ConsumerStatefulWidget {
  const FavoriteScreen({super.key});

  @override
  ConsumerState<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends ConsumerState<FavoriteScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoriteIdsProvider);
    final gors = ref.watch(
      gorListProvider(
        const GorFilter(sort: 'name'),
      ),
    );

    return favorites.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: LoadingSkeleton(),
      ),
      error: (error, stackTrace) => ErrorView(
        message: 'Favorit gagal dimuat: $error',
        onRetry: () => ref.invalidate(favoriteIdsProvider),
      ),
      data: (favoriteIds) => gors.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: LoadingSkeleton(),
        ),
        error: (error, stackTrace) => ErrorView(
          message: 'GOR favorit gagal dimuat: $error',
          onRetry: () => ref.invalidate(gorListProvider),
        ),
        data: (allGors) {
          final items = allGors
              .where((gor) => favoriteIds.contains(gor.id))
              .where(
                (gor) => gor.name.toLowerCase().contains(_query.toLowerCase()),
              )
              .toList();

          if (items.isEmpty) {
            return const EmptyState(
              message: 'Belum ada GOR favorit.',
              icon: Icons.favorite_border,
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'Cari GOR favorit...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final gor = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(AppSpacing.sm),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: SizedBox(
                            width: 88,
                            height: 88,
                            child: Image.network(
                              gor.coverImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, error, stackTrace) =>
                                  const ColoredBox(
                                color: AppColors.primary,
                                child: Icon(
                                  Icons.sports,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          gor.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${AppFormatters.rupiah(gor.pricePerHour)} / jam',
                        ),
                        trailing: IconButton(
                          tooltip: 'Hapus dari favorit',
                          onPressed: () async {
                            final user =
                                ref.read(authControllerProvider).asData?.value;
                            if (user == null) return;
                            await ref
                                .read(favoriteRepositoryProvider)
                                .toggle(userId: user.id, gorId: gor.id);
                            ref.invalidate(favoriteIdsProvider);
                          },
                          icon: const Icon(
                            Icons.favorite,
                            color: AppColors.danger,
                          ),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => GorDetailScreen(gor: gor),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
