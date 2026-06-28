// lib/models/item_model.dart

class ItemModel {
  String id;
  String namaBarang;
  int jumlah;
  String keterangan;
  String kategori; // <-- Tambahan Properti Baru

  ItemModel({
    required this.id,
    required this.namaBarang,
    required this.jumlah,
    required this.keterangan,
    required this.kategori, // <-- Tambahan
  });

  // Mengubah Object menjadi Map untuk disimpan ke Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'namaBarang': namaBarang,
      'jumlah': jumlah,
      'keterangan': keterangan,
      'kategori': kategori, // <-- Tambahan
    };
  }

  // Mengubah Map dari Hive menjadi Object
  factory ItemModel.fromMap(Map<dynamic, dynamic> map) {
    return ItemModel(
      id: map['id'],
      namaBarang: map['namaBarang'],
      jumlah: map['jumlah'],
      keterangan: map['keterangan'],
      kategori: map['kategori'] ?? 'Lainnya', // <-- Tambahan (Default jika kosong)
    );
  }
}