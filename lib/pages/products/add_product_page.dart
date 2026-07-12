import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/product.dart';
import '../../services/product_service.dart';
import '../../theme/app_theme.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'Makanan';
  String? _nameError;
  String? _priceError;
  String? _stockError;
  String? _descError;
  bool _isLoading = false;

  static const _categories = ['Makanan', 'Minuman', 'Pakaian', 'Elektronik', 'Jasa', 'Lainnya'];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _nameError = null;
      _priceError = null;
      _stockError = null;
      _descError = null;
    });

    final name = _nameController.text.trim();
    final description = _descController.text.trim();
    final price = int.tryParse(_priceController.text.trim());
    final stock = int.tryParse(_stockController.text.trim());

    if (name.isEmpty) { setState(() => _nameError = "Nama produk wajib diisi"); return; }
    if (price == null || price <= 0) { setState(() => _priceError = "Harga harus lebih dari 0"); return; }
    if (stock == null || stock < 0) { setState(() => _stockError = "Jumlah tidak boleh negatif"); return; }
    if (description.isEmpty) { setState(() => _descError = "Deskripsi wajib diisi"); return; }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final product = Product(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ownerId: user.uid,
        name: name,
        description: description,
        category: _category,
        price: price,
        stock: stock,
        imageUrl: "",
        createdAt: DateTime.now(),
      );

      await ProductService.instance.addProduct(product);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk berhasil ditambahkan"), backgroundColor: Colors.green),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Produk"), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 170,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                color: AppColors.border.withValues(alpha: 0.25),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 50, color: AppColors.textSecondary),
                  SizedBox(height: 10),
                  Text("Upload Foto (Segera Hadir)", style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Nama Produk", prefixIcon: const Icon(Icons.inventory_2_outlined), errorText: _nameError),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: "Kategori", prefixIcon: Icon(Icons.category_outlined)),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Harga", prefixText: "Rp ", prefixIcon: const Icon(Icons.attach_money), errorText: _priceError),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Jumlah Stok", prefixIcon: const Icon(Icons.inventory), errorText: _stockError),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(labelText: "Deskripsi", errorText: _descError),
            ),
            const SizedBox(height: 30),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Simpan Produk"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
