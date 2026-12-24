
class FoodItem {
  final int id;
  final String nama;
  final String deskripsi;
  final String lokasi;
  final String kategori;
  final String emoji;
  final String batasWaktu;
  final int porsi;
  String status;
  String pemilikId;
  String nomorTelepon;

  FoodItem({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.lokasi,
    required this.kategori,
    required this.emoji,
    required this.batasWaktu,
    required this.porsi,
    this.status = 'Tersedia',
    this.pemilikId = 'komunitas',
    this.nomorTelepon = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'deskripsi': deskripsi,
        'lokasi': lokasi,
        'kategori': kategori,
        'emoji': emoji,
        'batasWaktu': batasWaktu,
        'porsi': porsi,
        'status': status,
        'pemilikId': pemilikId,
        'nomorTelepon': nomorTelepon,
      };

  factory FoodItem.fromMap(Map<String, dynamic> map) => FoodItem(
        id: map['id'] as int,
        nama: map['nama'] as String,
        deskripsi: map['deskripsi'] as String,
        lokasi: map['lokasi'] as String,
        kategori: map['kategori'] as String,
        emoji: map['emoji'] as String,
        batasWaktu: map['batasWaktu'] as String,
        porsi: map['porsi'] as int,
        status: map['status'] as String? ?? 'Tersedia',
        pemilikId: map['pemilikId'] as String? ?? 'komunitas',
        nomorTelepon: map['nomorTelepon'] as String? ?? '',
      );
}
