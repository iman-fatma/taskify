import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskify/constants/App_colors.dart';
import 'package:taskify/models/task_model.dart';
import 'package:taskify/responsiveness.dart';
import 'package:taskify/screens/new_task_screen.dart';
import 'package:taskify/controllers/task_controller.dart';
import 'package:taskify/widgets/edit_task_dialog.dart';
import 'package:taskify/widgets/live_clock.dart';
import 'package:taskify/widgets/snackbar.dart';
import 'package:taskify/widgets/task_card.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../controllers/auth_controller.dart';

// Filter options: All / Pending / Completed
enum TaskFilter { all, pending, completed }

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  final TaskController taskController = Get.find<TaskController>();
  final AuthController authController = Get.find<AuthController>();

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  TaskFilter _filter = TaskFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // High = 0, Medium = 1, Low = 2
  // Smaller number means higher priority.
  int _priorityValue(String priority) {
    if (priority == 'High') return 0;
    if (priority == 'Medium') return 1;
    if (priority == 'Low') return 2;
    return 1;
  }

  // Tasks without a due date go to the bottom.
  int _compareDue(Task a, Task b) {
    if (a.dueDate == null && b.dueDate == null) return 0;
    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;

    return a.dueDate!.compareTo(b.dueDate!);
  }

  // Search + filter + automatic sorting.
  //
  // Sorting order:
  // 1. Pending tasks first
  // 2. Earlier due date first
  // 3. Higher priority first when due dates are the same
  List<Task> _applyFilters(List<Task> all) {
    final query = _searchQuery.trim().toLowerCase();

    final list = all.where((t) {
      final matchesFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !t.isDone,
        TaskFilter.completed => t.isDone,
      };

      final matchesSearch =
          query.isEmpty || t.title.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();

    // Automatic sorting.
    list.sort((a, b) {
      // Pending tasks always appear before completed tasks.
      if (a.isDone != b.isDone) {
        return a.isDone ? 1 : -1;
      }

      // First sort by due date.
      final dueResult = _compareDue(a, b);

      if (dueResult != 0) {
        return dueResult;
      }

      // If due dates are the same, sort by priority.
      return _priorityValue(a.priority)
          .compareTo(_priorityValue(b.priority));
    });

    return list;
  }

  String get _emptyMessage {
    if (taskController.tasks.isEmpty) {
      return 'No tasks yet — tap + to add one!';
    }

    if (_searchQuery.trim().isNotEmpty) {
      return 'No tasks match "${_searchQuery.trim()}"';
    }

    return _filter == TaskFilter.completed
        ? 'No completed tasks yet'
        : 'No pending tasks';
  }

  // ---------------- SNACKBAR HELPERS ----------------

  // Toggle done/pending and show the matching snackbar.
  void _handleToggle(Task task) {
    // Read this BEFORE toggling, because toggling changes the state.
    final wasDone = task.isDone;
    final taskId = task.id;
    final title = task.title;

    taskController.toggleDone(task);

    NeoSnack.show(
      context,
      title: wasDone ? 'Back to pending' : 'Task completed! 🎉',
      message: wasDone
          ? '"$title" moved back to your pending list.'
          : '"$title" moved to completed archive.',
      type: wasDone ? NeoSnackType.info : NeoSnackType.success,
      onUndo: () {
        // Look up the CURRENT version of the task, then toggle it back.
        final current =
        taskController.tasks.firstWhereOrNull((t) => t.id == taskId);
        if (current != null) taskController.toggleDone(current);
      },
    );
  }

  // Delete a task and let the user bring it back.
  void _handleDelete(Task task) {
    // Copy everything first: after deleting, the task is gone.
    final title = task.title;
    final description = task.description;
    final colorValue = task.color.toARGB32();
    final priority = task.priority;
    final dueDate = task.dueDate;

    taskController.deleteTask(task.id);

    NeoSnack.show(
      context,
      title: 'Task deleted',
      message: '"$title" was removed.',
      type: NeoSnackType.error,
      onUndo: () {
        // Re-create the task with the same details.
        taskController.addTask(
          title: title,
          description: description,
          colorValue: colorValue,
          priority: priority,
          dueDate: dueDate,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,  // this stops the color change
        scrolledUnderElevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: () {
                authController.signOut();
              },
              icon: const Icon(Icons.logout),
            ),
          ),
        ],
        automaticallyImplyLeading: false,
        toolbarHeight: 70,
        title: Text(
          'My Tasks',
          style: GoogleFonts.fredoka(
            fontSize: 57,
          ),
        ),
      ),

      // The FAB lives in the body's Stack (not in Scaffold.floatingActionButton)
      // so the snackbar can sit beside it instead of being pushed above it.
      body: Stack(
        fit: StackFit.expand,
        children: [
          Obx(() {
            if (taskController.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.limegreen,
                ),
              );
            }

            final allTasks = taskController.tasks.toList();

            // Stats are always calculated from all tasks,
            // regardless of the selected filter.
            final total = allTasks.length;
            final completed = allTasks.where((t) => t.isDone).length;
            final pending = total - completed;

            // Search + filter + automatic sorting.
            final visibleTasks = _applyFilters(allTasks);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CustomScrollView(
                  // Close keyboard when scrolling.
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,

                  slivers: [
                    // ---------------- LIVE CLOCK ----------------
                    SliverToBoxAdapter(
                      child: LiveClock(),
                    ),

                    // ---------------- STATS ----------------
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Row(
                          children: [

                            _StatCard(
                              label: 'Total',
                              count: total,
                              color: AppColors.skyblue,
                            ),
                            const SizedBox(width: 13),
                            _StatCard(
                              label: 'Pending',
                              count: pending,
                              color: AppColors.butter,
                            ),
                            const SizedBox(width: 13),
                            _StatCard(
                              label: 'Completed',
                              count: completed,
                              color: AppColors.limegreen,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ---------------- SEARCH ----------------
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.black,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black,
                                offset: Offset(3, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search tasks by title...',
                              hintStyle: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600,
                                color: Colors.black45,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.black,
                              ),

                              // Show clear button when text is entered.
                              suffixIcon: _searchQuery.isEmpty
                                  ? null
                                  : IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.black,
                                ),
                                onPressed: () {
                                  _searchController.clear();

                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              ),

                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ---------------- FILTER ----------------
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _OptionChip(
                              label: 'All',
                              selected: _filter == TaskFilter.all,
                              onTap: () {
                                setState(() {
                                  _filter = TaskFilter.all;
                                });
                              },
                            ),
                            _OptionChip(
                              label: 'Pending',
                              selected: _filter == TaskFilter.pending,
                              onTap: () {
                                setState(() {
                                  _filter = TaskFilter.pending;
                                });
                              },
                            ),
                            _OptionChip(
                              label: 'Completed',
                              selected: _filter == TaskFilter.completed,
                              onTap: () {
                                setState(() {
                                  _filter = TaskFilter.completed;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ---------------- LIST / EMPTY STATE ----------------
                    if (visibleTasks.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Opacity(
                                opacity: 0.6,
                                child: Image.asset(
                                  'assets/images/backgroundimg.png',
                                  fit: BoxFit.scaleDown,
                                  height:
                                  MediaQueryu.getScreenHeight(context) * 0.19,
                                  width:
                                  MediaQueryu.getScreenWidth(context) * 0.3,
                                ),
                              ),
                              Text(
                                _emptyMessage,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.patrickHand(
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverList.builder(
                        itemCount: visibleTasks.length,
                        itemBuilder: (context, index) {
                          final task = visibleTasks[index];

                          return TaskCard(
                            title: task.title,
                            description: task.description,
                            dueDate: task.dueDate,
                            priority: task.priority,
                            color: task.color,
                            isDone: task.isDone,

                            // Mark task as completed/pending (with snackbar).
                            onDoneTap: () => _handleToggle(task),

                            // Edit task (no snackbar).
                            onEditTap: () async {
                              final result =
                              await showDialog<Map<String, dynamic>>(
                                context: context,
                                builder: (_) => EditTaskDialog(
                                  task: task,
                                ),
                              );

                              if (result != null) {
                                taskController.editTask(
                                  taskId: task.id,
                                  title: result['title'],
                                  description: result['description'],
                                  colorValue: task.color.value,
                                  priority: result['priority'],
                                  dueDate: result['dueDate'] as DateTime?,
                                );
                              }
                            },

                            // Delete task (with snackbar).
                            onDeleteTap: () => _handleDelete(task),
                          )
                              .animate(
                            key: ValueKey(task.id),
                          )
                              .fade(
                            duration: 400.ms,
                          )
                              .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 400.ms,
                            delay: (index * 100).ms,
                          );
                        },
                      ),

                    // Leave space below the last card for the FAB.
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 100),
                    ),
                  ],
                ),
              ),
            );
          }),

          // ---------------- ADD TASK BUTTON ----------------
          // Same spot as a normal FAB: bottom-right, 16px from the edges.
          Positioned.fill(
            child: SafeArea(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FloatingActionButton.large(
                    onPressed: _openNewTaskScreen,
                    shape: const CircleBorder(
                      side: BorderSide(width: 3),
                    ),
                    focusElevation: 50,
                    backgroundColor: AppColors.limegreen,
                    child: const Icon(
                      Icons.add,
                      color: Colors.black,
                      size: 60,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- OPEN NEW TASK SCREEN ----------------
  Future<void> _openNewTaskScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NewTaskScreen(),
      ),
    );

    if (result != null) {
      taskController.addTask(
        title: result['title'],
        description: result['description'],
        colorValue: (result['color'] as Color).toARGB32(),
        priority: result['priority'],
        dueDate: result['dueDate'] as DateTime?,
      );
    }
  }
}

/// Stats card for Total / Pending / Completed.
class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(3, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: GoogleFonts.fredoka(
                fontSize: 30,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable filter chip.
class _OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.limegreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.black,
            width: selected ? 2.5 : 1.5,
          ),
          boxShadow: selected
              ? const [
            BoxShadow(
              color: Colors.black,
              offset: Offset(2, 2),
            ),
          ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}