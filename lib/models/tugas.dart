class Tugas {
  final int id;
  final String judul;
  final String deskripsi;
  final String status;

  Tugas({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.status,
  });

  factory Tugas.fromJson(Map<String, dynamic> json) {
    return Tugas(
      id: int.parse(json['id'].toString()),
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      status: json['status'] ?? 'Belum Selesai',
    );
  }
}
