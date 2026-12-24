
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_constants.dart';
import 'models/food_item.dart';
import 'database/database_helper.dart';
import 'pages/kontak_page.dart';

void main() {
  runApp(const SisiBaikApp());
}

// Identitas lokal sementara. Belum merupakan sistem login multi-pengguna.
const String penggunaAktifId = 'pengguna_lokal';

// APLIKASI UTAMA
class SisiBaikApp extends StatelessWidget {
  const SisiBaikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SisiBaik',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: hijau),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: hijau,
        ),
      ),
      home: const MainPage(),
    );
  }
}

// HALAMAN UTAMA
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int halamanAktif = 0;

  List<FoodItem> makanan = [];
  bool sedangMemuat = true;

  String namaPengguna = 'Pengguna SisiBaik';
  String lokasiPengguna = 'Pontianak Kota';

  @override
  void initState() {
    super.initState();
    muatMakanan();
  }

  // Mengambil data makanan dari SQLite
  Future<void> muatMakanan() async {
    try {
      final data = await DatabaseHelper.instance.getSemuaMakanan();

      // Masukkan data contoh hanya jika database masih kosong
      if (data.isEmpty) {
        for (final item in dataAwal) {
          await DatabaseHelper.instance.insertMakanan(item);
        }
      }

      final hasil = await DatabaseHelper.instance.getSemuaMakanan();

      if (!mounted) return;

      setState(() {
        makanan = hasil;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat makanan: $e')),
      );
    }
  }

  // Menambahkan makanan ke SQLite
  Future<void> tambahMakanan() async {
    final hasil = await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahMakananPage(),
      ),
    );

    if (hasil != null) {
      hasil.pemilikId = penggunaAktifId;

      try {
        await DatabaseHelper.instance.insertMakanan(hasil);
        await muatMakanan();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Makanan berhasil dipublikasikan!'),
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan makanan: $e')),
        );
      }
    }
  }

  // Detail, ambil, edit, dan hapus makanan
  Future<void> bukaDetail(FoodItem item) async {
    final bool milikSaya = item.pemilikId == penggunaAktifId;

    final aksi = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailMakananPage(
          item: item,
          milikSaya: milikSaya,
        ),
      ),
    );

    if (aksi == 'ambil') {
      item.status = 'Dipesan';

      try {
        await DatabaseHelper.instance.updateMakanan(item);
        await muatMakanan();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.nama} berhasil dipesan!')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e')),
        );
      }
    } else if (aksi == 'edit' && milikSaya) {
      final hasilEdit = await Navigator.push<FoodItem>(
        context,
        MaterialPageRoute(
          builder: (context) => TambahMakananPage(item: item),
        ),
      );

      if (hasilEdit != null) {
        hasilEdit.pemilikId = penggunaAktifId;

        try {
          await DatabaseHelper.instance.updateMakanan(hasilEdit);
          await muatMakanan();

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Makanan berhasil diperbarui!'),
            ),
          );
        } catch (e) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal mengedit makanan: $e')),
          );
        }
      }
    } else if (aksi == 'hapus' && milikSaya) {
      final konfirmasi = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Hapus Makanan?'),
          content: Text('Yakin ingin menghapus ${item.nama}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        ),
      );

      if (konfirmasi == true) {
        try {
          await DatabaseHelper.instance.hapusMakanan(item.id);
          await muatMakanan();

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Makanan berhasil dihapus.'),
            ),
          );
        } catch (e) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus makanan: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (sedangMemuat) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final List<Widget> halaman = [
      BerandaPage(
        makanan: makanan,
        onTambah: tambahMakanan,
        onDetail: bukaDetail,
        onProfil: () => setState(() => halamanAktif = 3),
      ),
      AktivitasPage(
        makanan: makanan,
        onDetail: bukaDetail,
      ),
      const KontakPage(),
      ProfilPage(
        nama: namaPengguna,
        lokasi: lokasiPengguna,
        jumlahDiambil:
            makanan.where((e) => e.status == 'Dipesan').length,
        onSimpanNama: (v) => setState(() => namaPengguna = v),
        onSimpanLokasi: (v) => setState(() => lokasiPengguna = v),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: halaman[halamanAktif],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: halamanAktif,
        backgroundColor: Colors.white,
        indicatorColor: hijauMuda,
        onDestinationSelected: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Aktivitas',
          ),
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined),
            selectedIcon: Icon(Icons.contacts),
            label: 'Kontak',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// HALAMAN BERANDA
class BerandaPage extends StatefulWidget {
  final List<FoodItem> makanan;
  final VoidCallback onTambah;
  final Function(FoodItem) onDetail;
  final VoidCallback onProfil;

  const BerandaPage({
    super.key,
    required this.makanan,
    required this.onTambah,
    required this.onDetail,
    required this.onProfil,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  String pencarian = '';
  String kategoriAktif = 'Semua';

  final List<String> kategori = [
    'Semua',
    'Makanan Berat',
    'Roti',
    'Buah',
  ];

  @override
  Widget build(BuildContext context) {
    final daftar = widget.makanan.where((item) {
      final cocokNama = item.nama.toLowerCase().contains(
            pencarian.toLowerCase(),
          );

      final cocokKategori =
          kategoriAktif == 'Semua' || item.kategori == kategoriAktif;

      return cocokNama && cocokKategori && item.status == 'Tersedia';
    }).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // HEADER
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: hijau,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.eco,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SisiBaik',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: hijau,
                        ),
                      ),
                      Text(
                        'Berbagi makanan, menebar kebaikan',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                  const Spacer(),
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onProfil,
                    child: const CircleAvatar(
                      backgroundColor: hijauMuda,
                      child: Icon(Icons.person, color: hijau),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // BANNER
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: hijau,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Berbagi Itu Indah! 💚',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Selamatkan makanan berlebih dan '
                      'berikan manfaat bagi sesama.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: widget.onTambah,
                      icon: const Icon(Icons.add),
                      label: const Text('Bagikan Makanan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cream,
                        foregroundColor: hijau,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // JUDUL
              const Text(
                'Temukan Makanan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // SEARCH
              TextField(
                onChanged: (value) {
                  setState(() {
                    pencarian = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari makanan...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // KATEGORI
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: kategori.map((item) {
                    final aktif = kategoriAktif == item;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item),
                        selected: aktif,
                        selectedColor: hijau,
                        labelStyle: TextStyle(
                          color: aktif ? Colors.white : hijau,
                        ),
                        onSelected: (_) {
                          setState(() {
                            kategoriAktif = item;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // DAFTAR MAKANAN
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Makanan Tersedia',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${daftar.length} makanan',
                    style: const TextStyle(color: hijau),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (daftar.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(
                    child: Text('Makanan tidak ditemukan.'),
                  ),
                ),

              ...daftar.map((item) {
                return KartuMakanan(
                  item: item,
                  onTap: () => widget.onDetail(item),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

// KARTU MAKANAN
class KartuMakanan extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onTap;

  const KartuMakanan({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  color: hijauMuda,
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.emoji,
                  style: const TextStyle(fontSize: 43),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.lokasi,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${item.porsi} porsi tersedia',
                      style: const TextStyle(
                        color: hijau,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Ambil: ${item.batasWaktu}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: hijau,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HALAMAN DETAIL MAKANAN
class DetailMakananPage extends StatelessWidget {
  final FoodItem item;
  final bool milikSaya;

  const DetailMakananPage({
    super.key,
    required this.item,
    required this.milikSaya,
  });

  // Membuka aplikasi telepon
  Future<void> hubungiTelepon(BuildContext context) async {
    final nomor = item.nomorTelepon.trim();

    if (nomor.isEmpty) return;

    final uri = Uri(
      scheme: 'tel',
      path: nomor,
    );

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi telepon.'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat membuka telepon.'),
        ),
      );
    }
  }

  // Membuka aplikasi SMS dengan pesan otomatis
  Future<void> hubungiSMS(BuildContext context) async {
    final nomor = item.nomorTelepon.trim();

    if (nomor.isEmpty) return;

    final uri = Uri(
      scheme: 'sms',
      path: nomor,
      queryParameters: {
        'body':
            'Halo, saya ingin menghubungi Anda terkait makanan ${item.nama} di SisiBaik.',
      },
    );

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi SMS.'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat membuka SMS.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text('Detail Makanan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: hijauMuda,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(
              child: Text(
                item.emoji,
                style: const TextStyle(fontSize: 100),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            item.nama,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.deskripsi,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),

          detailBaris(
            Icons.location_on,
            'Lokasi',
            item.lokasi,
          ),
          detailBaris(
            Icons.category,
            'Kategori',
            item.kategori,
          ),
          detailBaris(
            Icons.restaurant,
            'Jumlah',
            '${item.porsi} porsi',
          ),
          detailBaris(
            Icons.access_time,
            'Batas pengambilan',
            item.batasWaktu,
          ),
          detailBaris(
            Icons.person_outline,
            'Status pemilik',
            milikSaya
                ? 'Dipublikasikan oleh saya'
                : 'Makanan komunitas/pengguna lain',
          ),

          // INFORMASI NOMOR TELEPON
          detailBaris(
            Icons.phone,
            'Nomor Telepon Pemilik',
            item.nomorTelepon.isEmpty
                ? 'Belum tersedia'
                : item.nomorTelepon,
          ),

          const SizedBox(height: 25),

          if (milikSaya) ...[
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, 'edit'),
                icon: const Icon(Icons.edit),
                label: const Text('Edit Makanan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, 'hapus'),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                label: const Text(
                  'Hapus Makanan',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ] else ...[
            // TOMBOL TELEPON DAN SMS
            if (item.nomorTelepon.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => hubungiTelepon(context),
                        icon: const Icon(Icons.call),
                        label: const Text('Telepon'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: hijau,
                          side: const BorderSide(color: hijau),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => hubungiSMS(context),
                        icon: const Icon(Icons.sms),
                        label: const Text('SMS'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: hijau,
                          side: const BorderSide(color: hijau),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
            ] else ...[
              const Text(
                'Nomor telepon pemilik belum tersedia.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 15),
            ],

            // TOMBOL AMBIL MAKANAN
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: item.status == 'Tersedia'
                    ? () => Navigator.pop(context, 'ambil')
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  item.status == 'Tersedia'
                      ? 'Ambil Makanan'
                      : 'Sudah Dipesan',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget detailBaris(
    IconData icon,
    String judul,
    String isi,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          Icon(icon, color: hijau),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                Text(
                  isi,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// HALAMAN TAMBAH MAKANAN
class TambahMakananPage extends StatefulWidget {
  final FoodItem? item;

  const TambahMakananPage({
    super.key,
    this.item,
  });

  @override
  State<TambahMakananPage> createState() => _TambahMakananPageState();
}

class _TambahMakananPageState extends State<TambahMakananPage> {
  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final lokasiController = TextEditingController();
  final porsiController = TextEditingController();
  final waktuController = TextEditingController();
  final nomorTeleponController = TextEditingController();

  String kategori = 'Makanan Berat';

  final Map<String, String> emojiKategori = {
    'Makanan Berat': '🍱',
    'Roti': '🍞',
    'Buah': '🍊',
    'Minuman': '🥤',
  };

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    if (item != null) {
      namaController.text = item.nama;
      deskripsiController.text = item.deskripsi;
      lokasiController.text = item.lokasi;
      porsiController.text = item.porsi.toString();
      waktuController.text = item.batasWaktu;
      nomorTeleponController.text = item.nomorTelepon;
      kategori = item.kategori;
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    deskripsiController.dispose();
    lokasiController.dispose();
    porsiController.dispose();
    waktuController.dispose();
    nomorTeleponController.dispose();

    super.dispose();
  }

  void simpanMakanan() {
    if (namaController.text.trim().isEmpty ||
        deskripsiController.text.trim().isEmpty ||
        lokasiController.text.trim().isEmpty ||
        porsiController.text.trim().isEmpty ||
        waktuController.text.trim().isEmpty ||
        nomorTeleponController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kolom harus diisi!'),
        ),
      );
      return;
    }

    final porsi = int.tryParse(porsiController.text);

    if (porsi == null || porsi <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jumlah porsi harus berupa angka positif.'),
        ),
      );
      return;
    }

    // Membersihkan spasi, tanda kurung, dan tanda hubung nomor telepon.
    final nomor = nomorTeleponController.text.trim();
    final nomorBersih = nomor.replaceAll(
      RegExp(r'[\s()-]'),
      '',
    );

    // Memastikan nomor telepon valid.
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(nomorBersih)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nomor telepon yang valid.'),
        ),
      );
      return;
    }

    final makananBaru = FoodItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch,
      nama: namaController.text.trim(),
      deskripsi: deskripsiController.text.trim(),
      lokasi: lokasiController.text.trim(),
      kategori: kategori,
      emoji: emojiKategori[kategori]!,
      batasWaktu: waktuController.text.trim(),
      porsi: porsi,
      status: widget.item?.status ?? 'Tersedia',
      pemilikId: widget.item?.pemilikId ?? penggunaAktifId,
      nomorTelepon: nomorBersih,
    );

    Navigator.pop(context, makananBaru);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text(
          widget.item == null ? 'Bagikan Makanan' : 'Edit Makanan',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.item == null
                ? 'Ayo Berbagi Kebaikan! 💚'
                : 'Perbarui Informasi Makanan',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.item == null
                ? 'Lengkapi informasi makanan yang ingin kamu bagikan.'
                : 'Ubah informasi makanan yang sudah kamu publikasikan.',
          ),
          const SizedBox(height: 25),

          formInput(
            'Nama Makanan',
            namaController,
            'Contoh: Nasi Kotak Ayam',
          ),

          formInput(
            'Deskripsi',
            deskripsiController,
            'Jelaskan kondisi makanan...',
            maxLines: 3,
          ),

          const SizedBox(height: 12),
          const Text(
            'Kategori Makanan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: kategori,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
            items: emojiKategori.keys.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  kategori = value;
                });
              }
            },
          ),

          const SizedBox(height: 15),

          formInput(
            'Lokasi Pengambilan',
            lokasiController,
            'Contoh: Pontianak Kota',
          ),

          formInput(
            'Jumlah Porsi',
            porsiController,
            'Contoh: 10',
            keyboard: TextInputType.number,
          ),

          formInput(
            'Batas Waktu Pengambilan',
            waktuController,
            'Contoh: Hari ini, 18.00',
          ),

          // INPUT NOMOR TELEPON
          formInput(
            'Nomor Telepon Pemilik',
            nomorTeleponController,
            'Contoh: 081234567890',
            keyboard: TextInputType.phone,
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: simpanMakanan,
              icon: const Icon(Icons.volunteer_activism),
              label: Text(
                widget.item == null
                    ? 'Publikasikan Makanan'
                    : 'Simpan Perubahan',
                style: const TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget formInput(
    String judul,
    TextEditingController controller,
    String petunjuk, {
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboard,
            decoration: InputDecoration(
              hintText: petunjuk,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// HALAMAN AKTIVITAS
class AktivitasPage extends StatelessWidget {
  final List<FoodItem> makanan;
  final Function(FoodItem) onDetail;

  const AktivitasPage({
    super.key,
    required this.makanan,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    final aktivitas = makanan.where(
      (item) => item.status == 'Dipesan',
    ).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aktivitas Saya',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: hijau,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Riwayat makanan yang telah diambil.'),
          const SizedBox(height: 20),

          Expanded(
            child: aktivitas.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.volunteer_activism,
                          size: 65,
                          color: hijau,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Belum ada aktivitas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Makanan yang kamu ambil akan muncul di sini.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: aktivitas.length,
                    itemBuilder: (context, index) {
                      final item = aktivitas[index];

                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          onTap: () => onDetail(item),
                          leading: Text(
                            item.emoji,
                            style: const TextStyle(fontSize: 35),
                          ),
                          title: Text(
                            item.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(item.lokasi),
                          trailing: const Chip(
                            label: Text('Dipesan'),
                            backgroundColor: hijauMuda,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// HALAMAN PROFIL
class ProfilPage extends StatelessWidget {
  final String nama;
  final String lokasi;
  final int jumlahDiambil;
  final ValueChanged<String> onSimpanNama;
  final ValueChanged<String> onSimpanLokasi;

  const ProfilPage({
    super.key,
    required this.nama,
    required this.lokasi,
    required this.jumlahDiambil,
    required this.onSimpanNama,
    required this.onSimpanLokasi,
  });

  static const List<String> daftarLokasi = [
    'Pontianak Kota',
    'Pontianak Selatan',
    'Pontianak Tenggara',
    'Pontianak Timur',
    'Pontianak Barat',
    'Pontianak Utara',
  ];

  // Dialog ubah nama
  void ubahNama(BuildContext context) {
    final controller = TextEditingController(text: nama);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Informasi Pengguna'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: hijau,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final baru = controller.text.trim();

              if (baru.isNotEmpty) {
                onSimpanNama(baru);
              }

              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // Bottom sheet pilih lokasi
  void ubahLokasi(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Pilih Lokasi Saya',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...daftarLokasi.map(
              (item) => ListTile(
                leading: const Icon(
                  Icons.location_on,
                  color: hijau,
                ),
                title: Text(item),
                trailing: item == lokasi
                    ? const Icon(
                        Icons.check_circle,
                        color: hijau,
                      )
                    : null,
                onTap: () {
                  onSimpanLokasi(item);
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Halaman tentang
  void tentang(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: cream,
          appBar: AppBar(
            title: const Text('Tentang SisiBaik'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: const [
              Center(
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: hijau,
                  child: Icon(
                    Icons.eco,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 15),
              Center(
                child: Text(
                  'SisiBaik',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: hijau,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'SisiBaik adalah aplikasi untuk membagikan makanan '
                'berlebih yang masih layak konsumsi kepada masyarakat '
                'sekitar. Tujuannya mengurangi limbah makanan sekaligus '
                'membantu sesama.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              SizedBox(height: 15),
              Text(
                'Cara kerja:\n'
                '1. Pemberi mempublikasikan makanan.\n'
                '2. Pencari menemukan dan memesan makanan.\n'
                '3. Makanan diambil sesuai lokasi dan batas waktu.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Dialog versi
  void versi(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Versi Aplikasi'),
        content: const Text(
          'SisiBaik versi 1.0\nAplikasi sudah versi terbaru.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profil Saya',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: hijau,
          ),
        ),
        const SizedBox(height: 30),
        const Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: hijauMuda,
            child: Icon(
              Icons.person,
              size: 60,
              color: hijau,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            nama,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: Text(
            '$lokasi • $jumlahDiambil makanan diambil',
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 30),
        profileMenu(
          Icons.person_outline,
          'Informasi Pengguna',
          () => ubahNama(context),
        ),
        profileMenu(
          Icons.location_on_outlined,
          'Lokasi Saya',
          () => ubahLokasi(context),
          subtitle: lokasi,
        ),
        profileMenu(
          Icons.favorite_border,
          'Tentang SisiBaik',
          () => tentang(context),
        ),
        profileMenu(
          Icons.info_outline,
          'Versi Aplikasi 1.0',
          () => versi(context),
        ),
      ],
    );
  }

  Widget profileMenu(
    IconData icon,
    String judul,
    VoidCallback onTap, {
    String? subtitle,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: hijau),
        title: Text(judul),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
        ),
      ),
    );
  }
}
