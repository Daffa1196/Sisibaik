import 'package:flutter_test/flutter_test.dart';
import 'package:uts/utils/food_validator.dart';

void main() {
  group('Pengujian FoodValidator', () {

    // TEST NAMA MAKANAN
    test('Nama kosong harus ditolak', () {
      expect(
        FoodValidator.validateNama(''),
        'Nama makanan tidak boleh kosong.',
      );
    });

    test('Nama kurang dari 3 karakter harus ditolak', () {
      expect(
        FoodValidator.validateNama('Ay'),
        'Nama makanan minimal 3 karakter.',
      );
    });

    test('Nama valid harus diterima', () {
      expect(
        FoodValidator.validateNama('Nasi Goreng'),
        isNull,
      );
    });

    // TEST DESKRIPSI
    test('Deskripsi kosong harus ditolak', () {
      expect(
        FoodValidator.validateDeskripsi(''),
        'Deskripsi makanan tidak boleh kosong.',
      );
    });

    test('Deskripsi valid harus diterima', () {
      expect(
        FoodValidator.validateDeskripsi(
          'Makanan masih layak dikonsumsi.',
        ),
        isNull,
      );
    });

    // TEST LOKASI
    test('Lokasi kosong harus ditolak', () {
      expect(
        FoodValidator.validateLokasi(''),
        'Lokasi pengambilan tidak boleh kosong.',
      );
    });

    test('Lokasi valid harus diterima', () {
      expect(
        FoodValidator.validateLokasi('Pontianak Kota'),
        isNull,
      );
    });

    // TEST JUMLAH PORSI
    test('Porsi kosong harus ditolak', () {
      expect(
        FoodValidator.validatePorsi(''),
        'Jumlah porsi tidak boleh kosong.',
      );
    });

    test('Porsi bukan angka harus ditolak', () {
      expect(
        FoodValidator.validatePorsi('abc'),
        'Jumlah porsi harus berupa bilangan bulat.',
      );
    });

    test('Porsi desimal harus ditolak', () {
      expect(
        FoodValidator.validatePorsi('2.5'),
        'Jumlah porsi harus berupa bilangan bulat.',
      );
    });

    test('Porsi nol harus ditolak', () {
      expect(
        FoodValidator.validatePorsi('0'),
        'Jumlah porsi harus lebih dari 0.',
      );
    });

    test('Porsi negatif harus ditolak', () {
      expect(
        FoodValidator.validatePorsi('-5'),
        'Jumlah porsi harus lebih dari 0.',
      );
    });

    test('Porsi positif harus diterima', () {
      expect(
        FoodValidator.validatePorsi('10'),
        isNull,
      );
    });

    // TEST BATAS WAKTU
    test('Batas waktu kosong harus ditolak', () {
      expect(
        FoodValidator.validateBatasWaktu(''),
        'Batas waktu pengambilan tidak boleh kosong.',
      );
    });

    test('Batas waktu valid harus diterima', () {
      expect(
        FoodValidator.validateBatasWaktu('Hari ini 18.00'),
        isNull,
      );
    });

    // TEST SELURUH FORM
    test('Seluruh data valid harus diterima', () {
      expect(
        FoodValidator.validateForm(
          nama: 'Nasi Kotak',
          deskripsi: 'Makanan masih layak dikonsumsi.',
          lokasi: 'Pontianak Kota',
          porsi: '10',
          batasWaktu: 'Hari ini 18.00',
        ),
        isNull,
      );
    });
  });
}