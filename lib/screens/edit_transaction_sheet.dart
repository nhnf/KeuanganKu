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

class EditTransactionSheet extends StatefulWidget {
  final Transaction transaction;

  const EditTransactionSheet({super.key, required this.transaction});

  @override
  State<EditTransactionSheet> createState() => _EditTransactionSheetState();
}

class _EditTransactionSheetState extends State<EditTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;

  late TransactionType _selectedType;
  late DateTime _selectedDate;
  String? _selectedAccountId;
  String? _selectedCategoryId;
  XFile? _selectedImage;

  // Store original values for balance recalculation
  late double _originalAmount;
  late TransactionType _originalType;
  late String? _originalAccountId;

  @override
  void initState() {
    super.initState();
    // Initialize with existing transaction data
    _titleController = TextEditingController(text: widget.transaction.title);
    _amountController = TextEditingController(
      text: widget.transaction.amount.toStringAsFixed(0),
    );
    _selectedType = widget.transaction.type;
    _selectedDate = widget.transaction.date;
    _selectedAccountId = widget.transaction.accountId;

    // Store original values
    _originalAmount = widget.transaction.amount;
    _originalType = widget.transaction.type;
    _originalAccountId = widget.transaction.accountId;

    // Find category ID by name
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryProvider = Provider.of<CategoryProvider>(
        context,
        listen: false,
      );
      final matchingCategory = categoryProvider.categories.firstWhere(
        (c) => c.name == widget.transaction.category,
        orElse: () => categoryProvider.categories.first,
      );
      setState(() {
        _selectedCategoryId = matchingCategory.id;
      });
    });

    if (widget.transaction.attachmentPath != null) {
      _selectedImage = XFile(widget.transaction.attachmentPath!);
    }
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

      final categoryProvider = Provider.of<CategoryProvider>(
        context,
        listen: false,
      );
      final category = categoryProvider.categories.firstWhere(
        (c) => c.id == _selectedCategoryId,
      );

      final accountProvider = Provider.of<AccountProvider>(
        context,
        listen: false,
      );

      // Reverse the original transaction effect on the old account
      if (_originalAccountId != null) {
        try {
          final oldAccount = accountProvider.accounts.firstWhere(
            (a) => a.id == _originalAccountId,
          );
          if (_originalType == TransactionType.income) {
            oldAccount.initialBalance -= _originalAmount;
          } else if (_originalType == TransactionType.expense) {
            oldAccount.initialBalance += _originalAmount;
          }
          await accountProvider.updateAccount(oldAccount);
        } catch (e) {
          // Old account might have been deleted
        }
      }

      // Apply new transaction effect on the new account
      if (_selectedAccountId != null) {
        final newAccount = accountProvider.accounts.firstWhere(
          (a) => a.id == _selectedAccountId,
        );
        if (_selectedType == TransactionType.income) {
          newAccount.initialBalance += amount;
        } else if (_selectedType == TransactionType.expense) {
          newAccount.initialBalance -= amount;
        }
        await accountProvider.updateAccount(newAccount);
      }

      // Update transaction
      widget.transaction.title = _titleController.text;
      widget.transaction.amount = amount;
      widget.transaction.date = _selectedDate;
      widget.transaction.type = _selectedType;
      widget.transaction.category = category.name;
      widget.transaction.accountId = _selectedAccountId;
      widget.transaction.attachmentPath = _selectedImage?.path;

      await Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).updateTransaction(widget.transaction);

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
    final accountProvider = Provider.of<AccountProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);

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
                "Edit Transaksi",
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
                    _selectedCategoryId = null;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color>((
                    states,
                  ) {
                    if (states.contains(WidgetState.selected)) {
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

              // Category Selector
              DropdownButtonFormField<String>(
                value:
                    availableCategories.any((c) => c.id == _selectedCategoryId)
                    ? _selectedCategoryId
                    : null,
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
                child: const Text("Simpan Perubahan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
