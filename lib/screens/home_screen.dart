import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../widgets/task_card.dart';
import 'task_screen.dart';

enum TaskFilter {
  current,
  completed,
}

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService stor = StorageService();

  List<Task> tasks = [];

  TaskFilter curFilter = TaskFilter.current;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => isLoading = true);

    final loadedTasks = await stor.loadTasks();

    setState(() {
      tasks = loadedTasks;
      isLoading = false;
    });
  }

  Future<void> _saveTasks() async {
    await stor.saveTasks(tasks);
  }

  List<Task> get filtTasks {
    switch (curFilter) {
      case TaskFilter.current:
        return tasks.where((task) => !task.isCompleted).toList();
      case TaskFilter.completed:
        return tasks.where((task) => task.isCompleted).toList();
    }
  }

  void _toggleTask(Task task) {
    setState(() {
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        tasks[index].isCompleted = !tasks[index].isCompleted;
      }
    });
    _saveTasks();
  }

  Future<void> _addTask() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskScreen(),
      ),
    );

    if (result != null && result['action'] == 'create') {
      setState(() {
        tasks.add(result['task'] as Task);
      });
      _saveTasks();
    }
  }

  Future<void> _editTask(Task task) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskScreen(task: task),
      ),
    );

    if (result != null) {
      switch (result['action']) {
        case 'update':
          setState(() {
            final index = tasks.indexWhere((t) => t.id == task.id);
            if (index != -1) {
              tasks[index] = result['task'] as Task;
            }
          });
          _saveTasks();
          break;
        case 'delete':
          setState(() {
            tasks.removeWhere((t) => t.id == task.id);
          });
          _saveTasks();
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Todo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: Column(
        children: [
          _buildFilterBar(),

          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : _buildTaskList(),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        icon: Icon(Icons.add),
        label: Text('Новая задача'),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FilterButton(
              label: 'Текущие',
              count: tasks.where((t) => !t.isCompleted).length,
              isSelected: curFilter == TaskFilter.current,
              onTap: () {
                setState(() => curFilter = TaskFilter.current);
              },
            ),
          ),
          SizedBox(width: 12),

          Expanded(
            child: _FilterButton(
              label: 'Выполненные',
              count: tasks.where((t) => t.isCompleted).length,
              isSelected: curFilter == TaskFilter.completed,
              onTap: () {
                setState(() => curFilter = TaskFilter.completed);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList() {
    final tasks = filtTasks;

    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: EdgeInsets.only(top: 8, bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskCard(
          task: task,
          onTap: () => _editTask(task),
          onToggle: (_) => _toggleTask(task),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final isCurrentFilter = curFilter == TaskFilter.current;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCurrentFilter ? Icons.task_alt : Icons.check_circle_outline,
            size: 80,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16),
          Text(
            isCurrentFilter
                ? 'Нет запланированных задач'
                : 'Нет выполненных задач',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            isCurrentFilter
                ? 'Нажмите кнопку ниже, чтобы\nдобавить новую задачу'
                : 'Выполненные задачи\nпоявятся здесь',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  _FilterButton({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? Theme.of(context).primaryColor
          : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


