import 'package:flutter/material.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  // Data dummy, nanti bisa diganti dari database / API
  static const List<Map<String, String>> _bookings = [
    {
      'title': 'Lapangan Futsal A',
      'date': '12 Okt 2026, 19:00 - 20:00',
      'status': 'Selesai',
    },
    {
      'title': 'Lapangan Badminton 2',
      'date': '15 Okt 2026, 16:00 - 17:00',
      'status': 'Akan Datang',
    },
    {
      'title': 'Lapangan Basket',
      'date': '02 Okt 2026, 08:00 - 10:00',
      'status': 'Dibatalkan',
    },
  ];

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green;
      case 'Akan Datang':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff9251d7),
        foregroundColor: Colors.white,
        title: const Text('Riwayat Booking'),
      ),
      body: _bookings.isEmpty
          ? const Center(child: Text('Belum ada riwayat booking'))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = _bookings[index];
                final color = _statusColor(item['status']!);

                return Card(
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Icon(Icons.event, color: Colors.white),
                    ),
                    title: Text(
                      item['title']!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(item['date']!),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item['status']!,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: () {},
                  ),
                );
              },
            ),
    );
  }
}
