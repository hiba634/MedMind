import 'package:flutter/material.dart';
import 'package:medmind/services/database_service.dart';
import 'package:medmind/services/reminder_service.dart';
import 'package:medmind/core/theme/app_theme.dart';
import 'package:medmind/core/widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> reminders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final db = await DatabaseService().database;
    final data = await db.query('reminders', orderBy: 'createdAt DESC');

    setState(() {
      reminders = data;
      isLoading = false;
    });
  }

  String getStatus(String? status) {
    if (status == 'taken') return "TAKEN";
    if (status == 'missed') return "MISSED";
    return "PENDING";
  }

  void _confirmDelete(BuildContext context, String id, String medicineName) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete History Record', style: AppTheme.headingMedium),
        content: Text(
          'Are you sure you want to delete the record for "$medicineName"? This cannot be undone.',
          style: AppTheme.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              await ReminderService().deleteReminder(id);
              Navigator.pop(dialogContext);
              loadData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Record deleted successfully!'),
                    backgroundColor: AppTheme.danger,
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Clear History Logs', style: AppTheme.headingMedium),
        content: Text(
          'Are you sure you want to delete all historical logs (Taken & Missed reminders)? Active/Pending reminders will not be affected.',
          style: AppTheme.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final db = await DatabaseService().database;
              await db.delete(
                'reminders',
                where: "status = ? OR status = ?",
                whereArgs: ['taken', 'missed'],
              );
              Navigator.pop(dialogContext);
              loadData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All history logs cleared!'),
                    backgroundColor: AppTheme.danger,
                  ),
                );
              }
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text("Adherence History", style: AppTheme.headingMedium),
        backgroundColor: AppTheme.bgCard,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (reminders.any((r) => r['status'] == 'taken' || r['status'] == 'missed'))
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: AppTheme.danger),
              tooltip: 'Clear History Logs',
              onPressed: () => _confirmClearAll(context),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : reminders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_toggle_off_rounded, size: 64, color: AppTheme.textMuted),
                      const SizedBox(height: 16),
                      Text('No History Found', style: AppTheme.headingSmall),
                      const SizedBox(height: 8),
                      Text(
                        'Your logged medicine history will appear here.',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reminders.length,
                  itemBuilder: (context, index) {
                    final item = reminders[index];
                    final String id = item['id'] ?? '';
                    final String medicineName = item['medicineName'] ?? '';
                    final DateTime dateTime = item['createdAt'] != null
                        ? DateTime.parse(item['createdAt'])
                        : DateTime.now();
                    final String status = item['status'] ?? 'pending';

                    Color statusColor;
                    IconData statusIcon;
                    if (status == 'taken') {
                      statusColor = AppTheme.primary;
                      statusIcon = Icons.check_circle_outline_rounded;
                    } else if (status == 'missed') {
                      statusColor = AppTheme.danger;
                      statusIcon = Icons.cancel_outlined;
                    } else {
                      statusColor = AppTheme.warning;
                      statusIcon = Icons.hourglass_empty_rounded;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(statusIcon, color: statusColor, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    medicineName,
                                    style: AppTheme.body.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_rounded, size: 12, color: AppTheme.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(
                                        DateFormat('dd MMM yyyy').format(dateTime),
                                        style: AppTheme.bodySmall,
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(Icons.access_time_rounded, size: 12, color: AppTheme.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(
                                        DateFormat('hh:mm a').format(dateTime),
                                        style: AppTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        'Dosage: ${item['dosage'] ?? "1 Dose"}',
                                        style: AppTheme.bodySmall,
                                      ),
                                      const SizedBox(width: 8),
                                      Text('•', style: AppTheme.bodySmall),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Scheduled: ${item['time'] ?? ""}',
                                        style: AppTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                NeonBadge(
                                  label: getStatus(status),
                                  color: statusColor,
                                  small: true,
                                ),
                                const SizedBox(height: 8),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 20),
                                  tooltip: 'Delete Record',
                                  onPressed: () => _confirmDelete(context, id, medicineName),
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}