import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskify/App_colors.dart';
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
  final List<String> _priorityOptions = ['High', 'Medium', 'Low'];

  static const Color dashedBlue = Color(0xFF3A6FF7);
  static const Color headingBlue = Color(0xFF3A6FF7);



  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    _selectedPriority = widget.task.priority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();

    super.dispose();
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
          // boxShadow: const [
          //   BoxShadow(
          //     color: Colors.black,
          //     offset: Offset(4, 4),
          //     blurRadius: 0,
          //   ),
          // ],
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