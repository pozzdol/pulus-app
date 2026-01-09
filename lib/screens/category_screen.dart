import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
// import '../models/transaction_model.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Kita punya 2 tab
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Kelola Kategori"),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Pengeluaran"),
              Tab(text: "Pemasukan"),
            ],
          ),
        ),
        body: TabBarView(
          children: [_CategoryList(type: 2), _CategoryList(type: 1)],
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final int type;
  const _CategoryList({required this.type});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final categories = provider.categories
            .where((c) => c.type == type)
            .toList();

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              _showAddDialogLocal(context, type);
            },
            backgroundColor: Colors.teal,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade50,
                    child: Text(cat.name[0].toUpperCase()),
                  ),
                  title: Text(cat.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // Logic Hapus
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Hapus Kategori?"),
                          content: const Text(
                            "Kategori ini akan hilang dari pilihan.",
                          ),
                          actions: [
                            TextButton(
                              child: const Text("Batal"),
                              onPressed: () => Navigator.of(ctx).pop(),
                            ),
                            TextButton(
                              child: const Text(
                                "Hapus",
                                style: TextStyle(color: Colors.red),
                              ),
                              onPressed: () {
                                Provider.of<TransactionProvider>(
                                  context,
                                  listen: false,
                                ).deleteCategory(cat.id!);
                                Navigator.of(ctx).pop();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showAddDialogLocal(BuildContext context, int type) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(type == 1 ? "Tambah Pemasukan" : "Tambah Pengeluaran"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: "Nama Kategori",
            hintText: "Cth: Skin Care",
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text("Simpan"),
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                Provider.of<TransactionProvider>(
                  context,
                  listen: false,
                ).addCategory(nameController.text, type);
                Navigator.of(ctx).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
