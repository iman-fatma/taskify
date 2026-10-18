import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/App_colors.dart';
import 'snackbar.dart';

/// A single task card — title, description, due date, a divider, then a
/// bottom row with a "mark done" circular check button, the priority,
/// and delete / edit buttons.
///
/// Pass `isDone: true` to render it in its "completed" look (checkmark
/// filled solid instead of just outlined) if you want to reuse this same
/// card for the Done Tasks list too.
class TaskCard extends StatelessWidget {
  final String title;
  final String description;
  final DateTime? dueDate; // optional — null ho to due date row nahi dikhegi
  final String priority;
  final bool isDone;
  final Color color;
  final VoidCallback onDoneTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const TaskCard({
    super.key,
    required this.title,
    required this.description,
    this.dueDate,
    required this.priority,
    required this.onDoneTap,
    required this.color,
    required this.onEditTap,
    required this.onDeleteTap,
    this.isDone = false,
  });

  // Palette pulled from the reference image
  static const Color borderBlack = Colors.black;
  static const Color checkGreen = Color(0xFF1F9A6C);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // e.g. "15 Oct 2026"
  String _formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  // Due date guzar chuki hai aur task abhi done nahi hua => overdue
  bool get _isOverdue {
    if (dueDate == null || isDone) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isBefore(today);
  }

  bool get _isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderBlack, width: 2.5),
          // Hard offset shadow (no blur) is what gives it that
          // neo-brutalist "sticker" look instead of a soft drop shadow.
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              description,
              style: GoogleFonts.nunito(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
                height: 1.35,
              ),
            ),

            // ---------------- DUE DATE ----------------
            // Sirf tab dikhao jab date set ho
            if (dueDate != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 15,
                    color: _isOverdue ? Colors.red.shade700 : Colors.black87,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Due: ${_formatDate(dueDate!)}',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: _isOverdue ? Colors.red.shade700 : Colors.black87,
                    ),
                  ),
                  if (_isOverdue) ...[
                    const SizedBox(width: 8),
                    _badge('Overdue', Colors.red.shade300),
                  ] else if (_isDueToday && !isDone) ...[
                    const SizedBox(width: 8),
                    _badge('Today', Colors.yellow.shade600),
                  ],
                ],
              ),
            ],

            const SizedBox(height: 14),

            // Divider
            Container(
              height: 1,
              color: Colors.black26,
            ),
            const SizedBox(height: 12),

            // Bottom row: done button + priority + delete + edit
            Row(
              children: [
                // Done / check button
                GestureDetector(
                  onTap: onDoneTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isDone ? checkGreen : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Icon(
                      Icons.check,
                      size: 18,
                      color: isDone ? Colors.white : checkGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Priority chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: priority == 'High'
                        ? Colors.red.shade300
                        : (priority == 'Medium' ? Colors.orange.shade300 : Colors.green.shade300),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                  child: Text(
                    priority,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),

                const Spacer(),

                GestureDetector(
                  onTap: onDeleteTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black26, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.delete,
                      size: 16,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                // Edit button
                GestureDetector(
                  onTap: onEditTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white70,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black26, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Chhota sa label ("Overdue" / "Today")
  Widget _badge(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Text(
        text,
        style: GoogleFonts.nunito(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.black,
        ),
      ),
    );
  }
}