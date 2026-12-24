
import 'package:flutter_test/flutter_test.dart';
import 'package:uts/models/food_item.dart';

void main() {
  group('FoodItem Model Test', () {
    test('Data makanan berhasil disimpan dan dibaca kembali', () {
      final makanan = FoodItem(
        id: 1,
        nama: 'Nasi Kotak Ayam',
        deskripsi: 'Nasi dan ayam goreng',
        lokasi: 'Pontianak Kota',
        kategori: 'Makanan Berat',
        emoji: '🍱',
        batasWaktu: 'Hari ini, 18.00',
        porsi: 5,
        status: 'Tersedia',
        pemilikId: 'pengguna_lokal',
        nomorTelepon: '081234567890',
      );

      final dataMap = makanan.toMap();
      final hasil = FoodItem.fromMap(dataMap);

      expect(hasil.id, 1);
      expect(hasil.nama, 'Nasi Kotak Ayam');
      expect(hasil.lokasi, 'Pontianak Kota');
      expect(hasil.porsi, 5);
      expect(hasil.nomorTelepon, '081234567890');
      expect(hasil.pemilikId, 'pengguna_lokal');
      expect(hasil.status, 'Tersedia');
    });

    test('Nomor telepon default kosong', () {
      final makanan = FoodItem(
        id: 2,
        nama: 'Roti Cokelat',
        deskripsi: 'Roti masih segar',
        lokasi: 'Pontianak Selatan',
        kategori: 'Roti',
        emoji: '🍞',
        batasWaktu: 'Hari ini, 20.00',
        porsi: 8,
      );

      expect(makanan.nomorTelepon, '');
    });
  });
}
