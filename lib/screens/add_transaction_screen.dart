import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _selectedType = 2;
  CategoryModel? _selectedCategory;
  WalletModel? _selectedWallet;

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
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
      final newTx = TransactionModel(
        description: _descController.text,
        amount: int.parse(_amountController.text),
        date: _selectedDate.toIso8601String(),
        categoryId: _selectedCategory!.id!,
        walletId: _selectedWallet!.id!,
      );

      Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).addTransaction(newTx);
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi Kategori dan Wallet!')),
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
      appBar: AppBar(
        title: const Text('Tambah Transaksi'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedType = 2;
                          _selectedCategory = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedType == 2
                                ? Colors.red
                                : Colors.grey[200],
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(8),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "Pengeluaran",
                              style: TextStyle(
                                color: _selectedType == 2
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedType == 1
                                ? Colors.green
                                : Colors.grey[200],
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(8),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              "Pemasukan",
                              style: TextStyle(
                                color: _selectedType == 1
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    if (val == null || val.isEmpty)
                      return 'Jumlah tidak boleh kosong';
                    if (int.tryParse(val) == null) return 'Harus berupa angka';
                    return null;
                  },
                ),

                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (Opsional)',
                  ),
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<WalletModel>(
                  decoration: const InputDecoration(
                    labelText: 'Pilih Sumber Dana (Wallet)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(
                      Icons.account_balance_wallet,
                      color: Colors.teal,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                  ),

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
                  validator: (val) => val == null ? 'Wajib pilih wallet' : null,
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<CategoryModel>(
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  value: _selectedCategory,
                  items: filteredCategories.map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat.name));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCategory = val;
                    });
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tanggal: ${DateFormat('dd MMM yyyy').format(_selectedDate)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: _presentDatePicker,
                      child: const Text(
                        'Pilih Tanggal',
                        style: TextStyle(color: Colors.teal),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _saveTransaction,
                  child: const Text(
                    'SIMPAN TRANSAKSI',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
