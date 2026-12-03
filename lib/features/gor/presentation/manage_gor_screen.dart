import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../domain/gor_entity.dart';
import 'gor_providers.dart';

class ManageGorScreen extends ConsumerWidget {
  const ManageGorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gors = ref.watch(gorListProvider(const GorFilter(sort: 'name')));
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola GOR')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const GorFormScreen(),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah GOR'),
      ),
      body: gors.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: LoadingSkeleton(),
        ),
        error: (error, stackTrace) => ErrorView(
          message: 'Data GOR gagal dimuat: $error',
          onRetry: () => ref.invalidate(gorListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(message: 'Belum ada data GOR.');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              96,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final gor = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    child: Text(gor.sportCategory.characters.first),
                  ),
                  title: Text(
                    gor.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${gor.address}\n'
                    '${AppFormatters.rupiah(gor.pricePerHour)} / jam',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'edit') {
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => GorFormScreen(gor: gor),
                          ),
                        );
                        ref.invalidate(gorListProvider);
                      } else {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Hapus GOR?'),
                            content: Text(
                              '${gor.name} akan dihapus beserta data galeri '
                              'dan fasilitasnya.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Batal'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await ref
                              .read(gorRepositoryProvider)
                              .deleteGor(gor.id);
                          ref.invalidate(gorListProvider);
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class GorFormScreen extends ConsumerStatefulWidget {
  const GorFormScreen({super.key, this.gor});

  final GorEntity? gor;

  @override
  ConsumerState<GorFormScreen> createState() => _GorFormScreenState();
}

class _GorFormScreenState extends ConsumerState<GorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _coverController = TextEditingController();
  final _imagesController = TextEditingController();
  final _facilitiesController = TextEditingController();
  String _category = 'Futsal';
  int _openHour = 8;
  int _closeHour = 22;
  double _rating = 4.5;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final gor = widget.gor;
    if (gor != null) {
      _nameController.text = gor.name;
      _addressController.text = gor.address;
      _descriptionController.text = gor.description;
      _priceController.text = gor.pricePerHour.toString();
      _coverController.text = gor.coverImageUrl;
      _category = gor.sportCategory;
      _openHour = gor.openHour;
      _closeHour = gor.closeHour;
      _rating = gor.rating;
      _imagesController.text = gor.images.join('\n');
      _facilitiesController.text = gor.facilities.join(', ');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _coverController.dispose();
    _imagesController.dispose();
    _facilitiesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_closeHour <= _openHour) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jam tutup harus setelah jam buka')),
      );
      return;
    }

    setState(() => _submitting = true);
    final images = _imagesController.text
        .split(RegExp(r'[,\n]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    if (_coverController.text.trim().isNotEmpty &&
        !images.contains(_coverController.text.trim())) {
      images.insert(0, _coverController.text.trim());
    }
    final facilities = _facilitiesController.text
        .split(RegExp(r'[,\n]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    try {
      final repository = ref.read(gorRepositoryProvider);
      final arguments = (
        name: _nameController.text.trim(),
        category: _category,
        address: _addressController.text.trim(),
        description: _descriptionController.text.trim(),
        price: int.parse(_priceController.text),
        openHour: _openHour,
        closeHour: _closeHour,
        rating: _rating,
        cover: _coverController.text.trim(),
        images: images,
        facilities: facilities,
      );
      if (widget.gor == null) {
        await repository.createGor(
          name: arguments.name,
          sportCategory: arguments.category,
          address: arguments.address,
          description: arguments.description,
          pricePerHour: arguments.price,
          openHour: arguments.openHour,
          closeHour: arguments.closeHour,
          rating: arguments.rating,
          coverImageUrl: arguments.cover,
          images: arguments.images,
          facilities: arguments.facilities,
        );
      } else {
        await repository.updateGor(
          id: widget.gor!.id,
          name: arguments.name,
          sportCategory: arguments.category,
          address: arguments.address,
          description: arguments.description,
          pricePerHour: arguments.price,
          openHour: arguments.openHour,
          closeHour: arguments.closeHour,
          rating: arguments.rating,
          coverImageUrl: arguments.cover,
          images: arguments.images,
          facilities: arguments.facilities,
        );
      }
      ref.invalidate(gorListProvider);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan GOR: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.gor != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit GOR' : 'Tambah GOR')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama GOR'),
              validator: (value) => Validators.required(value, 'Nama GOR'),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: const [
                DropdownMenuItem(value: 'Futsal', child: Text('Futsal')),
                DropdownMenuItem(value: 'Basket', child: Text('Basket')),
                DropdownMenuItem(value: 'Badminton', child: Text('Badminton')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Alamat'),
              validator: (value) => Validators.required(value, 'Alamat'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
              validator: (value) => Validators.required(value, 'Deskripsi'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Harga per Jam (Rp)'),
              validator: (value) {
                final price = int.tryParse(value ?? '');
                return price == null || price <= 0
                    ? 'Harga harus berupa angka lebih dari nol'
                    : null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _coverController,
              decoration: const InputDecoration(labelText: 'URL Gambar Sampul'),
              validator: (value) =>
                  Validators.required(value, 'URL gambar sampul'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _imagesController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'URL Galeri (pisahkan baris)',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _facilitiesController,
              decoration: const InputDecoration(
                labelText: 'Fasilitas (pisahkan koma)',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              initialValue: _openHour,
              decoration: const InputDecoration(labelText: 'Jam Buka'),
              items: [
                for (var hour = 6; hour <= 20; hour++)
                  DropdownMenuItem(value: hour, child: Text('$hour:00')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _openHour = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              initialValue: _closeHour,
              decoration: const InputDecoration(labelText: 'Jam Tutup'),
              items: [
                for (var hour = 7; hour <= 23; hour++)
                  DropdownMenuItem(value: hour, child: Text('$hour:00')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _closeHour = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Rating: ${_rating.toStringAsFixed(1)}'),
            Slider(
              value: _rating,
              min: 1,
              max: 5,
              divisions: 40,
              label: _rating.toStringAsFixed(1),
              onChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: _submitting ? null : _save,
              child: Text(isEdit ? 'SIMPAN PERUBAHAN' : 'TAMBAH GOR'),
            ),
          ],
        ),
      ),
    );
  }
}
