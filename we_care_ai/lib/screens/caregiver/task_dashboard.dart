import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:we_care_ai/models/caregiver.dart';
import 'package:we_care_ai/models/task.dart';
import 'package:we_care_ai/models/user.dart';
import 'package:we_care_ai/services/auth_service.dart';
import 'package:we_care_ai/services/task_service.dart';
import 'package:we_care_ai/widgets/task_list.dart';
import 'package:we_care_ai/screens/caregiver/task_completion_screen.dart';
import 'package:intl/intl.dart';

/// Main dashboard screen for caregivers to manage their tasks
class TaskDashboardScreen extends StatefulWidget {
  const TaskDashboardScreen({Key? key}) : super(key: key);

  @override
  State<TaskDashboardScreen> createState() => _TaskDashboardScreenState();
}

class _TaskDashboardScreenState extends State<TaskDashboardScreen> {
  late TaskService _taskService;
  late AuthService _authService;
  late Stream<List<Task>> _tasksStream;
  late Stream<Map<String, dynamic>> _statisticsStream;
  String? _selectedTaskId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService();
    _authService = Provider.of<AuthService>(context, listen: false);
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        _tasksStream = _taskService.getTasksForCaregiver(user.id);
        _statisticsStream = _getStatisticsStream(user.id);
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error initializing data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Stream<Map<String, dynamic>> _getStatisticsStream(String caregiverId) {
    return Stream.periodic(const Duration(seconds: 30)).asyncMap((_) async {
      return await _taskService.getTaskStatistics(caregiverId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Navigate to notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Navigate to profile
            },
          ),
        ],
      ),
      drawer: _buildDrawer(user),
      body: _isLoading
          ? _buildLoadingIndicator()
          : _buildDashboardContent(user),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add new task or quick actions
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDrawer(User? user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.name ?? 'Caregiver'),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (user?.name ?? 'C')[0],
                style: const TextStyle(fontSize: 30, color: Colors.blue),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Task History'),
            onTap: () {
              // Navigate to task history
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              // Navigate to settings
              Navigator.pop(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              _authService.signOut();
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/login',
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildDashboardContent(User? user) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh data
        await _initializeData();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildHeaderSection(user),
            const SizedBox(height: 16),
            _buildStatisticsCards(),
            const SizedBox(height: 16),
            _buildTasksSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(User? user) {
    final now = DateTime.now();
    final greeting = _getGreeting(now);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[600]!, Colors.blue[800]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user?.name ?? 'Caregiver',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            DateFormat.yMMMMd().format(now),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting(DateTime time) {
    final hour = time.hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Widget _buildStatisticsCards() {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _statisticsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildStatisticsSkeleton();
        }

        if (snapshot.hasError) {
          return _buildErrorCard(snapshot.error.toString());
        }

        final stats = snapshot.data ?? {};
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildStatisticCard(
                'Total Tasks',
                stats['totalTasks']?.toString() ?? '0',
                Colors.blue,
                Icons.task,
              ),
              const SizedBox(width: 12),
              _buildStatisticCard(
                'Completed',
                stats['completedTasks']?.toString() ?? '0',
                Colors.green,
                Icons.check_circle,
              ),
              const SizedBox(width: 12),
              _buildStatisticCard(
                'Completion Rate',
                '${(stats['completionRate'] ?? 0.0).toStringAsFixed(0)}%',
                Colors.orange,
                Icons.bar_chart,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatisticsSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildSkeletonCard(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSkeletonCard(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSkeletonCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        color: Colors.red[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error, color: Colors.red[800]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Error loading statistics: $error',
                  style: TextStyle(color: Colors.red[800]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasksSection() {
    return StreamBuilder<List<Task>>(
      stream: _tasksStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildErrorWidget(snapshot.error.toString());
        }

        final tasks = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Today\'s Tasks',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            TaskList(
              tasks: tasks,
              onTaskTap: (task) => _navigateToTaskDetail(task),
              onTaskStart: (task) => _startTask(task),
              onTaskComplete: (task) => _completeTask(task),
              selectedTaskId: _selectedTaskId,
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error loading tasks',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToTaskDetail(Task task) {
    setState(() {
      _selectedTaskId = task.id;
    });
    // Navigate to task detail screen
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => TaskDetailScreen(task: task),
    //   ),
    // );
  }

  Future<void> _startTask(Task task) async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        await _taskService.startTask(task.id, user.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task started successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error starting task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _completeTask(Task task) async {
    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TaskCompletionScreen(task: task),
        ),
      );
      
      if (result == true) {
        // Task completed successfully, refresh the list
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error completing task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}