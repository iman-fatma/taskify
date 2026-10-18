import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:taskify/constants/App_colors.dart';
import 'package:taskify/models/task_model.dart';

class EditTaskDialog extends StatefulWidget {
  final Task task;

  const EditTaskDialog({super.key, required this.task});

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _selectedPriority;
  late DateTime? _selectedDueDate; // task ki purani due date se start hoti hai
  final List<String> _priorityOptions = ['High', 'Medium', 'Low'];

  static const Color dashedBlue = Color(0xFF3A6FF7);
  static const Color headingBlue = Color(0xFF3A6FF7);

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    _selectedPriority = widget.task.priority;
    _selectedDueDate = widget.task.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();

    super.dispose();
  }

  // Date picker kholta hai aur selected date save karta hai
  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Agar purani due date guzar chuki ho to picker crash na kare,
    // isliye firstDate ko usse bhi pehle rakhte hain
    final existing = _selectedDueDate;
    final firstDate =
    (existing != null && existing.isBefore(today)) ? existing : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: existing ?? today,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: headingBlue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent, // Dialog ka apna default white box hata do
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: BoxDecoration(
          color: AppColors.modalsheet, // TaskCard jaisa hi background
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black, width: 2.5),
        ),
        child: DottedBorder(
          color: dashedBlue,
          strokeWidth: 3.5,
          dashPattern: const [12, 8],
          borderType: BorderType.RRect,
          radius: const Radius.circular(20),
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Edit Task',
                    style: GoogleFonts.patrickHand(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: headingBlue,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _titleController,
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: 'Title',
                      labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black, width: 1.5),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _descController,
                    maxLines: 3,
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w600),
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black, width: 1.5),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ---------------- DUE DATE ----------------
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Due Date',
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Tap karne par date picker khulta hai
                      Flexible(
                        child: GestureDetector(
                          onTap: _pickDueDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedDueDate != null
                                  ? Colors.white
                                  : AppColors.modalsheet,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.black,
                                width: _selectedDueDate != null ? 2.5 : 1.5,
                              ),
                              boxShadow: _selectedDueDate != null
                                  ? [
                                const BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(2, 2),
                                )
                              ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 16, color: Colors.black),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _selectedDueDate == null
                                        ? 'Select date'
                                        : DateFormat('d MMM yyyy')
                                        .format(_selectedDueDate!),
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Date hatane ke liye clear button
                      if (_selectedDueDate != null) ...[
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => setState(() => _selectedDueDate = null),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white70,
                              shape: BoxShape.circle,
                              border:
                              Border.all(color: Colors.black26, width: 1.5),
                            ),
                            child: const Icon(Icons.close,
                                size: 16, color: Colors.black87),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Priority',
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _priorityOptions.map((priority) {
                      final isSelected = priority == _selectedPriority;
                      Color priorityColor;
                      if (priority == 'High') priorityColor = Colors.red.shade300;
                      else if (priority == 'Medium') priorityColor = Colors.orange.shade300;
                      else priorityColor = Colors.green.shade300;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedPriority = priority),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? priorityColor : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.black,
                              width: isSelected ? 2.5 : 1.5,
                            ),
                            boxShadow: isSelected
                                ? [const BoxShadow(color: Colors.black, offset: Offset(2, 2))]
                                : null,
                          ),
                          child: Text(
                            priority,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              fontSize: 20
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final title = _titleController.text.trim();
                          final desc = _descController.text.trim();
                          if (title.isEmpty) return;

                          Navigator.pop(context, {
                            'title': title,
                            'description': desc,
                            'priority': _selectedPriority,
                            // null ka matlab: koi due date nahi (ya user ne clear kar di)
                            'dueDate': _selectedDueDate,
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.limegreen,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(color: Colors.black, width: 2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Save',
                          style: GoogleFonts.nunito(fontWeight: FontWeight.w800,fontSize: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}