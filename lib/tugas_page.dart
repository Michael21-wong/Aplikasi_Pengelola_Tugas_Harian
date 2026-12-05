import 'package:flutter/material.dart';

import 'models/tugas.dart';
import 'services/api_service.dart';

class TugasPage extends StatefulWidget {
  const TugasPage({super.key});

  @override
  State<TugasPage> createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  List<Tugas> daftarTugas = [];

  bool sedangMemuat = true;
  String pesanError = '';

  final judulController = TextEditingController();
  final deskripsiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  void dispose() {
    judulController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  // Mengambil data dari backend
  Future<void> ambilData() async {
    setState(() {
      sedangMemuat = true;
      pesanError = '';
    });

    try {
      final data = await ApiService.getTugas();

      if (!mounted) return;

      setState(() {
        daftarTugas = data;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        pesanError = e.toString();
        sedangMemuat = false;
      });
    }
  }

  // Form tambah dan edit tugas
  void tampilkanForm({Tugas? tugas}) {
    judulController.text = tugas?.judul ?? '';
    deskripsiController.text = tugas?.deskripsi ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(tugas == null ? 'Tambah Tugas' : 'Edit Tugas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: judulController,
                decoration: const InputDecoration(labelText: 'Judul Tugas'),
              ),
              TextField(
                controller: deskripsiController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final judul = judulController.text.trim();
                final deskripsi = deskripsiController.text.trim();

                if (judul.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Judul wajib diisi')),
                  );
                  return;
                }

                try {
                  if (tugas == null) {
                    await ApiService.tambahTugas(judul, deskripsi);
                  } else {
                    await ApiService.ubahTugas(
                      tugas.id,
                      judul,
                      deskripsi,
                      tugas.status,
                    );
                  }

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await ambilData();
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Terjadi kesalahan: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _hapusTugas(Tugas tugas) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text('Yakin ingin menghapus "${tugas.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await ApiService.hapusTugas(tugas.id);
      await ambilData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus tugas: $e')));
    }
  }

  Future<void> _ubahStatus(Tugas tugas, bool selesai) async {
    final statusBaru = selesai ? 'Selesai' : 'Belum Selesai';

    try {
      await ApiService.ubahTugas(
        tugas.id,
        tugas.judul,
        tugas.deskripsi,
        statusBaru,
      );
      await ambilData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget isiHalaman;

    if (sedangMemuat) {
      isiHalaman = const Center(child: CircularProgressIndicator());
    } else if (pesanError.isNotEmpty) {
      isiHalaman = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(pesanError, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: ambilData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    } else if (daftarTugas.isEmpty) {
      isiHalaman = const Center(
        child: Text('Belum ada tugas. Tekan + untuk menambahkan tugas.'),
      );
    } else {
      isiHalaman = RefreshIndicator(
        onRefresh: ambilData,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: daftarTugas.length,
          itemBuilder: (context, index) {
            final tugas = daftarTugas[index];
            return Card(
              child: ListTile(
                leading: Checkbox(
                  value: tugas.status == 'Selesai',
                  onChanged: (selesai) {
                    if (selesai != null) {
                      _ubahStatus(tugas, selesai);
                    }
                  },
                ),
                title: Text(tugas.judul),
                subtitle: Text('${tugas.deskripsi}\nStatus: ${tugas.status}'),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit tugas',
                      icon: const Icon(Icons.edit),
                      onPressed: () => tampilkanForm(tugas: tugas),
                    ),
                    IconButton(
                      tooltip: 'Hapus tugas',
                      icon: const Icon(Icons.delete),
                      onPressed: () => _hapusTugas(tugas),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Tugas Harian'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: ambilData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isiHalaman,
      floatingActionButton: FloatingActionButton(
        onPressed: () => tampilkanForm(),
        tooltip: 'Tambah tugas',
        child: const Icon(Icons.add),
      ),
    );
  }
}
