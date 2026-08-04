import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taskify/App_colors.dart';
import 'package:taskify/responsiveness.dart';
import 'package:taskify/screens/new_task_screen.dart';
import 'package:taskify/controllers/task_controller.dart';
import 'package:taskify/widgets/edit_task_dialog.dart';
import 'package:taskify/widgets/live_clock.dart';
import 'package:taskify/widgets/task_card.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../controllers/auth_controller.dart';

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  final TaskController taskController = Get.find<TaskController>();
  final AuthController authController = Get.find<AuthController>();
  int _selectedIndex = 0; // 0 = "Your Task", 1 = "Completed"

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //backgroundColor: AppColors.black,
        actions: [Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(onPressed: () {
          authController.signOut();
          }, icon: Icon(Icons.logout)),
        )],
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        title: Text(
          _selectedIndex == 0 ? 'My Tasks' : 'Completed',
          style: GoogleFonts.fredoka(
            fontSize: 60,
            //  color: AppColors.white
          ),
        ),
      ),
      body: Obx(() {
        if (taskController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.limegreen),
          );
        }

        // if task done move to tab 1
        final visibleTasks = taskController.tasks
            .where((task) => task.isDone == (_selectedIndex == 1))
            .toList();

        visibleTasks.sort((a, b) {
          int getPriorityValue(String priority) {
            if (priority == 'High') return 0;
            if (priority == 'Medium') return 1;
            if (priority == 'Low') return 2;
            return 1;
          }
          return getPriorityValue(a.priority).compareTo(getPriorityValue(b.priority));
        });

        if (visibleTasks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .center,
              children: [
                Opacity(
                  opacity: 0.6,
                  child: Image.asset(
                    'assets/images/backgroundimg.png',
                    fit: BoxFit.scaleDown,
                    height: MediaQueryu.getScreenHeight(context) * 0.19,
                    width: MediaQueryu.getScreenWidth(context) * 0.3,
                    // color: Colors.white.withValues(alpha: 0.5),
                    // colorBlendMode: BlendMode.modulate,
                  ),
                ),
                // SizedBox(height: 10,),
                Text(
                  _selectedIndex == 0
                      ? 'No tasks yet — tap + to add one!'
                      : 'No completed tasks yet',
                  style: GoogleFonts.patrickHand(fontSize: 20),
                ),
              ],
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: CustomScrollView(
              // crossAxisAlignment: .start,
              slivers: [
                if (_selectedIndex == 0)  SliverToBoxAdapter(child: LiveClock()),
                SliverList.builder(
                  itemCount: visibleTasks.length,
                  itemBuilder: (context, index) {
                    final task = visibleTasks[index];
                    return TaskCard(
                      title: task.title,
                      description: task.description,
                      //date: task.formattedDate,
                      priority: task.priority,
                      color: task.color,
                      isDone: task.isDone,
                      onDoneTap: () => taskController.toggleDone(task),
                      onEditTap: () async {
                        final result = await showDialog<Map<String, dynamic>>(
                          context: context,
                          builder: (_) => EditTaskDialog(task: task),
                        );

                        if (result != null) {
                          taskController.editTask(
                            taskId: task.id,
                            title: result['title'],
                            description: result['description'],
                            colorValue: task.color.value,
                            priority: result['priority'],
                          );
                        }
                      },
                      onDeleteTap: () {
                        taskController.deleteTask(task.id);
                      },
                    ).animate()
                      .fade(duration: 400.ms)
                      .slideY(begin: 0.2, end: 0, duration: 400.ms, delay: (index * 100).ms);
                  },
                ),
              ],
            ),
          ),
        );
      }),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.large(
              onPressed: _openNewTaskScreen,
              shape: const CircleBorder(side: BorderSide(width: 3)),
              focusElevation: 50,
              backgroundColor: AppColors.limegreen,
              child: const Icon(Icons.add, color: Colors.black, size: 60),
            )
          : null, // Completed tab pe "+" button nahi chahiye
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            //borderRadius: BorderRadius.circular(50),
            color: AppColors.black,
            // border: BoxBorder.all(color: AppColors.white)
          ),
          height: 80,
          // color: Colors.transparent, // no card-like box, blends into screen bg
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.task_outlined, Icons.task, 'Your Task'),
              _buildNavItem(
                1,
                Icons.check_circle_outline,
                Icons.check_circle,
                'Completed',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openNewTaskScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewTaskScreen()),
    );

    if (result != null) {
      taskController.addTask(
        title: result['title'],
        description: result['description'],
        colorValue: (result['color'] as Color).toARGB32(),
        priority: result['priority'],
      );
    }
  }

  Widget _buildNavItem(
    int index,
    IconData outlineIcon,
    IconData filledIcon,
    String label,
  ) {
    final bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isSelected ? filledIcon : outlineIcon,
              key: ValueKey(isSelected),
              // switcher ko differentiate karne ke liye
              size: 28,
              color: isSelected ? AppColors.limegreen : AppColors.white,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.limegreen : AppColors.white,
            ),
            child: Text(label),
          ),
        ],
      ),
    );
  }
}
