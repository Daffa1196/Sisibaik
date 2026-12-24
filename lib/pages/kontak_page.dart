import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_constants.dart';

class KontakPage extends StatefulWidget {
  const KontakPage({super.key});

  @override
  State<KontakPage> createState() => _KontakPageState();
}

class _KontakPageState extends State<KontakPage>
    with WidgetsBindingObserver {
  bool _menungguKembaliDariPengaturan = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _menungguKembaliDariPengaturan) {
      _menungguKembaliDariPengaturan = false;
      _muatKontak();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  List<Contact> _kontak = [];
  bool _memuat = true;
  bool _izinDiberikan = false;
  bool _izinPermanenDitolak = false;
  bool _sedangMembukaAplikasi = false;
  String? _pesanError;
  String _pencarian = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _muatKontak();
  }
  Future<void> _muatKontak() async {
    if (mounted) {
      setState(() {
        _memuat = true;
        _pesanError = null;
      });
    }

    try {
      final status = await FlutterContacts.permissions.request(
        PermissionType.read,
      );

      final diizinkan = status == PermissionStatus.granted ||
          status == PermissionStatus.limited;

      if (!diizinkan) {
        if (!mounted) return;
        setState(() {
          _izinDiberikan = false;
          _izinPermanenDitolak =
              status == PermissionStatus.permanentlyDenied ||
                  status == PermissionStatus.restricted;
          _kontak = [];
          _memuat = false;
        });
        return;
      }

      final hasil = await FlutterContacts.getAll(
        properties: {
          ContactProperty.name,
          ContactProperty.phone,
        },
      );

      hasil.sort(
        (a, b) => (a.displayName ?? '').toLowerCase().compareTo(
          (b.displayName ?? '').toLowerCase(),
        ),
      );

      if (!mounted) return;
      setState(() {
        _izinDiberikan = true;
        _izinPermanenDitolak = false;
        _kontak = hasil;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal mengambil kontak: $e';
        _memuat = false;
      });
    }
  }

  void _pesanSingkat(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  String _bersihkanNomor(String nomor) {
    // Pertahankan tanda + di depan dan buang spasi/tanda baca lain.
    final trimmed = nomor.trim();
    final hanyaAngkaDanPlus = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
    if (hanyaAngkaDanPlus.startsWith('+')) {
      return '+${hanyaAngkaDanPlus.substring(1).replaceAll('+', '')}';
    }
    return hanyaAngkaDanPlus.replaceAll('+', '');
  }

  bool _nomorValid(String nomor) {
    final bersih = _bersihkanNomor(nomor);
    final jumlahAngka = bersih.replaceAll(RegExp(r'\D'), '').length;
    return bersih.isNotEmpty && jumlahAngka >= 5 && jumlahAngka <= 15;
  }

  Future<bool> _konfirmasiAksi({
    required String judul,
    required String isi,
    required String labelLanjut,
  }) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: hijau,
              foregroundColor: Colors.white,
            ),
            child: Text(labelLanjut),
          ),
        ],
      ),
    );
    return hasil == true;
  }

  Future<String?> _pilihNomor(Contact kontak) async {
    final nomor = kontak.phones
        .map((item) => item.number.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();

    if (nomor.isEmpty) {
      _pesanSingkat('Kontak ini tidak memiliki nomor telepon.');
      return null;
    }

    if (nomor.length == 1) return nomor.first;

    return showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text('Pilih nomor ${kontak.displayName}'),
        children: nomor
            .map(
              (item) => SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, item),
                child: Text(item),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _telepon(String nama, String nomor) async {
    if (!_nomorValid(nomor)) {
      _pesanSingkat('Nomor telepon tidak valid.');
      return;
    }

    final nomorBersih = _bersihkanNomor(nomor);
    final dikonfirmasi = await _konfirmasiAksi(
      judul: 'Konfirmasi Telepon',
      isi: 'Buka dialer untuk menghubungi $nama ($nomorBersih)?\n\n'
          'SISABAIK hanya membuka aplikasi telepon. Kamu tetap menekan tombol panggil sendiri.',
      labelLanjut: 'Buka Dialer',
    );
    if (!dikonfirmasi || !mounted || _sedangMembukaAplikasi) return;

    setState(() => _sedangMembukaAplikasi = true);
    try {
      final uri = Uri(scheme: 'tel', path: nomorBersih);
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (mounted && !berhasil) {
        _pesanSingkat('Aplikasi telepon tidak tersedia atau gagal dibuka.');
      }
    } catch (e) {
      if (mounted) _pesanSingkat('Gagal membuka dialer: $e');
    } finally {
      if (mounted) setState(() => _sedangMembukaAplikasi = false);
    }
  }

  Future<void> _sms(String nama, String nomor) async {
    if (!_nomorValid(nomor)) {
      _pesanSingkat('Nomor telepon tidak valid.');
      return;
    }

    const pesanAwal =
        'Halo, saya ingin menghubungi Anda terkait berbagi makanan di SISABAIK.';
    final nomorBersih = _bersihkanNomor(nomor);

    final dikonfirmasi = await _konfirmasiAksi(
      judul: 'Konfirmasi SMS',
      isi: 'Buka aplikasi SMS untuk $nama ($nomorBersih)?\n\n'
          'Pesan disiapkan sebagai draft. Periksa isi pesan dan tekan Kirim sendiri.',
      labelLanjut: 'Buka SMS',
    );
    if (!dikonfirmasi || !mounted || _sedangMembukaAplikasi) return;

    setState(() => _sedangMembukaAplikasi = true);
    try {
      final uri = Uri(
        scheme: 'sms',
        path: nomorBersih,
        queryParameters: const {'body': pesanAwal},
      );
      // Langsung coba buka composer dan tangani kegagalan.
      // canLaunchUrl sengaja tidak dipakai karena dapat mengembalikan false
      // walaupun aplikasi tujuan bisa dibuka pada konfigurasi tertentu.
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (mounted && !berhasil) {
        _pesanSingkat('Aplikasi SMS tidak tersedia atau gagal dibuka.');
      }
    } catch (e) {
      if (mounted) _pesanSingkat('Gagal membuka aplikasi SMS: $e');
    } finally {
      if (mounted) setState(() => _sedangMembukaAplikasi = false);
    }
  }

  Future<void> _aksiKontak(Contact kontak, {required bool untukSms}) async {
    final nomor = await _pilihNomor(kontak);
    if (nomor == null || !mounted) return;

    final namaKontak = kontak.displayName?.trim() ?? '';
    final nama = namaKontak.isEmpty ? 'Kontak tanpa nama' : namaKontak;

    if (untukSms) {
      await _sms(nama, nomor);
    } else {
      await _telepon(nama, nomor);
    }
  }

  Future<void> _nomorManual() async {
    // Dialog memiliki controller sendiri. Controller tidak lagi dibuat di
    // State halaman lalu dibuang ketika route dialog masih dalam transisi.
    final hasil = await showDialog<_AksiNomorManual>(
      context: context,
      builder: (dialogContext) => const _DialogNomorManual(),
    );

    if (!mounted || hasil == null) return;

    if (!_nomorValid(hasil.nomor)) {
      _pesanSingkat('Masukkan nomor telepon yang valid (5–15 angka).');
      return;
    }

    if (hasil.aksi == 'tel') {
      await _telepon('Nomor manual', hasil.nomor);
    } else {
      await _sms('Nomor manual', hasil.nomor);
    }
  }

  Future<void> _bukaPengaturanIzin() async {
    try {
      _menungguKembaliDariPengaturan = true;
      await FlutterContacts.permissions.openSettings();
    } catch (e) {
      _menungguKembaliDariPengaturan = false;

      if (mounted) {
        _pesanSingkat('Tidak dapat membuka pengaturan izin: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarKontak = _kontak.where((kontak) {
      final nama = (kontak.displayName ?? '').toLowerCase();
      final nomor = kontak.phones.map((item) => item.number).join(' ');
      final kata = _pencarian.trim().toLowerCase();
      return nama.contains(kata) || nomor.toLowerCase().contains(kata);
    }).toList();

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Kontak SisiBaik',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang kontak',
            onPressed: _memuat ? null : _muatKontak,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _pesanError != null
              ? _buildError()
              : !_izinDiberikan
                  ? _buildStatusIzin()
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: TextField(
                            onChanged: (value) =>
                                setState(() => _pencarian = value),
                            decoration: InputDecoration(
                              hintText: 'Cari nama atau nomor kontak...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${daftarKontak.length} kontak ditemukan',
                                  style: const TextStyle(
                                    color: hijau,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _nomorManual,
                                icon: const Icon(Icons.dialpad, size: 18),
                                label: const Text('Nomor manual'),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: daftarKontak.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  _pencarian.trim().isNotEmpty
                                      ? 'Kontak dengan nama atau nomor "${_pencarian.trim()}" tidak ditemukan.'
                                      : 'Belum ada kontak yang dapat ditampilkan.\n'
                                          'Kamu tetap dapat menggunakan nomor manual.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                              : RefreshIndicator(
                                  onRefresh: _muatKontak,
                                  child: ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                                    itemCount: daftarKontak.length,
                                    itemBuilder: (context, index) {
                                      final kontak = daftarKontak[index];
                                      final nomor = kontak.phones
                                          .map((item) => item.number.trim())
                                          .where((item) => item.isNotEmpty)
                                          .toSet()
                                          .toList();
                                      final punyaNomor = nomor.isNotEmpty;
                                      final namaKontak = kontak.displayName?.trim() ?? '';
                                      final nama = namaKontak.isEmpty
                                          ? 'Kontak tanpa nama'
                                          : namaKontak;

                                      return Card(
                                        color: Colors.white,
                                        margin: const EdgeInsets.only(bottom: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 5,
                                          ),
                                          child: ListTile(
                                            leading: const CircleAvatar(
                                              backgroundColor: hijauMuda,
                                              child: Icon(Icons.person, color: hijau),
                                            ),
                                            title: Text(
                                              nama,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            subtitle: Text(
                                              punyaNomor
                                                  ? nomor.join(' • ')
                                                  : 'Tidak memiliki nomor telepon',
                                            ),
                                            trailing: Wrap(
                                              spacing: 0,
                                              children: [
                                                IconButton(
                                                  tooltip: 'Telepon',
                                                  onPressed: punyaNomor && !_sedangMembukaAplikasi
                                                      ? () => _aksiKontak(kontak, untukSms: false)
                                                      : null,
                                                  icon: const Icon(Icons.call, color: hijau),
                                                ),
                                                IconButton(
                                                  tooltip: 'SMS',
                                                  onPressed: punyaNomor && !_sedangMembukaAplikasi
                                                      ? () => _aksiKontak(kontak, untukSms: true)
                                                      : null,
                                                  icon: const Icon(Icons.sms_outlined, color: hijau),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
      floatingActionButton: !_izinDiberikan || _pesanError != null
          ? FloatingActionButton.extended(
              onPressed: _nomorManual,
              backgroundColor: hijau,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.dialpad),
              label: const Text('Nomor Manual'),
            )
          : null,
    );
  }

  Widget _buildStatusIzin() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.contacts_outlined, size: 64, color: hijau),
            const SizedBox(height: 16),
            const Text(
              'Izin Membaca Kontak Diperlukan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'SisiBaik membutuhkan izin baca kontak hanya untuk menampilkan '
              'nama dan nomor telepon pada halaman ini. Kontak tidak diubah '
              'atau disimpan ke database aplikasi.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            if (_izinPermanenDitolak)
              ElevatedButton.icon(
                onPressed: _bukaPengaturanIzin,
                icon: const Icon(Icons.settings),
                label: const Text('Buka Pengaturan Izin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _muatKontak,
                icon: const Icon(Icons.lock_open),
                label: const Text('Minta Izin Kontak'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                ),
              ),
            TextButton.icon(
              onPressed: _nomorManual,
              icon: const Icon(Icons.dialpad),
              label: const Text('Gunakan Nomor Manual'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(_pesanError!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _muatKontak,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
              ),
            ),
            TextButton(
              onPressed: _nomorManual,
              child: const Text('Gunakan Nomor Manual'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AksiNomorManual {
  final String nomor;
  final String aksi;

  const _AksiNomorManual({required this.nomor, required this.aksi});
}

class _DialogNomorManual extends StatefulWidget {
  const _DialogNomorManual();

  @override
  State<_DialogNomorManual> createState() => _DialogNomorManualState();
}

class _DialogNomorManualState extends State<_DialogNomorManual> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pilihAksi(String aksi) {
    Navigator.of(context).pop(
      _AksiNomorManual(
        nomor: _controller.text.trim(),
        aksi: aksi,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Masukkan Nomor Manual'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.phone,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Nomor telepon',
          hintText: 'Contoh: 081234567890',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton.icon(
          onPressed: () => _pilihAksi('tel'),
          icon: const Icon(Icons.call),
          label: const Text('Telepon'),
        ),
        ElevatedButton.icon(
          onPressed: () => _pilihAksi('sms'),
          icon: const Icon(Icons.sms_outlined),
          style: ElevatedButton.styleFrom(
            backgroundColor: hijau,
            foregroundColor: Colors.white,
          ),
          label: const Text('SMS'),
        ),
      ],
    );
  }
}
