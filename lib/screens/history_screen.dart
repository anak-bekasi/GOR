import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_skeleton.dart';
import '../core/widgets/status_chip.dart';
import '../features/booking/domain/booking_entity.dart';
import '../features/booking/presentation/booking_providers.dart';
import '../features/gor/presentation/gor_providers.dart';
import 'booking_screen.dart';

class BookingHistoryScreen extends ConsumerStatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  ConsumerState<BookingHistoryScreen> createState() =>
      _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends ConsumerState<BookingHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cancel(BookingEntity booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Booking?'),
        content:
            const Text('Slot booking akan dibatalkan dan tersedia kembali.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(bookingRepositoryProvider).cancel(booking.id);
    ref.invalidate(bookingHistoryProvider);
  }

  Future<void> _delete(BookingEntity booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Riwayat?'),
        content: const Text('Riwayat booking yang dibatalkan akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(bookingRepositoryProvider).delete(booking.id);
    ref.invalidate(bookingHistoryProvider);
  }

  Future<void> _reschedule(BookingEntity booking) async {
    final gor = await ref.read(gorDetailProvider(booking.gorId).future);
    if (gor == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BookingScreen(gor: gor, booking: booking),
      ),
    );
  }

  List<BookingEntity> _filter(
    List<BookingEntity> bookings,
    int tabIndex,
  ) {
    if (tabIndex == 0) {
      return bookings.where((item) => item.isUpcoming).toList();
    }
    if (tabIndex == 1) {
      return bookings.where((item) => item.isCompleted).toList();
    }
    return bookings.where((item) => item.status == 'cancelled').toList();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(bookingHistoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Booking'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Akan Datang'),
            Tab(text: 'Selesai'),
            Tab(text: 'Dibatalkan'),
          ],
        ),
      ),
      body: bookings.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: LoadingSkeleton(),
        ),
        error: (error, stackTrace) => ErrorView(
          message: 'Riwayat gagal dimuat: $error',
          onRetry: () => ref.invalidate(bookingHistoryProvider),
        ),
        data: (items) => TabBarView(
          controller: _tabController,
          children: [
            _BookingList(
              items: _filter(items, 0),
              emptyMessage: 'Belum ada booking yang akan datang.',
              onCancel: _cancel,
              onReschedule: _reschedule,
              onDelete: null,
            ),
            _BookingList(
              items: _filter(items, 1),
              emptyMessage: 'Belum ada booking selesai.',
              onCancel: null,
              onReschedule: null,
              onDelete: null,
            ),
            _BookingList(
              items: _filter(items, 2),
              emptyMessage: 'Belum ada booking dibatalkan.',
              onCancel: null,
              onReschedule: null,
              onDelete: _delete,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.items,
    required this.emptyMessage,
    required this.onCancel,
    required this.onReschedule,
    required this.onDelete,
  });

  final List<BookingEntity> items;
  final String emptyMessage;
  final Future<void> Function(BookingEntity)? onCancel;
  final Future<void> Function(BookingEntity)? onReschedule;
  final Future<void> Function(BookingEntity)? onDelete;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyState(
        message: emptyMessage,
        icon: Icons.event_busy_outlined,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final booking = items[index];
        final status = booking.status == 'cancelled'
            ? 'cancelled'
            : booking.isCompleted
                ? 'completed'
                : 'active';
        final statusLabel = status == 'cancelled'
            ? 'Dibatalkan'
            : status == 'completed'
                ? 'Selesai'
                : 'Akan Datang';
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        booking.gorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    StatusChip(label: statusLabel, status: status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(AppFormatters.date(booking.bookingDate)),
                Text(
                  '${booking.startHour}:00 - ${booking.endHour}:00 '
                  '(${booking.durationHours} jam)',
                ),
                Text(AppFormatters.rupiah(booking.totalPrice)),
                if (onReschedule != null ||
                    onCancel != null ||
                    onDelete != null)
                  const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    if (onReschedule != null)
                      OutlinedButton(
                        onPressed: () => onReschedule!(booking),
                        child: const Text('Reschedule'),
                      ),
                    if (onCancel != null)
                      TextButton(
                        onPressed: () => onCancel!(booking),
                        child: const Text('Batalkan'),
                      ),
                    if (onDelete != null)
                      TextButton(
                        onPressed: () => onDelete!(booking),
                        child: const Text('Hapus'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
