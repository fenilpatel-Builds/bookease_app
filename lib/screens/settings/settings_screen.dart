import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../services/app_store.dart';
import '../clinical/expense_screen.dart';
import '../clinical/recall_screen.dart';
import '../reports/reports_screen.dart';
import '../security/pin_lock_dialog.dart';

class SettingsScreen extends StatelessWidget {
  final AppStore store;

  const SettingsScreen({super.key, required this.store});

  static const _plans = [
    {
      'name': 'Starter',
      'price': '₹499/mo',
      'features': 'Up to 2 doctors • 100 OPD bookings/mo • Local reminders',
    },
    {
      'name': 'Pro',
      'price': '₹999/mo',
      'features': 'Up to 10 doctors • Unlimited bookings • Dual 24h+2h alerts',
    },
    {
      'name': 'Studio',
      'price': '₹1,999/mo',
      'features': 'Multi-branch clinics • Unlimited staff • Custom branding',
    },
  ];

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final s = store.s;
    final closedDayName = _weekdays[(store.closedWeekday - 1).clamp(0, 6)];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.bar_chart_outlined,
                  color: AppTheme.primary,
                ),
                title: Text(
                  s.reports,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Revenue, no-show rate, top treatments & CSV',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (!await PinLockDialog.verify(
                    context,
                    title: 'Admin PIN — Reports',
                  )) {
                    return;
                  }
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportsScreen(store: store),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.event_repeat_outlined,
                  color: AppTheme.warning,
                ),
                title: Text(
                  s.recallTracker,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(s.recallSubtitle),
                trailing: Chip(label: Text('${store.pendingRecalls.length}')),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RecallScreen(store: store)),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppTheme.danger,
                ),
                title: Text(
                  s.expensesTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(s.expensesSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (!await PinLockDialog.verify(
                    context,
                    title: 'Admin PIN — Expenses',
                  )) {
                    return;
                  }
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpenseScreen(store: store),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Appearance & Language',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(s.darkMode),
                value: store.isDarkMode,
                onChanged: store.toggleDarkMode,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.translate_outlined),
                title: Text(s.language),
                trailing: DropdownButton<String>(
                  value: store.languageCode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'gu', child: Text('ગુજરાતી')),
                    DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                  ],
                  onChanged: (v) {
                    if (v != null) store.setLanguage(v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          s.clinicProfile,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.local_hospital_outlined,
              color: AppTheme.primary,
            ),
            title: Text(
              store.businessName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('${store.businessCategory}\n${store.clinicAddress}'),
            isThreeLine: true,
            trailing: TextButton(
              onPressed: () => _editClinicDialog(context),
              child: const Text('Edit'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          s.opdHours,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.schedule_outlined,
              color: AppTheme.primary,
            ),
            title: Text(
              'AM: ${store.morningStart}–${store.morningEnd}  •  PM: ${store.eveningStart}–${store.eveningEnd}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            subtitle: Text('Closed on $closedDayName'),
            trailing: TextButton(
              onPressed: () => _editHoursDialog(context),
              child: const Text('Edit'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Monthly Subscription Plan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ..._plans.map((plan) {
          final isCurrent = store.subscriptionPlan == plan['name'];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isCurrent ? AppTheme.primary : AppTheme.border,
                width: isCurrent ? 2 : 1,
              ),
            ),
            child: ListTile(
              title: Text(
                '${plan['name']} — ${plan['price']}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(plan['features']!),
              trailing: isCurrent
                  ? const Chip(label: Text('Active'))
                  : OutlinedButton(
                      onPressed: () =>
                          store.updateSubscriptionPlan(plan['name']!),
                      child: const Text('Select'),
                    ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.treatments,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            FilledButton.icon(
              onPressed: () => _addServiceSheet(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...store.services.map((service) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                service.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${service.durationMinutes} min • ₹${service.price.toStringAsFixed(0)}',
              ),
              trailing: IconButton(
                tooltip: 'Delete treatment',
                icon: const Icon(Icons.delete_outline),
                onPressed: store.services.length > 1
                    ? () => store.removeService(service.id)
                    : null,
              ),
            ),
          );
        }),
        const SizedBox(height: 18),
        Text(
          s.backupTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: const Text('Save .json'),
                        onPressed: () => store.exportBackupFile(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.folder_open_outlined, size: 18),
                        label: const Text('Load .json'),
                        onPressed: () async {
                          final ok = await store.importBackupFile();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Backup file restored & reminders synced!'
                                    : 'No valid backup file selected.',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        icon: const Icon(Icons.copy_all_outlined, size: 18),
                        label: const Text('Copy JSON'),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: store.exportBackupJson()),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Backup JSON copied to clipboard.'),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        icon: const Icon(Icons.restore_outlined, size: 18),
                        label: const Text('Paste JSON'),
                        onPressed: () => _showRestoreDialog(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Demo & Reset',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.science_outlined, size: 18),
                    label: const Text('Load Demo'),
                    onPressed: () {
                      store.loadDemoData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sample clinic data loaded.'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.danger,
                    ),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('Clear Data'),
                    onPressed: () async {
                      if (!await PinLockDialog.verify(
                        context,
                        title: 'Admin PIN — Clear Data',
                      )) {
                        return;
                      }
                      store.clearAllData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All clinic records cleared.'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _editClinicDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: store.businessName);
    final categoryCtrl = TextEditingController(text: store.businessCategory);
    final addressCtrl = TextEditingController(text: store.clinicAddress);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Clinic Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Clinic Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: categoryCtrl,
              decoration: const InputDecoration(labelText: 'Specialty / Type'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Clinic Address'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              store.updateBusinessProfile(
                nameCtrl.text.trim(),
                categoryCtrl.text.trim().isEmpty
                    ? 'Clinic'
                    : categoryCtrl.text.trim(),
                addressCtrl.text.trim(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editHoursDialog(BuildContext context) {
    final amStartCtrl = TextEditingController(text: store.morningStart);
    final amEndCtrl = TextEditingController(text: store.morningEnd);
    final pmStartCtrl = TextEditingController(text: store.eveningStart);
    final pmEndCtrl = TextEditingController(text: store.eveningEnd);
    var closedDay = store.closedWeekday;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('OPD Hours & Weekly Off'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: amStartCtrl,
                      decoration: const InputDecoration(labelText: 'AM Start'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: amEndCtrl,
                      decoration: const InputDecoration(labelText: 'AM End'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: pmStartCtrl,
                      decoration: const InputDecoration(labelText: 'PM Start'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: pmEndCtrl,
                      decoration: const InputDecoration(labelText: 'PM End'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: closedDay,
                decoration: const InputDecoration(
                  labelText: 'Weekly Closed Day',
                ),
                items: List.generate(
                  7,
                  (i) =>
                      DropdownMenuItem(value: i + 1, child: Text(_weekdays[i])),
                ),
                onChanged: (v) {
                  if (v != null) setDlgState(() => closedDay = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                store.updateClinicHours(
                  morningStart: amStartCtrl.text.trim(),
                  morningEnd: amEndCtrl.text.trim(),
                  eveningStart: pmStartCtrl.text.trim(),
                  eveningEnd: pmEndCtrl.text.trim(),
                  closedWeekday: closedDay,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _addServiceSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final durationCtrl = TextEditingController(text: '30');
    final priceCtrl = TextEditingController(text: '500');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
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
              'Add Treatment / Service',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Treatment Name'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (min)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Fee (₹)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final duration = int.tryParse(durationCtrl.text.trim()) ?? 30;
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                store.addService(nameCtrl.text.trim(), duration, price);
                Navigator.pop(ctx);
              },
              child: const Text('Save Treatment'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRestoreDialog(BuildContext context) {
    final jsonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: TextField(
          controller: jsonCtrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste your backup JSON here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await store.importBackupJson(jsonCtrl.text.trim());
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Backup restored & reminders re-synced!'
                        : 'Invalid JSON backup. Please check and try again.',
                  ),
                ),
              );
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }
}
