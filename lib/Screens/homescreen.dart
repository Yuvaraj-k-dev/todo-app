import 'package:flutter/material.dart';
import '../services/task_service.dart';
import '../models/task.dart' as task_model;

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final TextEditingController _taskController = TextEditingController();
  final TaskService _taskService = TaskService();
  List<task_model.Task> _tasks = [];
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _taskService.getTasks();
    setState(() {
      _tasks = tasks;
      _updateProgress();
    });
  }

  void _updateProgress() {
    if (_tasks.isEmpty) {
      setState(() => _progress = 0.0);
      return;
    }
    final completedTasks = _tasks.where((task) => task.isCompleted).length;
    setState(() => _progress = completedTasks / _tasks.length);
  }

  Future<void> _addTask(String title) async {
    if (title.trim().isEmpty) return;

    final newTask = task_model.Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
    );

    await _taskService.addTask(newTask);
    await _loadTasks();
    _taskController.clear();
  }

  Future<void> _toggleTaskCompletion(String taskId) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex >= 0) {
      final updatedTask = _tasks[taskIndex].copyWith(
        isCompleted: !_tasks[taskIndex].isCompleted,
      );
      await _taskService.updateTask(updatedTask);
      await _loadTasks();
    }
  }

  Future<void> _deleteTask(String taskId) async {
    await _taskService.deleteTask(taskId);
    await _loadTasks();
  }

  Future<void> _editTask(String taskId, String newTitle) async {
    if (newTitle.trim().isEmpty) return;

    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex >= 0) {
      final updatedTask = _tasks[taskIndex].copyWith(title: newTitle);
      await _taskService.updateTask(updatedTask);
      await _loadTasks();
    }
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.0),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    height: 70,
                    width: 70,
                    child: Icon(
                      Icons.task_alt,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 35,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's tasks",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${_tasks.where((task) => task.isCompleted).length} out of ${_tasks.length} ${_tasks.length == 1 ? 'task' : 'tasks'}',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.7),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: _progress,
                      backgroundColor:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      color: Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${(_progress * 100).toInt()}%',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      decoration: InputDecoration(
                        hintText: 'What needs to be done?',
                        hintStyle: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.7),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (value) {
                        _addTask(value);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      _addTask(_taskController.text);
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(14),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text('+'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_tasks.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40.0),
                    child: Text(
                      'No tasks yet.\nAdd one above!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.5),
                        fontSize: 16,
                      ),
                    ),
                  ),
                )
              else
                ListView.builder(
                  itemCount: _tasks.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return customTaskTile(
                      taskName: task.title,
                      taskId: task.id,
                      isCompleted: task.isCompleted,
                      onEdit: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            final textController = TextEditingController(
                              text: task.title,
                            );
                            return AlertDialog(
                              title: const Text('Edit Task'),
                              content: TextField(
                                controller: textController,
                                decoration: const InputDecoration(
                                  hintText: 'Enter task title',
                                ),
                                autofocus: true,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await _editTask(
                                      task.id,
                                      textController.text,
                                    );
                                    if (mounted) {
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Text('Save'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      onDelete: () async {
                        await _deleteTask(task.id);
                      },
                      onToggleComplete: () async {
                        await _toggleTaskCompletion(task.id);
                      },
                      context: context,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget customTaskTile({
  required String taskName,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
  required VoidCallback onToggleComplete,
  required String taskId,
  bool isCompleted = false,
  BuildContext? context,
}) {
  return Builder(
    builder: (BuildContext ctx) {
      final currentContext = context ?? ctx;
      return Dismissible(
        key: Key(taskId),
        direction: DismissDirection.horizontal,
        background: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(currentContext).colorScheme.secondary,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.edit, color: Colors.white, size: 30),
        ),
        secondaryBackground: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(currentContext).colorScheme.error,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white, size: 30),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            onEdit();
            return false; // Don't dismiss for edit
          } else {
            return await showDialog(
              context: currentContext,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Delete Task'),
                  content: const Text(
                    'Are you sure you want to delete this task?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete'),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                );
              },
            );
          }
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart) {
            onDelete();
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(currentContext).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Theme.of(currentContext).shadowColor.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            leading: IconButton(
              icon: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color:
                    isCompleted
                        ? Theme.of(currentContext).colorScheme.secondary
                        : Theme.of(
                          currentContext,
                        ).colorScheme.onSurface.withOpacity(0.5),
                size: 29,
              ),
              onPressed: onToggleComplete,
            ),
            title: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                taskName,
                style: TextStyle(
                  color:
                      isCompleted
                          ? Theme.of(
                            currentContext,
                          ).colorScheme.onSurface.withOpacity(0.5)
                          : Theme.of(currentContext).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor:
                      Theme.of(currentContext).colorScheme.secondary,
                  decorationThickness: 2.0,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
