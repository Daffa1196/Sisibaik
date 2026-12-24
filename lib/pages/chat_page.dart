import 'package:flutter/material.dart';

import '../app_constants.dart';
import '../database/database_helper.dart';
import '../models/chat_message.dart';

const String idPenggunaChat = 'pengguna_lokal';
const String idRuangChat = 'komunitas_sisabaik';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  List<ChatMessage> _pesan = [];
  bool _sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    _muatPesanTerakhir();
  }

  Future<void> _muatPesanTerakhir() async {
    try {
      final data = await DatabaseHelper.instance.getPesan(idRuangChat);
      if (!mounted) return;
      setState(() {
        _pesan = data;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat percakapan: $e')),
      );
    }
  }

  Future<void> _bukaPercakapan() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const ChatDetailPage(),
      ),
    );
    if (!mounted) return;
    await _muatPesanTerakhir();
  }

  String _waktuTerakhir(String? waktu) {
    if (waktu == null) return 'Mulai percakapan';
    final tanggal = DateTime.tryParse(waktu);
    if (tanggal == null) return '';
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    final pesanTerakhir = _pesan.isEmpty ? null : _pesan.last;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Pesan Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const CircleAvatar(
                      radius: 27,
                      backgroundColor: hijauMuda,
                      child: Icon(Icons.groups, color: hijau, size: 29),
                    ),
                    title: const Text(
                      'Komunitas SisiBaik',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      pesanTerakhir?.pesan ?? 'Ruang percakapan demo lokal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _waktuTerakhir(pesanTerakhir?.waktu),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: hijau,
                        ),
                      ],
                    ),
                    onTap: _bukaPercakapan,
                  ),
                ),
                const SizedBox(height: 14),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Pesan tersimpan di perangkat ini. Chat belum terhubung ke pengguna lain secara online.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
    );
  }
}

class ChatDetailPage extends StatefulWidget {
  const ChatDetailPage({super.key});

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _pesanController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> _daftarPesan = [];
  bool _sedangMemuat = true;
  bool _sedangMengirim = false;

  @override
  void initState() {
    super.initState();
    _muatPesan();
  }

  Future<void> _muatPesan() async {
    try {
      final data = await DatabaseHelper.instance.getPesan(idRuangChat);
      if (!mounted) return;
      setState(() {
        _daftarPesan = data;
        _sedangMemuat = false;
      });
      _gulirKeBawah();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat pesan: $e')),
      );
    }
  }

  Future<void> _kirimPesan() async {
    final isi = _pesanController.text.trim();
    if (isi.isEmpty || _sedangMengirim) return;

    setState(() => _sedangMengirim = true);

    final pesanBaru = ChatMessage(
      roomId: idRuangChat,
      pengirimId: idPenggunaChat,
      pesan: isi,
      waktu: DateTime.now().toIso8601String(),
    );

    try {
      await DatabaseHelper.instance.kirimPesan(pesanBaru);
      if (!mounted) return;
      _pesanController.clear();
      await _muatPesan();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pesan gagal disimpan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMengirim = false);
      }
    }
  }

  void _gulirKeBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String _formatWaktu(String waktu) {
    final tanggal = DateTime.tryParse(waktu);
    if (tanggal == null) return '';
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  @override
  void dispose() {
    _pesanController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: hijauMuda,
              child: Icon(Icons.groups, color: hijau),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Komunitas SisiBaik', style: TextStyle(fontSize: 16)),
                Text(
                  'Chat lokal · demo',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _sedangMemuat
                ? const Center(child: CircularProgressIndicator())
                : _daftarPesan.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chat_bubble_outline, size: 54, color: hijau),
                              SizedBox(height: 12),
                              Text(
                                'Belum ada pesan',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Ketik pesan pertama untuk memulai percakapan demo.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _daftarPesan.length,
                        itemBuilder: (context, index) {
                          final item = _daftarPesan[index];
                          final pesanSaya = item.pengirimId == idPenggunaChat;

                          return Align(
                            alignment: pesanSaya
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.78,
                              ),
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: pesanSaya ? hijauMuda : Colors.white,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(item.pesan),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    _formatWaktu(item.waktu),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pesanController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _kirimPesan(),
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        filled: true,
                        fillColor: cream,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: hijau,
                    child: IconButton(
                      onPressed: _sedangMengirim ? null : _kirimPesan,
                      icon: _sedangMengirim
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
