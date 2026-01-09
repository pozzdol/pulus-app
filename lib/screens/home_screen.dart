import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import 'add_transaction_screen.dart';
import 'analysis_screen.dart';
import 'category_screen.dart';
import 'manage_wallet_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [const DashboardView(), const AnalysisScreen()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    Provider.of<TransactionProvider>(context, listen: false).loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? 'Dashboard Keuangan' : 'Laporan Analisa',
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 40,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Menu Keuangan',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Kelola Kategori'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const CategoryScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Kelola Wallet'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const ManageWalletScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.summarize),
              title: const Text('Laporan & Export PDF'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const ReportScreen()),
                );
              },
            ),
          ],
        ),
      ),

      // Tampilkan halaman sesuai index tab
      body: _pages[_selectedIndex],

      // Tombol Tambah (Hanya muncul di tab Home)
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddTransactionScreen(),
                  ),
                );
              },
              backgroundColor: Colors.teal,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,

      // --- BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'Analisa',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        onTap: _onItemTapped,
      ),
    );
  }
}

// --- WIDGET DASHBOARD (Pindahan code Home yang lama) ---
class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  String formatRupiah(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final int saldo = provider.totalPemasukan - provider.totalPengeluaran;

        final sortedWallets = List<WalletModel>.from(provider.wallets);
        sortedWallets.sort((a, b) {
          final balanceA = provider.getWalletBalance(a.id!);
          final balanceB = provider.getWalletBalance(b.id!);
          return balanceB.compareTo(balanceA); // Descending (Besar ke Kecil)
        });

        final topWallets = sortedWallets.take(2).toList();

        return Column(
          children: [
            // Kartu Saldo
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "Sisa Saldo Anda",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(saldo),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text(
                            "Pemasukan",
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            formatRupiah(provider.totalPemasukan),
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            "Pengeluaran",
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            formatRupiah(provider.totalPengeluaran),
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: const Text(
                "Dompet Saya",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),

            SizedBox(
              height: 140, // Tinggi area kartu
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // 1. Render Kartu Wallet (Map Top 2)
                  ...topWallets.map((wallet) {
                    final balance = provider.getWalletBalance(wallet.id!);
                    return Container(
                      width: 250, // Lebar kartu
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.teal,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: const Offset(2.0, 2.0),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            wallet.name,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatRupiah(balance.toInt()),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  // 2. Tombol "More" (Lihat Semua)
                  // Logika: Hanya muncul jika wallet > 2
                  if (provider.wallets.length > 2)
                    GestureDetector(
                      onTap: () {
                        // Navigasi ke Manage Wallet (atau page khusus list wallet)
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => const ManageWalletScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: 80,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.arrow_forward, color: Colors.teal),
                            Text("More", style: TextStyle(color: Colors.teal)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // --- BAGIAN B: FILTER TRANSAKSI (CHIPS) ---
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Riwayat Transaksi",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  // Scrollable Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Chip "Semua"
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text("Semua"),
                            selected: provider.homeWalletFilter == null,
                            onSelected: (bool selected) {
                              provider.setHomeWalletFilter(null);
                            },
                          ),
                        ),
                        // Chip per Wallet
                        ...provider.wallets.map((wallet) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(wallet.name),
                              selected: provider.homeWalletFilter == wallet.id,
                              onSelected: (bool selected) {
                                // Toggle logic: kalau diklik lagi, jadi unselect (null)
                                provider.setHomeWalletFilter(
                                  selected ? wallet.id : null,
                                );
                              },
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // List Transaksi
            Expanded(
              child: provider.transactions.isEmpty
                  ? const Center(child: Text("Belum ada transaksi"))
                  : ListView.builder(
                      itemCount: provider.transactions.length,
                      itemBuilder: (context, index) {
                        final tx = provider.transactions[index];
                        final category = provider.categories.firstWhere(
                          (cat) => cat.id == tx.categoryId,
                          orElse: () => CategoryModel(name: '?', type: 0),
                        );
                        final walletName = provider.wallets
                            .firstWhere(
                              (w) => w.id == tx.walletId,
                              orElse: () => WalletModel(name: 'Unknown'),
                            )
                            .name;

                        return Dismissible(
                          key: Key(tx.id.toString()),

                          direction: DismissDirection.endToStart,

                          background: Container(
                            color: Colors.red.shade400,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          confirmDismiss: (direction) {
                            return showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Hapus Transaksi?"),
                                content: const Text(
                                  "Data yang dihapus tidak bisa dikembalikan.",
                                ),
                                actions: [
                                  TextButton(
                                    child: const Text("Batal"),
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(false),
                                  ),
                                  TextButton(
                                    child: const Text(
                                      "Hapus",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(true),
                                  ),
                                ],
                              ),
                            );
                          },

                          onDismissed: (direction) {
                            Provider.of<TransactionProvider>(
                              context,
                              listen: false,
                            ).deleteTransaction(tx.id!);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Transaksi berhasil dihapus'),
                              ),
                            );
                          },

                          child: Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: category.type == 1
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                child: Icon(
                                  category.type == 1
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: category.type == 1
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              title: Text(
                                tx.description.isEmpty
                                    ? category.name
                                    : tx.description,
                              ),
                              subtitle: Row(
                                children: [
                                  Text(
                                    DateFormat(
                                      'dd MMM',
                                    ).format(DateTime.parse(tx.date)),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      walletName, // Tampilkan Wallet
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Text(
                                formatRupiah(tx.amount),
                                style: TextStyle(
                                  color: category.type == 1
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
