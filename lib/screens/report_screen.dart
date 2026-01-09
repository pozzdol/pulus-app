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
              headerDecoration: const pw.BoxDecoration(color: PdfColors.black),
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
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text(
          "Laporan & Export",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF2F2F7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.black),
            tooltip: "Download PDF",
            onPressed: filteredList.isEmpty
                ? null
                : () => _exportPdf(filteredList, provider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Period
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  color: Colors.black54,
                  size: 20,
                ),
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
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFilter,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down),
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

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          "Pemasukan",
                          totalIn,
                          Colors.green,
                          Icons.arrow_downward_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          "Pengeluaran",
                          totalOut,
                          Colors.redAccent,
                          Icons.arrow_upward_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Net Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Selisih (Bersih)",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          formatRupiah(totalIn - totalOut),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: (totalIn - totalOut) >= 0
                                ? Colors.black
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Transaction List Header
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Rincian Transaksi",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  filteredList.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Text(
                            "Tidak ada data pada periode ini.",
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ListView.separated(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: filteredList.length,
                            separatorBuilder: (context, index) =>
                                const Divider(height: 1, indent: 60),
                            itemBuilder: (context, index) {
                              final tx = filteredList[index];
                              final cat = provider.categories.firstWhere(
                                (c) => c.id == tx.categoryId,
                                orElse: () => CategoryModel(name: '?', type: 0),
                              );
                              final wallet = provider.wallets.firstWhere(
                                (w) => w.id == tx.walletId,
                                orElse: () => WalletModel(name: 'Unknown'),
                              );

                              return ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    DateFormat(
                                      'dd\nMM',
                                    ).format(DateTime.parse(tx.date)),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  tx.description.isEmpty
                                      ? cat.name
                                      : tx.description,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  "${cat.name} • ${wallet.name}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                trailing: Text(
                                  formatRupiah(tx.amount),
                                  style: TextStyle(
                                    color: cat.type == 1
                                        ? Colors.green
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    double value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
