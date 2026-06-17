import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/app_theme.dart';
import '../../models/destinasi_model.dart';
import '../../providers/destinasi_provider.dart';
import '../../providers/kategori_provider.dart';
import '../../widgets/custom_text_field.dart';

class FormDestinasiScreen extends StatefulWidget {
  final DestinasiModel? destinasi;
  const FormDestinasiScreen({super.key, this.destinasi});

  @override
  State<FormDestinasiScreen> createState() => _FormDestinasiScreenState();
}

class _FormDestinasiScreenState extends State<FormDestinasiScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl;
  late TextEditingController _deskripsiCtrl;
  late TextEditingController _alamatCtrl;
  late TextEditingController _latCtrl;
  late TextEditingController _lngCtrl;
  late TextEditingController _jamCtrl;
  late TextEditingController _hargaCtrl;
  late TextEditingController _fasilitasCtrl;
  int? _selectedKategori;
  File? _mainImage;
  final List<File> _galeriImages = [];

  bool get isEditing => widget.destinasi != null;

  @override
  void initState() {
    super.initState();
    final d = widget.destinasi;
    _namaCtrl = TextEditingController(text: d?.namaDestinasi ?? '');
    _deskripsiCtrl = TextEditingController(text: d?.deskripsi ?? '');
    _alamatCtrl = TextEditingController(text: d?.alamat ?? '');
    _latCtrl = TextEditingController(text: d?.latitude?.toString() ?? '');
    _lngCtrl = TextEditingController(text: d?.longitude?.toString() ?? '');
    _jamCtrl = TextEditingController(text: d?.jamOperasional ?? '');
    _hargaCtrl = TextEditingController(text: d?.hargaTiket ?? '');
    _fasilitasCtrl = TextEditingController(text: d?.fasilitas ?? '');
    _selectedKategori = d?.idKategori;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<KategoriProvider>(context, listen: false).loadKategori();
    });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _alamatCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _jamCtrl.dispose();
    _hargaCtrl.dispose();
    _fasilitasCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMainImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (picked != null) setState(() => _mainImage = File(picked.path));
  }

  Future<void> _pickGaleriImages() async {
    final picked = await ImagePicker().pickMultiImage(maxWidth: 1200);
    if (picked.isNotEmpty) {
      setState(() => _galeriImages.addAll(picked.map((x) => File(x.path))));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori'), backgroundColor: AppTheme.errorColor),
      );
      return;
    }

    final fields = {
      'id_kategori': _selectedKategori.toString(),
      'nama_destinasi': _namaCtrl.text,
      'deskripsi': _deskripsiCtrl.text,
      'alamat': _alamatCtrl.text,
      'latitude': _latCtrl.text,
      'longitude': _lngCtrl.text,
      'jam_operasional': _jamCtrl.text,
      'harga_tiket': _hargaCtrl.text,
      'fasilitas': _fasilitasCtrl.text,
    };

    final provider = Provider.of<DestinasiProvider>(context, listen: false);
    bool success;

    if (isEditing) {
      success = await provider.updateDestinasi(widget.destinasi!.idDestinasi,
          fields: fields, gambar: _mainImage, galeri: _galeriImages.isNotEmpty ? _galeriImages : null);
    } else {
      success = await provider.createDestinasi(
          fields: fields, gambar: _mainImage, galeri: _galeriImages.isNotEmpty ? _galeriImages : null);
    }

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isEditing ? 'Destinasi diperbarui' : 'Destinasi ditambahkan'),
        backgroundColor: AppTheme.successColor,
      ));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Destinasi' : 'Tambah Destinasi'),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.primaryGradient)),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(controller: _namaCtrl, label: 'Nama Destinasi', hint: 'Masukkan nama',
                  validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 16),
              // Kategori dropdown
              const Text('Kategori', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Consumer<KategoriProvider>(
                builder: (context, katProvider, _) {
                  return DropdownButtonFormField<int>(
                    initialValue: _selectedKategori,
                    items: katProvider.kategoriList.map((k) {
                      return DropdownMenuItem(value: k.idKategori, child: Text(k.namaKategori));
                    }).toList(),
                    onChanged: (v) => _selectedKategori = v,
                    decoration: const InputDecoration(hintText: 'Pilih kategori'),
                  );
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(controller: _deskripsiCtrl, label: 'Deskripsi', hint: 'Masukkan deskripsi', maxLines: 4),
              const SizedBox(height: 16),
              CustomTextField(controller: _alamatCtrl, label: 'Alamat', hint: 'Masukkan alamat lengkap'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: CustomTextField(controller: _latCtrl, label: 'Latitude', keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: CustomTextField(controller: _lngCtrl, label: 'Longitude', keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(controller: _jamCtrl, label: 'Jam Operasional', hint: '08:00 - 17:00'),
              const SizedBox(height: 16),
              CustomTextField(controller: _hargaCtrl, label: 'Harga Tiket', hint: 'Rp 10.000'),
              const SizedBox(height: 16),
              CustomTextField(controller: _fasilitasCtrl, label: 'Fasilitas', hint: 'Parkir, Toilet, Warung (pisahkan dengan koma)'),
              const SizedBox(height: 20),
              // Main Image
              const Text('Gambar Utama', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickMainImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: _mainImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          child: Image.file(_mainImage!, fit: BoxFit.cover, width: double.infinity),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 40, color: AppTheme.textLight),
                            SizedBox(height: 8),
                            Text('Pilih gambar utama', style: TextStyle(color: AppTheme.textLight)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
              // Galeri
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Galeri Foto', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  TextButton.icon(
                    onPressed: _pickGaleriImages,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              if (_galeriImages.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _galeriImages.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Container(
                            width: 100,
                            margin: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(_galeriImages[index], fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 12,
                            child: GestureDetector(
                              onTap: () => setState(() => _galeriImages.removeAt(index)),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(color: AppTheme.errorColor, shape: BoxShape.circle),
                                child: const Icon(Icons.close, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 30),
              Consumer<DestinasiProvider>(
                builder: (context, provider, _) {
                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : _submit,
                      child: provider.isLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text(isEditing ? 'Simpan Perubahan' : 'Tambah Destinasi', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
