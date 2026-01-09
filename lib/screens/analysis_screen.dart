import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
import '../models/wallet_model.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  int? _selectedWalletId;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    final groupedData = provider.getExpenseByCategory(
      walletId: _selectedWalletId,
    );

    final double totalFiltered = groupedData.values.fold(
      0,
      (sum, item) => sum + item,
    );

    final List<Color> colors = [
      Colors.red,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.green,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.teal.withValues(alpha: 0.05),
            child: Row(
              children: [
                const Icon(Icons.filter_list, color: Colors.teal),
                const SizedBox(width: 10),
                const Text(
                  "Filter Wallet:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int?>(
                        value: _selectedWalletId,
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text("Semua Wallet"),
                          ),
                          ...provider.wallets.map((WalletModel w) {
                            return DropdownMenuItem<int?>(
                              value: w.id,
                              child: Text(w.name),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedWalletId = val;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: groupedData.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.pie_chart_outline,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text("Tidak ada pengeluaran di wallet ini"),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          "Total: Rp ${totalFiltered.toInt()}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          height: 250,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                              sections: groupedData.entries
                                  .toList()
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                    int idx = entry.key;
                                    // String catName = entry.value.key;
                                    double amount = entry.value.value;

                                    final percent =
                                        (amount / totalFiltered * 100)
                                            .toStringAsFixed(1);

                                    return PieChartSectionData(
                                      color: colors[idx % colors.length],
                                      value: amount,
                                      title: '$percent%',
                                      radius: 50,
                                      titleStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    );
                                  })
                                  .toList(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Expanded(
                          child: ListView.builder(
                            itemCount: groupedData.length,
                            itemBuilder: (context, index) {
                              final entry = groupedData.entries.toList()[index];
                              return ListTile(
                                visualDensity: VisualDensity.compact,
                                leading: CircleAvatar(
                                  backgroundColor:
                                      colors[index % colors.length],
                                  radius: 8,
                                ),
                                title: Text(entry.key),
                                trailing: Text("Rp ${entry.value.toInt()}"),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
