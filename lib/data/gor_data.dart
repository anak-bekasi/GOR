import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/gor_model.dart';

final List<Gor> gorList = [
  Gor(
    id: 1,
    name: 'GOR Sport Center',
    location: 'Karawang Barat',
    image:
        'https://img.inews.id/media/600/files/networks/2025/10/17/6eb42_sport.jpg',
    price: 80000,
    description:
        'GOR olahraga dengan fasilitas lengkap dan cocok untuk bermain basket maupun olahraga lainnya.',
    facilities: [
      'Lapangan Basket',
      'Toilet',
      'Parkir',
      'Lampu Lapangan',
      'Ruang Tunggu',
    ],
  ),
  Gor(
    id: 2,
    name: 'GOR Futsal Karawang',
    location: 'Telukjambe',
    image:
        'https://images.unsplash.com/photo-1553778263-73a83bab9b0c?auto=format&fit=crop&w=900&q=80',
    price: 100000,
    description:
        'Lapangan futsal yang nyaman dengan ukuran lapangan standar dan fasilitas yang lengkap.',
    facilities: [
      'Lapangan Futsal',
      'Toilet',
      'Parkir',
      'Kantin',
      'Ruang Ganti',
    ],
  ),
  Gor(
    id: 3,
    name: 'GOR Victory',
    location: 'Karawang Timur',
    image:
        'https://images.unsplash.com/photo-1519861531473-9200262188bf?auto=format&fit=crop&w=900&q=80',
    price: 75000,
    description:
        'GOR dengan suasana nyaman dan harga terjangkau untuk kegiatan olahraga bersama teman.',
    facilities: [
      'Lapangan Basket',
      'Toilet',
      'Parkir',
      'Mushola',
    ],
  ),
  Gor(
    id: 4,
    name: 'GOR Champion',
    location: 'Cikampek',
    image:
        'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?auto=format&fit=crop&w=900&q=80',
    price: 90000,
    description:
        'GOR modern dengan lapangan berkualitas dan fasilitas pendukung untuk berbagai kegiatan olahraga.',
    facilities: [
      'Lapangan Futsal',
      'Toilet',
      'Parkir',
      'Ruang Ganti',
      'Kantin',
    ],
  ),
];
