import 'package:flutter/material.dart';
import '../../repositories/menu_repository.dart';
import '../../models/menu_item.dart';

class AdminAddEditMenuItem extends StatefulWidget {
  final MenuItem? item;

  const AdminAddEditMenuItem({super.key, this.item});

  @override
  State<AdminAddEditMenuItem> createState() => _AdminAddEditMenuItemState();
}

class _AdminAddEditMenuItemState extends State<AdminAddEditMenuItem> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _categoryController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _preparationTimeController = TextEditingController();
  
  bool _isAvailable = true;
  bool _isVegetarian = false;
  bool _isSpicy = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _nameController.text = widget.item!.name;
      _descriptionController.text = widget.item!.description;
      _priceController.text = widget.item!.price.toString();
      _imageUrlController.text = widget.item!.imageUrl;
      _categoryController.text = widget.item!.category;
      _ingredientsController.text = widget.item!.ingredients.join(', ');
      _preparationTimeController.text = widget.item!.preparationTime.toString();
      _isAvailable = widget.item!.isAvailable;
      _isVegetarian = widget.item!.isVegetarian;
      _isSpicy = widget.item!.isSpicy;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _categoryController.dispose();
    _ingredientsController.dispose();
    _preparationTimeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final ingredients = _ingredientsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final item = MenuItem(
        itemId: widget.item?.itemId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        description: _descriptionController.text,
        category: _categoryController.text,
        price: double.tryParse(_priceController.text) ?? 0,
        imageUrl: _imageUrlController.text,
        ingredients: ingredients,
        isVegetarian: _isVegetarian,
        isSpicy: _isSpicy,
        preparationTime: int.tryParse(_preparationTimeController.text) ?? 0,
        isAvailable: _isAvailable,
        createdAt: widget.item?.createdAt ?? DateTime.now(),
      );

      if (widget.item != null) {
        await MenuRepository().updateMenuItem(item);
      } else {
        await MenuRepository().addMenuItem(item);
      }

      if (mounted) {
        // Hiển thị thông báo thành công trước
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.item != null 
                        ? "✅ Đã cập nhật món ăn thành công!" 
                        : "✅ Đã thêm món ăn mới thành công!",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Đợi một chút rồi mới đóng
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item != null ? "Sửa Món Ăn" : "Thêm Món Ăn Mới"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Tên món ăn *"),
                validator: (value) => value?.isEmpty ?? true ? "Vui lòng nhập tên món" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Mô tả *"),
                maxLines: 3,
                validator: (value) => value?.isEmpty ?? true ? "Vui lòng nhập mô tả" : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: "Giá (VNĐ) *"),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return "Vui lòng nhập giá";
                        if (double.tryParse(value!) == null) return "Giá không hợp lệ";
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _categoryController,
                      decoration: const InputDecoration(labelText: "Danh mục *"),
                      validator: (value) => value?.isEmpty ?? true ? "Vui lòng nhập danh mục" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: "URL ảnh"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ingredientsController,
                decoration: const InputDecoration(
                  labelText: "Nguyên liệu (cách nhau bởi dấu phẩy)",
                  hintText: "Ví dụ: Thịt bò, Hành lá, Nước dùng",
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _preparationTimeController,
                decoration: const InputDecoration(labelText: "Thời gian chế biến (phút)"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text("Còn món"),
                value: _isAvailable,
                onChanged: (value) => setState(() => _isAvailable = value),
              ),
              SwitchListTile(
                title: const Text("Món chay"),
                value: _isVegetarian,
                onChanged: (value) => setState(() => _isVegetarian = value),
              ),
              SwitchListTile(
                title: const Text("Món cay"),
                value: _isSpicy,
                onChanged: (value) => setState(() => _isSpicy = value),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.item != null ? "CẬP NHẬT" : "THÊM MỚI"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

