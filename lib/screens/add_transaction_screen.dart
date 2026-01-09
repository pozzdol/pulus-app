import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transactionToEdit;

  const AddTransactionScreen({super.key, this.transactionToEdit});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _selectedType = 2; // 2 = Pengeluaran, 1 = Pemasukan
  CategoryModel? _selectedCategory;
  WalletModel? _selectedWallet;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.transactionToEdit != null) {
      final tx = widget.transactionToEdit!;
      _amountController.text = tx.amount.toString();
      _descController.text = tx.description;
      _selectedDate = DateTime.parse(tx.date);
      // Note: Category and Wallet selection depends on Provider data which might
      // not be ready immediately if we relied solely on local state, but since
      // we are inside build with Provider, we just need to match IDs.
      // However, we need to defer setting the initial category/wallet object
      // until we have the list from provider, or just rely on the IDs if we store them.
      // Simplify by doing it in didChangeDependencies or build if needed,
      // but typically we can try to find them if provider is already loaded.
      // For now, we'll try to set them in `didChangeDependencies` or just logic inside build.
    }
  }

  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      if (widget.transactionToEdit != null) {
        final provider = Provider.of<TransactionProvider>(
          context,
          listen: false,
        );
        final tx = widget.transactionToEdit!;

        // Find Category
        try {
          _selectedCategory = provider.categories.firstWhere(
            (cat) => cat.id == tx.categoryId,
          );
          _selectedType = _selectedCategory!.type;
        } catch (e) {
          // If category deleted?
        }

        // Find Wallet
        try {
          _selectedWallet = provider.wallets.firstWhere(
            (w) => w.id == tx.walletId,
          );
        } catch (e) {
          // If wallet deleted?
        }
      }
      _isInit = false;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  void _saveTransaction() {
    if (_formKey.currentState!.validate() &&
        _selectedCategory != null &&
        _selectedWallet != null) {
      final txData = TransactionModel(
        id: widget.transactionToEdit?.id, // ID null if new
        description: _descController.text,
        amount: int.parse(_amountController.text),
        date: _selectedDate.toIso8601String(),
        categoryId: _selectedCategory!.id!,
        walletId: _selectedWallet!.id!,
      );

      final provider = Provider.of<TransactionProvider>(context, listen: false);

      if (widget.transactionToEdit != null) {
        provider.updateTransaction(txData);
      } else {
        provider.addTransaction(txData);
      }

      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mohon lengkapi Kategori dan Wallet!'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    final filteredCategories = provider.categories
        .where((cat) => cat.type == _selectedType)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Text(
          widget.transactionToEdit != null
              ? 'Edit Transaksi'
              : 'Tambah Transaksi',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF2F2F7),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Custom Segmented Control
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedType = 2;
                            _selectedCategory = null;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedType == 2
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _selectedType == 2
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: const Center(
                              child: Text(
                                "Pengeluaran",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedType = 1;
                            _selectedCategory = null;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedType == 1
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _selectedType == 1
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: const Center(
                              child: Text(
                                "Pemasukan",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Amount Input
                _buildInputSection(
                  label: "Jumlah",
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      prefixText: "Rp ",
                      border: InputBorder.none,
                      hintText: "0",
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty)
                        return 'Jumlah tidak boleh kosong';
                      if (int.tryParse(val) == null)
                        return 'Harus berupa angka';
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Description Input
                _buildInputSection(
                  label: "Keterangan",
                  child: TextFormField(
                    controller: _descController,
                    style: const TextStyle(fontSize: 16),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Makan siang, bensin, dll",
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Wallet Selector
                _buildInputSection(
                  label: "Sumber Dana",
                  child: DropdownButtonFormField<WalletModel>(
                    decoration: const InputDecoration(border: InputBorder.none),
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    hint: const Text("Pilih Wallet"),
                    value: _selectedWallet,
                    items: provider.wallets.map((wallet) {
                      return DropdownMenuItem(
                        value: wallet,
                        child: Text(wallet.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedWallet = val;
                      });
                    },
                    validator: (val) =>
                        val == null ? 'Wajib pilih wallet' : null,
                  ),
                ),

                const SizedBox(height: 16),

                // Category Selector
                _buildInputSection(
                  label: "Kategori",
                  child: DropdownButtonFormField<CategoryModel>(
                    decoration: const InputDecoration(border: InputBorder.none),
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    hint: const Text("Pilih Kategori"),
                    value: _selectedCategory,
                    items: filteredCategories.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedCategory = val;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Date Picker
                GestureDetector(
                  onTap: _presentDatePicker,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Tanggal",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          DateFormat('dd MMM yyyy').format(_selectedDate),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Save Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    shadowColor: Colors.black.withValues(alpha: 0.2),
                    elevation: 5,
                  ),
                  onPressed: _saveTransaction,
                  child: Text(
                    widget.transactionToEdit != null
                        ? 'Simpan Perubahan'
                        : 'Simpan Transaksi',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection({required String label, required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
