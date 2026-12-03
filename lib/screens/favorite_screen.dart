import 'dart:ui';

import 'package:flutter/material.dart';
import '../models/gor_model.dart';
import 'gor_detail_screen.dart';

enum _SortOption { none, nameAsc, priceLow, priceHigh }

class FavoriteScreen extends StatefulWidget {
  final List<Gor> favoriteGor;

  /// Opsional: dipanggil saat GOR dihapus dari favorit,
  /// supaya state di halaman induk ikut diperbarui.
  final void Function(Gor gor)? onRemove;

  /// Opsional: dipanggil saat penghapusan dibatalkan (Undo).
  final void Function(Gor gor)? onRestore;

  const FavoriteScreen({
    super.key,
    required this.favoriteGor,
    this.onRemove,
    this.onRestore,
  });

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  late List<Gor> _items;
  String _query = '';
  _SortOption _sort = _SortOption.none;

  @override
  void initState() {
    super.initState();
    _items = List<Gor>.from(widget.favoriteGor);
  }

  // ---------- Helper ----------

  num _priceValue(Gor gor) => num.tryParse(gor.price.toString()) ?? 0;

  String _formatPrice(Gor gor) {
    final value = num.tryParse(gor.price.toString());
    if (value == null) return gor.price.toString();
    final text = value.round().toString();
    final formatted = text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp $formatted';
  }

  List<Gor> get _visibleItems {
    var list = _items
        .where((g) => g.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    switch (_sort) {
      case _SortOption.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case _SortOption.priceLow:
        list.sort((a, b) => _priceValue(a).compareTo(_priceValue(b)));
        break;
      case _SortOption.priceHigh:
        list.sort((a, b) => _priceValue(b).compareTo(_priceValue(a)));
        break;
      case _SortOption.none:
        break;
    }
    return list;
  }

  // ---------- Aksi ----------

  void _remove(Gor gor) {
    final index = _items.indexOf(gor);
    if (index < 0) return;

    setState(() => _items.removeAt(index));
    widget.onRemove?.call(gor);

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text('${gor.name} dihapus dari favorit'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Batalkan',
            onPressed: () {
              setState(() {
                _items.insert(index.clamp(0, _items.length), gor);
              });
              widget.onRestore?.call(gor);
            },
          ),
        ),
      );
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua favorit?'),
        content: const Text(
          'Semua GOR akan dihapus dari daftar favorit Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF914FD6),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final removed = List<Gor>.from(_items);
      setState(() => _items.clear());
      for (final gor in removed) {
        widget.onRemove?.call(gor);
      }
    }
  }

  void _openDetail(Gor gor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GorDetailScreen(gor: gor),
      ),
    );
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final visible = _visibleItems;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff9251d7),
        foregroundColor: Colors.white,
        title: const Text('Favorit Saya'),
        actions: [
          PopupMenuButton<_SortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Urutkan',
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _SortOption.none,
                child: Text('Default'),
              ),
              PopupMenuItem(
                value: _SortOption.nameAsc,
                child: Text('Nama (A-Z)'),
              ),
              PopupMenuItem(
                value: _SortOption.priceLow,
                child: Text('Harga termurah'),
              ),
              PopupMenuItem(
                value: _SortOption.priceHigh,
                child: Text('Harga termahal'),
              ),
            ],
          ),
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Hapus semua',
              onPressed: _clearAll,
            ),
        ],
      ),
      body: _items.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                _buildHeader(visible.length),
                Expanded(
                  child: visible.isEmpty
                      ? _buildNoResult()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: visible.length,
                          itemBuilder: (context, index) =>
                              _buildItem(visible[index]),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader(int shown) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Cari GOR favorit...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.favorite, color: Color(0xffea0d0d), size: 18),
              const SizedBox(width: 6),
              Text(
                '$shown GOR favorite',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'Geser kartu untuk menghapus',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItem(Gor gor) {
    return Dismissible(
      key: ObjectKey(gor),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _remove(gor),
      background: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openDetail(gor),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Image.network(
                      gor.image,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gor.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_formatPrice(gor)} / jam',
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus dari favorit',
                    icon: Icon(Icons.favorite, color: Colors.red),
                    onPressed: () => _remove(gor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 64,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Belum ada GOR favorit',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Tekan ikon hati pada GOR yang kamu suka agar muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Jelajahi GOR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xff9251d7),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResult() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'GOR tidak ditemukan',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
