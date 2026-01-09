import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String _selectedFilter = 'Bulan Ini';
  final List<String> _filterOptions = [
    'Hari Ini',
    '7 Hari Terakhir',
    '30 Hari Terakhir',
    'Bulan Ini',
    'Tahun Ini',
    'Semua',
  ];

  String formatRupiah(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  List<TransactionModel> _getFilteredData(List<TransactionModel> allData) {
    DateTime now = DateTime.now();
    DateTime start;
    DateTime end = now;

    switch (_selectedFilter) {
      case 'Hari Ini':
        start = DateTime(now.year, now.month, now.day);
        break;
      case '7 Hari Terakhir':
        start = now.subtract(const Duration(days: 7));
        break;
      case '30 Hari Terakhir':
        start = now.subtract(const Duration(days: 30));
        break;
      case 'Bulan Ini':
        start = DateTime(now.year, now.month, 1);
        break;
      case 'Tahun Ini':
        start = DateTime(now.year, 1, 1);
        break;
      case 'Semua':
        return allData;
      default:
        start = DateTime(now.year, now.month, 1);
    }

    return allData.where((tx) {
      DateTime txDate = DateTime.parse(tx.date);
      return txDate.isAfter(start.subtract(const Duration(seconds: 1))) &&
          txDate.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  Future<void> _exportPdf(
    List<TransactionModel> data,
    TransactionProvider provider,
  ) async {
    final doc = pw.Document();

    double totalMasuk = 0;
    double totalKeluar = 0;

    final tableData = data.map((tx) {
      final cat = provider.categories.firstWhere((c) => c.id == tx.categoryId);
      final wallet = provider.wallets.firstWhere(
        (w) => w.id == tx.walletId,
        orElse: () => WalletModel(name: '-'),
      );

      if (cat.type == 1) {
        totalMasuk += tx.amount;
      } else {
        totalKeluar += tx.amount;
      }

      return [
        DateFormat('dd/MM/yy').format(DateTime.parse(tx.date)),
        tx.description.isEmpty ? cat.name : tx.description,
        wallet.name,
        cat.type == 1 ? formatRupiah(tx.amount) : '-',
        cat.type == 2 ? formatRupiah(tx.amount) : '-',
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Laporan Keuangan',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Periode: $_selectedFilter',
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(border: pw.Border.all()),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Column(
                    children: [
                      pw.Text("Total Pemasukan"),
                      pw.Text(
                        formatRupiah(totalMasuk),
                        style: pw.TextStyle(color: PdfColors.green),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text("Total Pengeluaran"),
                      pw.Text(
                        formatRupiah(totalKeluar),
                        style: pw.TextStyle(color: PdfColors.red),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text("Selisih (Net)"),
                      pw.Text(
                        formatRupiah(totalMasuk - totalKeluar),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            pw.TableHelper.fromTextArray(
              headers: ['Tgl', 'Ket', 'Wallet', 'Masuk', 'Keluar'],
              data: tableData,
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.teal),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(width: 0.5, color: PdfColors.grey300),
                ),
              ),
              cellAlignment: pw.Alignment.centerLeft,
              cellAlignments: {
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
              },
            ),

            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Text(
                  "Dicetak pada: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}",
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey,
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Laporan_Keuangan_$_selectedFilter',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    final filteredList = _getFilteredData(provider.transactions);

    double totalIn = 0;
    double totalOut = 0;
    for (var tx in filteredList) {
      final cat = provider.categories.firstWhere(
        (c) => c.id == tx.categoryId,
        orElse: () => CategoryModel(name: '?', type: 0),
      );
      if (cat.type == 1) {
        totalIn += tx.amount;
      }
      if (cat.type == 2) {
        totalOut += tx.amount;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan & Export"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // Tombol PDF di AppBar
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: "Download PDF",
            onPressed: filteredList.isEmpty
                ? null
                : () => _exportPdf(filteredList, provider),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.teal),
                const SizedBox(width: 10),
                const Text(
                  "Periode:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFilter,
                        isExpanded: true,
                        items: _filterOptions.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedFilter = val);
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard("Masuk", totalIn, Colors.green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard("Keluar", totalOut, Colors.red),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Selisih (Bersih)",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  formatRupiah(totalIn - totalOut),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: (totalIn - totalOut) >= 0 ? Colors.teal : Colors.red,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 30),

          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text("Tidak ada data pada periode ini."))
                : ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final tx = filteredList[index];
                      final cat = provider.categories.firstWhere(
                        (c) => c.id == tx.categoryId,
                      );
                      final wallet = provider.wallets.firstWhere(
                        (w) => w.id == tx.walletId,
                        orElse: () => WalletModel(name: 'Unknown'),
                      );

                      return ListTile(
                        dense: true,
                        leading: Text(
                          DateFormat('dd/MM').format(DateTime.parse(tx.date)),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        title: Text(
                          tx.description.isEmpty ? cat.name : tx.description,
                        ),
                        subtitle: Text(
                          "${cat.name} • ${wallet.name}",
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          formatRupiah(tx.amount),
                          style: TextStyle(
                            color: cat.type == 1 ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(value),
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
