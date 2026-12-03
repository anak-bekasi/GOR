import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

abstract final class DatabaseSeeder {
  static const _gorNames = <Map<String, Object>>[
    {
      'name': 'GOR Sport Center',
      'sport_category': 'Basket',
      'address': 'Karawang Barat',
      'description':
          'GOR olahraga dengan fasilitas lengkap dan cocok untuk bermain basket maupun olahraga lainnya.',
      'price': 80000,
      'rating': 4.8,
      'image':
          'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Futsal Karawang',
      'sport_category': 'Futsal',
      'address': 'Telukjambe',
      'description':
          'Lapangan futsal nyaman dengan ukuran standar dan fasilitas lengkap.',
      'price': 100000,
      'rating': 4.7,
      'image':
          'https://images.unsplash.com/photo-1553778263-73a83bab9b0c?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Victory',
      'sport_category': 'Basket',
      'address': 'Karawang Timur',
      'description':
          'GOR dengan suasana nyaman dan harga terjangkau untuk kegiatan olahraga bersama teman.',
      'price': 75000,
      'rating': 4.5,
      'image':
          'https://images.unsplash.com/photo-1519861531473-9200262188bf?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Champion',
      'sport_category': 'Futsal',
      'address': 'Cikampek',
      'description':
          'GOR modern dengan lapangan berkualitas dan fasilitas pendukung.',
      'price': 90000,
      'rating': 4.6,
      'image':
          'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Bintang Badminton',
      'sport_category': 'Badminton',
      'address': 'Adiarsa',
      'description':
          'Lapangan badminton dengan lantai berkualitas dan pencahayaan baik.',
      'price': 70000,
      'rating': 4.4,
      'image':
          'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Sejahtera',
      'sport_category': 'Badminton',
      'address': 'Rengasdengklok',
      'description':
          'Arena badminton keluarga dengan ruang tunggu dan parkir luas.',
      'price': 65000,
      'rating': 4.3,
      'image':
          'https://images.unsplash.com/photo-1613918431703-aa50889e3be9?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Prima Arena',
      'sport_category': 'Futsal',
      'address': 'Karawang Selatan',
      'description':
          'Lapangan futsal indoor dengan lantai sintetik dan ruang ganti.',
      'price': 120000,
      'rating': 4.9,
      'image':
          'https://images.unsplash.com/photo-1526232761682-d26e03ac148e?auto=format&fit=crop&w=900&q=80',
    },
    {
      'name': 'GOR Mandala Sport',
      'sport_category': 'Basket',
      'address': 'Purwasari',
      'description':
          'GOR serbaguna untuk basket, latihan komunitas, dan turnamen kecil.',
      'price': 85000,
      'rating': 4.6,
      'image':
          'https://images.unsplash.com/photo-1504450758481-7338eba7524a?auto=format&fit=crop&w=900&q=80',
    },
  ];

  static Future<void> seed(Transaction txn) async {
    for (final gor in _gorNames) {
      final gorId = await txn.insert('gors', {
        'name': gor['name'],
        'sport_category': gor['sport_category'],
        'address': gor['address'],
        'description': gor['description'],
        'price_per_hour': gor['price'],
        'open_hour': 8,
        'close_hour': 22,
        'rating': gor['rating'],
        'cover_image_url': gor['image'],
        'created_at': DateTime.now().toIso8601String(),
      });

      await txn.insert('gor_images', {
        'gor_id': gorId,
        'image_url': gor['image'],
      });

      for (final facility in const [
        'Lapangan',
        'Parkir',
        'Toilet',
        'Ruang Ganti',
      ]) {
        await txn.insert('gor_facilities', {
          'gor_id': gorId,
          'name': facility,
        });
      }
    }

    await _insertUser(
      txn,
      name: 'Administrator',
      email: 'admin@gorbooking.id',
      phone: '081234567890',
      password: 'Admin123!',
      role: 'admin',
    );
    await _insertUser(
      txn,
      name: 'Fachry',
      email: 'user@gorbooking.id',
      phone: '081234567891',
      password: 'User123!',
      role: 'user',
    );
  }

  static Future<void> _insertUser(
    Transaction txn, {
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final salt = '${email}_${DateTime.now().microsecondsSinceEpoch}';
    final bytes = sha256.convert('$salt$password'.codeUnits).bytes;
    final passwordHash =
        bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

    await txn.insert('users', {
      'name': name,
      'email': email,
      'phone': phone,
      'password_hash': passwordHash,
      'salt': salt,
      'role': role,
      'avatar_path': null,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
