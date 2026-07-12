import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/product.dart';
import '../../theme/app_theme.dart';
import '../../services/product_service.dart';

class EditProductPage extends StatefulWidget {
  final String id;
  const EditProductPage({super.key, required this.id});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _descController;
  late String _category;
  String? _nameError;
  String? _priceError;
  String? _stockError;
  String? _descError;

  static const _categories = ['Makanan', 'Minuman', 'Pakaian', 'Elektronik', 'Jasa', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    final p = ProductService.instance.getById(widget.id);
    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _stockController = TextEditingController(text: p?.stock.toString() ?? '0');
    _descController = TextEditingController(text: p?.description ?? '');
    _category = p?.category ?? 'Lainnya';
    if (!_categories.contains(_category)) _category = 'Lainnya';
  }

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
    final priceText = _priceController.text.trim();
    final stockText = _stockController.text.trim();
    final description = _descController.text.trim();

    if (name.isEmpty) { setState(() => _nameError = 'Nama produk wajib diisi'); return; }
    if (priceText.isEmpty) { setState(() => _priceError = 'Harga wajib diisi'); return; }
    final price = int.tryParse(priceText);
    if (price == null || price <= 0) { setState(() => _priceError = 'Harga harus lebih dari 0'); return; }
    if (stockText.isEmpty) { setState(() => _stockError = 'Jumlah stok wajib diisi'); return; }
    final stock = int.tryParse(stockText);
    if (stock == null || stock < 0) { setState(() => _stockError = 'Jumlah tidak boleh negatif'); return; }
    if (description.isEmpty) { setState(() => _descError = 'Deskripsi wajib diisi'); return; }

    final old = ProductService.instance.getById(widget.id);
    if (old == null) return;

    final updated = Product(
      id: old.id,
      ownerId: old.ownerId,
      name: name,
      description: description,
      category: _category,
      price: price,
      stock: stock,
      imageUrl: old.imageUrl,
      createdAt: old.createdAt,
    );

    await ProductService.instance.updateProduct(updated);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produk berhasil diperbarui")));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Produk'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.border.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 40, color: AppColors.textSecondary),
                    SizedBox(height: 8),
                    Text('Ganti Foto', style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Nama Produk', prefixIcon: const Icon(Icons.inventory_2_outlined), errorText: _nameError)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori', prefixIcon: Icon(Icons.category_outlined)),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 16),
            TextField(controller: _priceController, decoration: InputDecoration(labelText: 'Harga', prefixText: 'Rp ', prefixIcon: const Icon(Icons.attach_money), errorText: _priceError), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(controller: _stockController, decoration: InputDecoration(labelText: 'Jumlah Stok', prefixIcon: const Icon(Icons.inventory), errorText: _stockError), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(controller: _descController, decoration: InputDecoration(labelText: 'Deskripsi', errorText: _descError), maxLines: 3),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _save, child: const Text('Simpan Perubahan')),
          ],
        ),
      ),
    );
  }
}
