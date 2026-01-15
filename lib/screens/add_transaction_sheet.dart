import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../providers/transaction_provider.dart';
import '../providers/account_provider.dart';
import '../providers/category_provider.dart';
import '../theme/colors.dart';

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  DateTime _selectedDate = DateTime.now();
  String? _selectedAccountId;
  String? _selectedCategoryId; // Store ID
  XFile? _selectedImage;

  @override
  void initState() {
    super.initState();
    // Pre-select first account if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountProvider = Provider.of<AccountProvider>(
        context,
        listen: false,
      );
      if (accountProvider.accounts.isNotEmpty) {
        setState(() {
          _selectedAccountId = accountProvider.accounts.first.id;
        });
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      // Basic validation for Selectors
      if (_selectedAccountId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Harap pilih Akun"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (_selectedCategoryId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Harap pilih Kategori"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      String cleanAmount = _amountController.text
          .replaceAll('.', '')
          .replaceAll(',', '.');
      final amount = double.tryParse(cleanAmount);

      if (amount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Format angka tidak valid"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Find Category Name for fallback/display
      final categoryProvider = Provider.of<CategoryProvider>(
        context,
        listen: false,
      );
      final category = categoryProvider.categories.firstWhere(
        (c) => c.id == _selectedCategoryId,
      ); // Unsafe if not found? Validated above.

      final newTx = Transaction(
        title: _titleController.text,
        amount: amount,
        date: _selectedDate,
        type: _selectedType,
        category: category.name, // Keeping the string for now as per model
        accountId: _selectedAccountId,
        attachmentPath: _selectedImage?.path,
      );

      // Save Transaction
      await Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).addTransaction(newTx);

      // Update Account Balance
      if (_selectedAccountId != null) {
        final accountProvider = Provider.of<AccountProvider>(
          context,
          listen: false,
        );
        final account = accountProvider.accounts.firstWhere(
          (a) => a.id == _selectedAccountId,
        );

        if (_selectedType == TransactionType.income) {
          account.initialBalance += amount;
        } else {
          account.initialBalance -= amount;
        }
        await accountProvider.updateAccount(account);
      }

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
    final accountProvider = Provider.of<AccountProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);

    // Filter categories by type
    final availableCategories = _selectedType == TransactionType.expense
        ? categoryProvider.expenseCategories
        : categoryProvider.incomeCategories;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Tambah Transaksi",
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Account Selector
              DropdownButtonFormField<String>(
                value: _selectedAccountId,
                items: accountProvider.accounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc.id,
                    child: Row(
                      children: [
                        Icon(
                          IconData(
                            acc.iconCodePoint,
                            fontFamily: 'MaterialIcons',
                          ),
                          color: Color(acc.color),
                        ),
                        const SizedBox(width: 8),
                        Text(acc.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedAccountId = val),
                decoration: const InputDecoration(
                  labelText: "Akun",
                  filled: true,
                  prefixIcon: Icon(Icons.account_balance_wallet),
                ),
              ),

              const SizedBox(height: 16),

              // Type Selector
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text("Masuk"),
                  ),
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text("Keluar"),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (Set<TransactionType> newSelection) {
                  setState(() {
                    _selectedType = newSelection.first;
                    _selectedCategoryId = null; // Reset category on type change
                  });
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.resolveWith<Color>((
                    states,
                  ) {
                    if (states.contains(MaterialState.selected)) {
                      return _selectedType == TransactionType.income
                          ? AppColors.successGreen.withOpacity(0.8)
                          : AppColors.errorRed.withOpacity(0.8);
                    }
                    return AppColors.surfaceDark;
                  }),
                ),
              ),

              const SizedBox(height: 16),

              // Amount
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Jumlah (Rp)",
                  filled: true,
                  prefixText: "Rp ",
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                validator: (value) =>
                    value!.isEmpty ? "Harap isi jumlah" : null,
              ),

              const SizedBox(height: 12),

              // Category Selector (Dynamic)
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                items: availableCategories.map((cat) {
                  return DropdownMenuItem(
                    value: cat.id,
                    child: Row(
                      children: [
                        Icon(
                          IconData(
                            cat.iconCodePoint,
                            fontFamily: 'MaterialIcons',
                          ),
                          color: Color(cat.color),
                        ),
                        const SizedBox(width: 8),
                        Text(cat.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedCategoryId = val),
                decoration: const InputDecoration(
                  labelText: "Kategori",
                  filled: true,
                  prefixIcon: Icon(Icons.category),
                ),
                validator: (val) => val == null ? "Pilih kategori" : null,
              ),

              const SizedBox(height: 12),

              // Description
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Keterangan",
                  filled: true,
                  icon: Icon(Icons.edit_note),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Harap isi keterangan" : null,
              ),

              const SizedBox(height: 12),

              // Date Picker
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Tanggal",
                    filled: true,
                    icon: Icon(Icons.calendar_today),
                  ),
                  child: Text(dateFormat.format(_selectedDate)),
                ),
              ),

              const SizedBox(height: 12),

              // Attachment
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedImage == null
                          ? "Belum ada foto"
                          : "Foto terpilih",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    tooltip: "Foto Struk",
                  ),
                  IconButton(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    tooltip: "Pilih dari Galeri",
                  ),
                ],
              ),
              if (_selectedImage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_selectedImage!.path),
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _submit,
                child: const Text("Simpan Transaksi"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
