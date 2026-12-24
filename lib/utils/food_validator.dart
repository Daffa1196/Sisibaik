class FoodValidator {
  // Validasi nama makanan
  static String? validateNama(String nama) {
    if (nama.trim().isEmpty) {
      return 'Nama makanan tidak boleh kosong.';
    }

    if (nama.trim().length < 3) {
      return 'Nama makanan minimal 3 karakter.';
    }

    return null;
  }

  // Validasi deskripsi
  static String? validateDeskripsi(String deskripsi) {
    if (deskripsi.trim().isEmpty) {
      return 'Deskripsi makanan tidak boleh kosong.';
    }

    return null;
  }

  // Validasi lokasi
  static String? validateLokasi(String lokasi) {
    if (lokasi.trim().isEmpty) {
      return 'Lokasi pengambilan tidak boleh kosong.';
    }

    return null;
  }

  // Validasi jumlah porsi
  static String? validatePorsi(String porsi) {
    if (porsi.trim().isEmpty) {
      return 'Jumlah porsi tidak boleh kosong.';
    }

    final angka = int.tryParse(porsi.trim());

    if (angka == null) {
      return 'Jumlah porsi harus berupa bilangan bulat.';
    }

    if (angka <= 0) {
      return 'Jumlah porsi harus lebih dari 0.';
    }

    return null;
  }

  // Validasi batas waktu
  static String? validateBatasWaktu(String waktu) {
    if (waktu.trim().isEmpty) {
      return 'Batas waktu pengambilan tidak boleh kosong.';
    }

    return null;
  }

  // Validasi seluruh form sekaligus
  static String? validateForm({
    required String nama,
    required String deskripsi,
    required String lokasi,
    required String porsi,
    required String batasWaktu,
  }) {
    return validateNama(nama) ??
        validateDeskripsi(deskripsi) ??
        validateLokasi(lokasi) ??
        validatePorsi(porsi) ??
        validateBatasWaktu(batasWaktu);
  }
}