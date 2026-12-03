import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_skeleton.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/gor/domain/gor_entity.dart';
import '../features/gor/presentation/gor_providers.dart';
import 'favorite_screen.dart';
import 'gor_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String? _category;
  String _sort = 'newest';
  int _bottomIndex = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() => _query = value);
    });
  }

  GorFilter get _filter =>
      GorFilter(query: _query, category: _category, sort: _sort);

  Future<void> _toggleFavorite(GorEntity gor) async {
    final user = ref.read(authControllerProvider).asData?.value;
    if (user == null) return;
    await ref.read(favoriteRepositoryProvider).toggle(
          userId: user.id,
          gorId: gor.id,
        );
    ref.invalidate(favoriteIdsProvider);
  }

  Widget _buildGorList() {
    final gors = ref.watch(gorListProvider(_filter));
    final favorites = ref.watch(favoriteIdsProvider);

    return gors.when(
      loading: () => ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          LoadingSkeleton(),
          LoadingSkeleton(),
          LoadingSkeleton(),
        ],
      ),
      error: (error, stackTrace) => ErrorView(
        message: 'Daftar GOR gagal dimuat: $error',
        onRetry: () => ref.invalidate(gorListProvider(_filter)),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            message: 'Tidak ada GOR yang ditemukan.',
            icon: Icons.search_off,
          );
        }
        final favoriteIds = favorites.asData?.value ?? const <int>{};
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(gorListProvider(_filter));
            ref.invalidate(favoriteIdsProvider);
            await ref.read(gorListProvider(_filter).future);
          },
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final gor = items[index];
              final isFavorite = favoriteIds.contains(gor.id);
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => GorDetailScreen(gor: gor),
                  ),
                ),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  color: AppColors.primary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            height: 180,
                            width: double.infinity,
                            child: Image.network(
                              gor.coverImageUrl,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                );
                              },
                              errorBuilder: (_, error, stackTrace) =>
                                  const Center(
                                child: Icon(
                                  Icons.sports,
                                  size: 64,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              child: IconButton(
                                tooltip: isFavorite
                                    ? 'Hapus dari favorit'
                                    : 'Tambah ke favorit',
                                onPressed: () => _toggleFavorite(gor),
                                icon: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: AppColors.danger,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gor.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 18,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    gor.address,
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${AppFormatters.rupiah(gor.pricePerHour)} / jam',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildHome() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mau olahraga dimana?',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text('Cari dan booking GOR favorit kamu'),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _searchController,
                onChanged: _onSearch,
                decoration: const InputDecoration(
                  hintText: 'Cari GOR...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Semua'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final category in const [
                      'Futsal',
                      'Basket',
                      'Badminton',
                    ]) ...[
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) => setState(
                          () => _category =
                              _category == category ? null : category,
                        ),
                      ),
                    ],
                    const SizedBox(width: AppSpacing.sm),
                    PopupMenuButton<String>(
                      onSelected: (value) => setState(() => _sort = value),
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'name',
                          child: Text('Nama A-Z'),
                        ),
                        PopupMenuItem(
                          value: 'price_low',
                          child: Text('Harga termurah'),
                        ),
                        PopupMenuItem(
                          value: 'price_high',
                          child: Text('Harga termahal'),
                        ),
                      ],
                      child: const Chip(
                        avatar: Icon(Icons.sort, size: 18),
                        label: Text('Urutkan'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildGorList()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildHome(),
      const FavoriteScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          switch (_bottomIndex) {
            1 => 'Favorit',
            2 => 'Profil',
            _ => 'GOR Booking',
          },
        ),
      ),
      body: IndexedStack(index: _bottomIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndex,
        onDestinationSelected: (index) => setState(() => _bottomIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
