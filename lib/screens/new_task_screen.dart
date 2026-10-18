import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskify/constants/App_colors.dart';
import 'package:taskify/responsiveness.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  //color selection list
  final List<Color> _colorOptions = [
    AppColors.limegreen,
    AppColors.skyblue,
    AppColors.bubblegum,
    AppColors.lavender,
    AppColors.mint,
    AppColors.butter,
  ];

  Color _selectedColor = AppColors.skyblue;
  String _selectedPriority = 'Medium';
  final List<String> _priorityOptions = ['High', 'Medium', 'Low'];

  // Due date — null ka matlab user ne abhi koi date select nahi ki
  DateTime? _selectedDueDate;

  // Sticky-note yellow palette
  static const Color bgYellow = Color(0xFFF7E58B);
  static const Color fieldYellow = Color(0xFFF4E27A);
  static const Color dashedBlue = Color(0xFF3A6FF7);
  static const Color headingBlue = Color(0xFF3A6FF7);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // e.g. "15 Oct 2026"
  String _formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  // Date picker kholta hai aur selected date save karta hai
  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? today,
      firstDate: today, // purani date select nahi ho sakti
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        // Date picker ko app ke theme colors ke sath match karte hain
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
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // When the keyboard is open, viewInsets.bottom > 0. We use this to
    // shrink our own bottom padding — otherwise SafeArea's home-indicator
    // padding PLUS our hardcoded padding both stack on top of the keyboard,
    // creating that big gap you're seeing.
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final bottomPadding = keyboardOpen
        ? 8.0
        : MediaQuery.of(context).padding.bottom + 16.0;

    return Scaffold(
      // Same yellow shows behind the status bar area too, so the whole
      // screen feels like one continuous sticky-note, not just a sheet
      // popping up over something else.
      backgroundColor: fieldYellow,
      // bottom: false — we now compute bottom spacing ourselves via
      // `bottomPadding`. Letting SafeArea ALSO add its own bottom padding
      // is exactly what caused the double-gap you saw.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // SCROLLABLE PART: title + description fields.
            // Expanded gives this section a bounded height (whatever space
            // is left after the bottom button row), which is what
            // SingleChildScrollView needs to behave correctly.
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Heading "New Task"
                      Center(
                        child: Text(
                          'New Task',
                          style: GoogleFonts.patrickHand(
                            fontSize: 45,
                            fontWeight: FontWeight.bold,
                            color: headingBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Task Title label
                      const _FieldLabel(text: 'Task Title'),

                      _DashedField(
                        controller: _titleController,
                        hintText: 'e.g., Finish presentation',
                        borderColor: dashedBlue,
                        minLines: 2,
                        maxLines: 2,
                        height: 80,
                        strokeWidth: 5,
                        contentPadding: 12,
                      ),

                      const SizedBox(height: 20),

                      // Task Description label
                      const _FieldLabel(text: 'Task Description'),

                      _DashedField(
                        controller: _descController,
                        hintText: 'Add details, notes, or context...',
                        borderColor: dashedBlue,
                        minLines: 5,
                        maxLines: 8,
                        height: 160,
                        strokeWidth: 6,
                        contentPadding: 15,
                      ),
                      const SizedBox(height: 20),

                      // ---------------- DUE DATE ----------------
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Due Date',
                          style: GoogleFonts.nunito(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          // Tap karne par date picker khulta hai
                          GestureDetector(
                            onTap: _pickDueDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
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
                                      size: 18, color: Colors.black),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedDueDate == null
                                        ? 'Select date'
                                        : _formatDate(_selectedDueDate!),
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Date hatane ke liye clear button
                          if (_selectedDueDate != null) ...[
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedDueDate = null),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white70,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.black26, width: 1.5),
                                ),
                                child: const Icon(Icons.close,
                                    size: 16, color: Colors.black87),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),

                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Select Card Color',
                          style: GoogleFonts.nunito(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 14,
                        children: _colorOptions.map((color) {
                          final isSelected = color == _selectedColor;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: isSelected ? 3 : 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [const BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))]
                                    : null,
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, color: Colors.black, size: 20)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Priority',
                          style: GoogleFonts.nunito(
                            fontSize: 18,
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
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),

            // FIXED PART: Cancel / Add Task row — always pinned to the
            // bottom of the screen, never scrolls away, never needs Spacer.
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPadding),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.nunito(
                          fontSize: 28,
                          color: headingBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 52,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ElevatedButton(
                        onPressed: () {
                          final title = _titleController.text.trim();
                          final desc = _descController.text.trim();
                          if (title.isEmpty) return;

                          Navigator.pop(context, {
                            'title': title,
                            'description': desc,
                            'color': _selectedColor,
                            'priority': _selectedPriority,
                            'dueDate': _selectedDueDate, // DateTime? (null ho sakti hai)
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.limegreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(color: Colors.black, width: 2),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Add Task',
                          style: GoogleFonts.nunito(
                            color: Colors.black,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small reusable label chip above each field ("Task Title" / "Task Description").
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 30),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.modalsheet,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 5, bottom: 7, left: 10, right: 10),
          child: Text(
            text,
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

/// ONE reusable dashed-border field — used for BOTH title and description.
class _DashedField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Color borderColor;
  final int minLines;
  final int maxLines;
  final double height;
  final double strokeWidth;
  final double contentPadding;

  const _DashedField({
    required this.controller,
    required this.hintText,
    required this.borderColor,
    required this.minLines,
    required this.maxLines,
    required this.height,
    required this.strokeWidth,
    required this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      elevation: 10,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.modalsheet,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: EdgeInsets.all(contentPadding),
          child: DottedBorder(
            color: borderColor,
            strokeWidth: strokeWidth,
            dashPattern: const [10, 8],
            borderType: BorderType.RRect,
            radius: const Radius.circular(18),
            padding: EdgeInsets.zero,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.modalsheet,
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: TextField(
                controller: controller,
                minLines: minLines,
                maxLines: maxLines,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: hintText,
                  hintStyle: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black45,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}