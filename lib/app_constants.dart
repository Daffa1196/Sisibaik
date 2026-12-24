import 'package:flutter/material.dart';
import 'models/food_item.dart';

// WARNA APLIKASI
const Color hijau = Color(0xFF24834B);
const Color hijauMuda = Color(0xFFDDF0D7);
const Color cream = Color(0xFFFFF8E9);

// DATA AWAL
List<FoodItem> dataAwal = [
  FoodItem(
    id: 1,
    nama: 'Nasi Kotak Ayam',
    deskripsi: 'Nasi, ayam goreng, sayur, dan sambal. '
        'Makanan masih layak dikonsumsi.',
    lokasi: 'Pontianak Kota',
    kategori: 'Makanan Berat',
    emoji: '🍱',
    batasWaktu: 'Hari ini, 18.00',
    porsi: 5,
  ),
  FoodItem(
    id: 2,
    nama: 'Roti Cokelat',
    deskripsi: 'Roti cokelat lembut yang masih segar '
        'dan dikemas dengan baik.',
    lokasi: 'Pontianak Selatan',
    kategori: 'Roti',
    emoji: '🍞',
    batasWaktu: 'Hari ini, 20.00',
    porsi: 8,
  ),
  FoodItem(
    id: 3,
    nama: 'Buah Jeruk',
    deskripsi: 'Buah jeruk segar untuk dibagikan '
        'kepada masyarakat.',
    lokasi: 'Pontianak Tenggara',
    kategori: 'Buah',
    emoji: '🍊',
    batasWaktu: 'Besok, 10.00',
    porsi: 10,
  ),
  FoodItem(
    id: 4,
    nama: 'Nasi Goreng',
    deskripsi: 'Nasi goreng rumahan yang masih '
        'layak dikonsumsi.',
    lokasi: 'Pontianak Barat',
    kategori: 'Makanan Berat',
    emoji: '🍛',
    batasWaktu: 'Hari ini, 19.00',
    porsi: 3,
  ),
];
