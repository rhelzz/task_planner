import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../database/database_helper.dart';
import '../utils/priority_helper.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String _filter = 'all'; // 'all', 'pending', 'completed'

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => _tasks.where((t) => !t.isCompleted).length;
  double get progress => totalTasks > 0 ? completedTasks / totalTasks : 0.0;

  // Get filtered tasks
  List<Task> get filteredTasks {
    switch (_filter) {
      case 'pending':
        return _tasks.where((t) => !t.isCompleted).toList();
      case 'completed':
        return _tasks.where((t) => t.isCompleted).toList();
      default:
        return _tasks;
    }
  }

  // Set filter
  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  // Load tasks from database
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      List<Task> tasks = await DatabaseHelper.instance.getAllTasks();

      // Sort tasks: by completion status, then by due date, then by priority
      tasks.sort((a, b) {
        // Completed tasks go to bottom
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        
        // Sort by due date (ascending - nearest first)
        final dateComparison = a.dueDate.compareTo(b.dueDate);
        if (dateComparison != 0) return dateComparison;
        
        // If same date, sort by priority (high to low)
        return PriorityHelper.getPriorityValue(b.priority)
            .compareTo(PriorityHelper.getPriorityValue(a.priority));
      });

      _tasks = tasks;
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new task
  Future<void> createTask(Task task) async {
    try {
      await DatabaseHelper.instance.createTask(task);
      await loadTasks();
    } catch (e) {
      debugPrint('Error creating task: $e');
      rethrow;
    }
  }

  // Update existing task
  Future<void> updateTask(Task task) async {
    try {
      await DatabaseHelper.instance.updateTask(task);
      await loadTasks();
    } catch (e) {
      debugPrint('Error updating task: $e');
      rethrow;
    }
  }

  // Toggle task completion
  Future<void> toggleTaskCompletion(Task task) async {
    try {
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await DatabaseHelper.instance.updateTask(updatedTask);
      await loadTasks();
    } catch (e) {
      debugPrint('Error toggling task: $e');
      rethrow;
    }
  }

  // Delete task
  Future<void> deleteTask(int id) async {
    try {
      await DatabaseHelper.instance.deleteTask(id);
      await loadTasks();
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow;
    }
  }

  // Get task by id
  Task? getTaskById(int id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }
}
