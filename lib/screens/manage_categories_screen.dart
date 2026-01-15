import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/category_provider.dart';
import '../theme/colors.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _showAddEditDialog(
    BuildContext context,
    TransactionType type, {
    Category? category,
  }) {
    final _nameController = TextEditingController(text: category?.name);
    // Simple Icon/Color defaults
    int _selectedIcon = category?.iconCodePoint ?? 0xe532;
    int _selectedColor = category?.color ?? 0xFF2196F3;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: Text(category == null ? 'Tambah Kategori' : 'Edit Kategori'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Kategori',
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Icon & Warna (Placeholder)",
              style: TextStyle(color: Colors.grey),
            ),
            // In a real app, integrate a ColorPicker and IconPicker here
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty) {
                if (category == null) {
                  Provider.of<CategoryProvider>(
                    context,
                    listen: false,
                  ).addCategory(
                    Category(
                      name: _nameController.text,
                      type: type,
                      iconCodePoint: _selectedIcon,
                      color: _selectedColor,
                    ),
                  );
                } else {
                  category.name = _nameController.text;
                  Provider.of<CategoryProvider>(
                    context,
                    listen: false,
                  ).updateCategory(category);
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(List<Category> categories, TransactionType type) {
    if (categories.isEmpty) {
      return Center(
        child: Text("Belum ada kategori", style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (ctx, i) {
        final cat = categories[i];
        return Card(
          color: AppColors.surfaceDark,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(cat.color),
              child: Icon(
                IconData(cat.iconCodePoint, fontFamily: 'MaterialIcons'),
                color: Colors.white,
              ),
            ),
            title: Text(cat.name),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: AppColors.errorRed),
              onPressed: () {
                Provider.of<CategoryProvider>(
                  context,
                  listen: false,
                ).deleteCategory(cat);
              },
            ),
            onTap: () => _showAddEditDialog(context, type, category: cat),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: Consumer<CategoryProvider>(
        builder: (ctx, provider, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildCategoryList(
                provider.expenseCategories,
                TransactionType.expense,
              ),
              _buildCategoryList(
                provider.incomeCategories,
                TransactionType.income,
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final type = _tabController.index == 0
              ? TransactionType.expense
              : TransactionType.income;
          _showAddEditDialog(context, type);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
