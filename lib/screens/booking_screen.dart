import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/booking/domain/booking_entity.dart';
import '../features/booking/domain/booking_exception.dart';
import '../features/booking/domain/booking_rules.dart';
import '../features/booking/presentation/booking_providers.dart';
import '../features/gor/domain/gor_entity.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({
    super.key,
    required this.gor,
    this.booking,
  });

  final GorEntity gor;
  final BookingEntity? booking;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  late DateTime _selectedDate;
  late int _selectedHour;
  late int _duration;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.booking?.bookingDate ?? DateTime.now();
    _selectedHour = widget.booking?.startHour ?? widget.gor.openHour;
    _duration = widget.booking?.durationHours ?? 1;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(DateTime.now())
          ? DateTime.now()
          : _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  bool _isOccupied(List<BookingEntity> bookings, int hour) {
    if (hour + _duration > widget.gor.closeHour) return true;
    if (widget.booking != null &&
        bookings.any((item) => item.id == widget.booking!.id)) {
      return false;
    }
    return bookings.any(
      (item) => BookingRules.overlaps(
        existingStart: item.startHour,
        existingDuration: item.durationHours,
        requestedStart: hour,
        requestedDuration: _duration,
      ),
    );
  }

  Future<void> _confirm() async {
    final user = ref.read(authControllerProvider).asData?.value;
    if (user == null) return;
    if (_selectedHour + _duration > widget.gor.closeHour) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Waktu booking melebihi jam tutup GOR')),
      );
      return;
    }

    final occupied = await ref.read(
      occupiedSlotsProvider(
        OccupiedSlotFilter(widget.gor.id, _selectedDate),
      ).future,
    );
    if (occupied.any((item) {
      if (widget.booking != null && item.id == widget.booking!.id) return false;
      return BookingRules.overlaps(
        existingStart: item.startHour,
        existingDuration: item.durationHours,
        requestedStart: _selectedHour,
        requestedDuration: _duration,
      );
    })) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Slot waktu bentrok dengan booking lain'),
        ),
      );
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Booking'),
        content: Text(
          '${widget.gor.name}\n'
          '${AppFormatters.date(_selectedDate)}\n'
          '$_selectedHour:00 - ${_selectedHour + _duration}:00\n'
          'Durasi $_duration jam\n'
          'Total ${AppFormatters.rupiah(widget.gor.pricePerHour * _duration)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      if (widget.booking == null) {
        await ref.read(bookingRepositoryProvider).create(
              userId: user.id,
              gorId: widget.gor.id,
              date: _selectedDate,
              startHour: _selectedHour,
              durationHours: _duration,
              pricePerHour: widget.gor.pricePerHour,
            );
      } else {
        await ref.read(bookingRepositoryProvider).reschedule(
              bookingId: widget.booking!.id,
              gorId: widget.gor.id,
              date: _selectedDate,
              startHour: _selectedHour,
              durationHours: _duration,
              pricePerHour: widget.gor.pricePerHour,
            );
      }
      ref.invalidate(bookingHistoryProvider);
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Booking Berhasil'),
            content: Text(
              widget.booking == null
                  ? 'Booking ${widget.gor.name} telah dibuat.'
                  : 'Jadwal booking berhasil diubah.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        if (mounted) Navigator.pop(context);
      }
    } on BookingException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking gagal: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final occupied = ref.watch(
      occupiedSlotsProvider(
        OccupiedSlotFilter(widget.gor.id, _selectedDate),
      ),
    );
    final occupiedBookings = occupied.asData?.value ?? const <BookingEntity>[];
    final total = widget.gor.pricePerHour * _duration;

    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.booking == null ? 'Booking GOR' : 'Reschedule Booking'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            widget.gor.name,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(widget.gor.address),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Pilih Tanggal',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _selectDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(AppFormatters.date(_selectedDate)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Pilih Jam',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var hour = widget.gor.openHour;
                  hour < widget.gor.closeHour;
                  hour++)
                ChoiceChip(
                  label: Text('$hour:00'),
                  selected: _selectedHour == hour,
                  onSelected: _isOccupied(occupiedBookings, hour)
                      ? null
                      : (_) => setState(() => _selectedHour = hour),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<int>(
            initialValue: _duration,
            decoration: const InputDecoration(labelText: 'Durasi'),
            items: [
              for (var duration = 1; duration <= 4; duration++)
                DropdownMenuItem(
                  value: duration,
                  child: Text('$duration Jam'),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _duration = value);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: AppColors.primary.withValues(alpha: 0.10),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                      'Waktu: $_selectedHour:00 - ${_selectedHour + _duration}:00'),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Harga',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        AppFormatters.rupiah(total),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: occupied.isLoading ? null : _confirm,
            child: Text(
              widget.booking == null
                  ? 'KONFIRMASI BOOKING'
                  : 'SIMPAN PERUBAHAN',
            ),
          ),
        ],
      ),
    );
  }
}
