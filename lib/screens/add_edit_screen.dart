// lib/screens/add_edit_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/item_model.dart';

class AddEditScreen extends StatefulWidget {
  final ItemModel? itemToEdit;
  const AddEditScreen({super.key, this.itemToEdit});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final Box _inventarisBox = Hive.box('inventarisBox');
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();
  
  // Fitur 3: Variabel untuk Dropdown Kategori
  String? _terpilihKategori = 'Elektronik'; 
  final List<String> _daftarKategori = ['Elektronik', 'ATK', 'Perabotan', 'Pakaian', 'Lainnya'];

  bool get _isEditMode => widget.itemToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _namaController.text = widget.itemToEdit!.namaBarang;
      _jumlahController.text = widget.itemToEdit!.jumlah.toString();
      _keteranganController.text = widget.itemToEdit!.keterangan;
      
      // Jika kategori lama ada di dalam daftar opsi, gunakan kategori tersebut
      if (_daftarKategori.contains(widget.itemToEdit!.kategori)) {
        _terpilihKategori = widget.itemToEdit!.kategori;
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  void _saveData() {
    if (_formKey.currentState!.validate()) {
      String id = _isEditMode ? widget.itemToEdit!.id : DateTime.now().millisecondsSinceEpoch.toString();

      ItemModel newItem = ItemModel(
        id: id,
        namaBarang: _namaController.text,
        jumlah: int.parse(_jumlahController.text),
        keterangan: _keteranganController.text,
        kategori: _terpilihKategori ?? 'Lainnya', // <-- Menyimpan Kategori Pilihan
      );

      _inventarisBox.put(id, newItem.toMap());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditMode ? 'Data berhasil diubah!' : 'Data berhasil ditambahkan!')),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Barang' : 'Tambah Barang', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView( // Mencegah overflow jika layar kecil / keyboard muncul
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.widgets),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama barang wajib diisi';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // FITUR 3: DROPDOWN PILIHAN KATEGORI
              DropdownButtonFormField<String>(
                value: _terpilihKategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori Barang',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _daftarKategori.map((String kategori) {
                  return DropdownMenuItem<String>(
                    value: kategori,
                    child: Text(kategori),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _terpilihKategori = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Jumlah wajib diisi';
                  if (int.tryParse(value) == null) return 'Jumlah harus berupa angka';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _keteranganController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _saveData,
                  child: const Text('SIMPAN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}