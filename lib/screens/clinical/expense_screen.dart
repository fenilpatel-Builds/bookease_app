import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/clinical_models.dart';
import '../../services/app_store.dart';

class ExpenseScreen extends StatelessWidget {
  final AppStore store;

  const ExpenseScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store.s;
    final netProfit = store.totalCollectedAll - store.totalExpensesAll;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.expensesTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        onPressed: () => _addExpenseSheet(context),
        icon: const Icon(Icons.add),
        label: Text(s.addExpense),
      ),
      body: AnimatedBuilder(
        animation: store,
        builder: (_, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
          children: [
            Row(
              children: [
                Expanded(
                  child: _LedgerCard(
                    label: s.totalExpense,
                    value: '₹${store.totalExpensesAll.toStringAsFixed(0)}',
                    color: AppTheme.danger,
                    bg: AppTheme.dangerBg,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LedgerCard(
                    label: s.netProfit,
                    value: '₹${netProfit.toStringAsFixed(0)}',
                    color: netProfit >= 0 ? AppTheme.success : AppTheme.danger,
                    bg: netProfit >= 0 ? AppTheme.successBg : AppTheme.dangerBg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (store.expenses.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No expenses recorded yet.'),
                ),
              )
            else
              ...store.expenses.map(
                (e) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.dangerBg,
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: AppTheme.danger,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      e.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${e.category} • ${e.paymentMode} • ${DateFormat('dd MMM yyyy').format(e.date)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '-₹${e.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.danger,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => store.deleteExpense(e.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _addExpenseSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    var category = 'Consumables';
    var mode = 'UPI';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Clinic Expense',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Expense Title (e.g. Lab Crown Bill)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (₹)'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(
                          value: 'Consumables',
                          child: Text('Consumables'),
                        ),
                        DropdownMenuItem(
                          value: 'Lab Fee',
                          child: Text('Lab Fee'),
                        ),
                        DropdownMenuItem(value: 'Rent', child: Text('Rent')),
                        DropdownMenuItem(
                          value: 'Salary',
                          child: Text('Salary'),
                        ),
                        DropdownMenuItem(value: 'Misc', child: Text('Misc')),
                      ],
                      onChanged: (v) {
                        if (v != null) setSheetState(() => category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: mode,
                      decoration: const InputDecoration(labelText: 'Paid Via'),
                      items: const [
                        DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                        DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                        DropdownMenuItem(value: 'Card', child: Text('Card')),
                      ],
                      onChanged: (v) {
                        if (v != null) setSheetState(() => mode = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                  if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                  store.addExpense(
                    ExpenseEntry(
                      id: 'e_${DateTime.now().millisecondsSinceEpoch}',
                      title: titleCtrl.text.trim(),
                      category: category,
                      amount: amt,
                      date: DateTime.now(),
                      paymentMode: mode,
                    ),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text('Save Expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LedgerCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _LedgerCard({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
