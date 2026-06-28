// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/item_model.dart';
import 'add_edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box _inventarisBox = Hive.box('inventarisBox');
  List<ItemModel> _allItems = []; // Menyimpan semua data asli
  List<ItemModel> _filteredItems = []; // Menyimpan data hasil pencarian

  
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Fungsi READ: Membaca data dari Hive
  void _loadData() {
    final data = _inventarisBox.values.toList();
    // --- Tambahkan baris ini untuk Debugging ---
    print("Isi Database Hive Saat Ini: $data"); 
    // -------------------------------------------
    setState(() {
      _allItems = data.map((e) => ItemModel.fromMap(e)).toList();
      _filteredItems = _allItems; // Inisialisasi awal, data filter sama dengan data asli
    });
  }

  // Fitur 1: Fungsi Pencarian (Search)
  void _filterSearch(String query) {
    List<ItemModel> results = [];
    if (query.isEmpty) {
      results = _allItems;
    } else {
      results = _allItems
          .where((item) =>
              item.namaBarang.toLowerCase().contains(query.toLowerCase()) ||
              item.kategori.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    setState(() {
      _filteredItems = results;
    });
  }

  // Fungsi DELETE: Menghapus data dari Hive
  void _deleteData(String id) {
    _inventarisBox.delete(id);
    _loadData();
    _searchController.clear(); // Reset kolom pencarian setelah hapus
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data berhasil dihapus!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Inventaris', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // KOTAK PENCARIAN (FITUR 1)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _filterSearch(value),
              decoration: InputDecoration(
                labelText: 'Cari Nama Barang / Kategori...',
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterSearch('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          
          // LIST VIEW UTAMA
          Expanded(
            child: _filteredItems.isEmpty
                ? const Center(child: Text('Barang tidak ditemukan.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      
                      // Fitur 2: Logika Indikator Stok Menipis
                      bool isLowStock = item.jumlah <= 2;

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            // Fitur 2: Jika stok menipis (<=2) warna jadi merah, jika aman tetap teal cerah
                            backgroundColor: isLowStock ? Colors.red.shade100 : Colors.teal.shade100,
                            child: Text(
                              item.jumlah.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isLowStock ? Colors.red.shade900 : Colors.teal.shade900,
                              ),
                            ),
                          ),
                          title: Text(item.namaBarang, style: const TextStyle(fontWeight: FontWeight.bold)),
                          // Fitur 3: Menampilkan Kategori di Subtitle
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kategori: ${item.kategori}', style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey)),
                              Text(item.keterangan),
                              if (isLowStock) // Teks peringatan tambahan jika stok tipis
                                const Text(
                                  '⚠️ Stok hampir habis!',
                                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddEditScreen(itemToEdit: item),
                                    ),
                                  );
                                  _loadData();
                                  _searchController.clear();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteData(item.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditScreen()),
          );
          _loadData();
          _searchController.clear();
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}