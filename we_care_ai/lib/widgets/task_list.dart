import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:we_care_ai/models/task.dart';
import 'package:we_care_ai/models/task_status_extension.dart';

/// Widget for displaying a list of tasks
class TaskList extends StatelessWidget {
  final List<Task> tasks;
  final Function(Task) onTaskTap;
  final Function(Task) onTaskStart;
  final Function(Task) onTaskComplete;
  final String? selectedTaskId;

  const TaskList({
    Key? key,
    required this.tasks,
    required this.onTaskTap,
    required this.onTaskStart,
    required this.onTaskComplete,
    this.selectedTaskId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskListItem(
          task: task,
          isSelected: selectedTaskId == task.id,
          onTaskTap: onTaskTap,
          onTaskStart: onTaskStart,
          onTaskComplete: onTaskComplete,
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks for today',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for new tasks',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual task list item widget
class TaskListItem extends StatelessWidget {
  final Task task;
  final bool isSelected;
  final Function(Task) onTaskTap;
  final Function(Task) onTaskStart;
  final Function(Task) onTaskComplete;

  const TaskListItem({
    Key? key,
    required this.task,
    required this.isSelected,
    required this.onTaskTap,
    required this.onTaskStart,
    required this.onTaskComplete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: isSelected ? 4 : 1,
      color: isSelected ? Colors.blue[50] : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onTaskTap(task),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTaskHeader(context),
              const SizedBox(height: 12),
              _buildTaskDetails(context),
              const SizedBox(height: 12),
              _buildTaskActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskHeader(BuildContext context) {
    return Row(
      children: [
        _buildTaskIcon(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                task.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildTaskStatusChip(context),
      ],
    );
  }

  Widget _buildTaskIcon() {
    IconData icon;
    Color color;

    switch (task.type) {
      case TaskType.medication:
        icon = Icons.medication;
        color = Colors.blue;
        break;
      case TaskType.meal:
        icon = Icons.restaurant;
        color = Colors.orange;
        break;
      case TaskType.hygiene:
        icon = Icons.shower;
        color = Colors.teal;
        break;
      case TaskType.exercise:
        icon = Icons.fitness_center;
        color = Colors.green;
        break;
      case TaskType.companionship:
        icon = Icons.face;
        color = Colors.purple;
        break;
      case TaskType.medical_appointment:
        icon = Icons.event;
        color = Colors.red;
        break;
      case TaskType.shopping:
        icon = Icons.shopping_cart;
        color = Colors.brown;
        break;
      default:
        icon = Icons.task;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildTaskStatusChip(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String statusText;

    switch (task.status) {
      case TaskStatus.pending:
        backgroundColor = Colors.orange[100]!;
        textColor = Colors.orange[800]!;
        statusText = 'Pending';
        break;
      case TaskStatus.in_progress:
        backgroundColor = Colors.blue[100]!;
        textColor = Colors.blue[800]!;
        statusText = 'In Progress';
        break;
      case TaskStatus.completed:
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[800]!;
        statusText = 'Completed';
        break;
      case TaskStatus.missed:
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[800]!;
        statusText = 'Missed';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTaskDetails(BuildContext context) {
    return Row(
      children: [
        _buildTimeInfo(),
        const SizedBox(width: 16),
        _buildPriorityIndicator(),
        const SizedBox(width: 16),
        _buildClientInfo(context),
      ],
    );
  }

  Widget _buildTimeInfo() {
    final timeFormat = DateFormat.jm();
    final timeText = timeFormat.format(task.scheduledTime);

    return Row(
      children: [
        Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          timeText,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityIndicator() {
    Color color;
    String priorityText;

    switch (task.priority) {
      case TaskPriority.high:
        color = Colors.red;
        priorityText = 'High';
        break;
      case TaskPriority.medium:
        color = Colors.orange;
        priorityText = 'Medium';
        break;
      case TaskPriority.low:
        color = Colors.blue;
        priorityText = 'Low';
        break;
      case TaskPriority.general:
        color = Colors.grey;
        priorityText = 'General';
        break;
    }

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          priorityText,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildClientInfo(BuildContext context) {
    return InkWell(
      onTap: () {
        // Navigate to client profile
        // In a real app, you would pass the client ID and navigate to the profile screen
      },
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Icon(Icons.person, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Client: ${task.clientId}', // In real app, this would be the client name
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'View Profile',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskActions(BuildContext context) {
    if (task.status == TaskStatus.completed) {
      return _buildCompletedActions(context);
    } else if (task.status == TaskStatus.in_progress) {
      return _buildInProgressActions(context);
    } else {
      return _buildPendingActions(context);
    }
  }

  Widget _buildPendingActions(BuildContext context) {
    return Row(
      children: [
        if (task.isOverdue)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, size: 16, color: Colors.red[700]),
                  const SizedBox(width: 8),
                  Text(
                    'Overdue',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: () => onTaskStart(task),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_arrow, size: 16),
                SizedBox(width: 8),
                Text('Start Task'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInProgressActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => onTaskComplete(task),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 16),
                SizedBox(width: 8),
                Text('Complete Task'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () => onTaskTap(task),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            side: BorderSide(color: Colors.grey[300]!),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.remove_red_eye, size: 16),
              SizedBox(width: 8),
              Text('View Details'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: Colors.green[700]),
                const SizedBox(width: 8),
                Text(
                  'Completed',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (task.completedTime != null)
                  Text(
                    DateFormat.jm().format(task.completedTime!),
                    style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}