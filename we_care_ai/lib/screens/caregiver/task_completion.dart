import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:we_care_ai/models/task.dart';
import 'package:we_care_ai/models/user.dart';
import 'package:we_care_ai/services/auth_service.dart';
import 'package:we_care_ai/services/photo_service.dart';
import 'package:we_care_ai/services/task_service.dart';
import 'package:we_care_ai/services/location_service.dart';

/// Screen for completing tasks with photo verification
class TaskCompletionScreen extends StatefulWidget {
  final Task task;

  const TaskCompletionScreen({
    Key? key,
    required this.task,
  }) : super(key: key);

  @override
  State<TaskCompletionScreen> createState() => _TaskCompletionScreenState();
}

class _TaskCompletionScreenState extends State<TaskCompletionScreen> {
  late TaskService _taskService;
  late PhotoService _photoService;
  late LocationService _locationService;
  late AuthService _authService;
  
  List<File> _capturedPhotos = [];
  String _notes = '';
  bool _isUploading = false;
  bool _isVerifying = false;
  Map<String, dynamic> _imageAnalysisResults = {};
  String? _locationData;

  @override
  void initState() {
    super.initState();
    _taskService = TaskService();
    _photoService = PhotoService();
    _locationService = LocationService();
    _authService = Provider.of<AuthService>(context, listen: false);
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    try {
      final location = await _locationService.getCurrentLocation();
      if (location != null) {
        _locationData = location.toString();
      }
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complete Task: ${widget.task.title}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshLocation,
            tooltip: 'Refresh Location',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTaskInfo(),
          const SizedBox(height: 16),
          _buildPhotoSection(),
          const SizedBox(height: 16),
          _buildNotesSection(),
          const SizedBox(height: 16),
          _buildLocationInfo(),
          const SizedBox(height: 16),
          _buildImageAnalysisResults(),
          const SizedBox(height: 16),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildTaskInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(_getTaskIcon(widget.task.type), color: _getTaskColor(widget.task.type)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.task.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(widget.task.description),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Scheduled: ${_formatTime(widget.task.scheduledTime)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.camera_alt),
                const SizedBox(width: 8),
                Text(
                  'Photo Verification',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                Text(
                  '${_capturedPhotos.length}/3 photos',
                  style: TextStyle(
                    color: _capturedPhotos.length >= 2 ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_capturedPhotos.isNotEmpty)
              _buildPhotoGrid(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _capturedPhotos.length >= 3 ? null : _capturePhoto,
                    icon: const Icon(Icons.camera),
                    label: const Text('Capture Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _capturedPhotos.length >= 3 ? Colors.grey : Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (_capturedPhotos.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: _clearPhotos,
                    icon: const Icon(Icons.delete),
                    label: const Text('Clear'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollablePhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: _capturedPhotos.length,
      itemBuilder: (context, index) {
        return _photoService.buildPhotoPreview(_capturedPhotos[index]);
      },
    );
  }

  Widget _buildNotesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Additional Notes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Add any additional notes about this task...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
              onChanged: (value) {
                setState(() {
                  _notes = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on),
                const SizedBox(width: 8),
                Text(
                  'Location',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _locationData ?? 'Location not available',
              style: TextStyle(
                color: _locationData != null ? Colors.black : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageAnalysisResults() {
    if (_imageAnalysisResults.isEmpty) return Container();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Image Analysis Results',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            _buildAnalysisResult('Medication Identified', _imageAnalysisResults['medication'] ?? 'Unknown'),
            _buildAnalysisResult('Dosage Confirmed', _imageAnalysisResults['dosage'] ?? 'Unknown'),
            _buildAnalysisResult('Meal Type', _imageAnalysisResults['mealType'] ?? 'Unknown'),
            _buildAnalysisResult('Quality Score', '${_imageAnalysisResults['qualityScore'] ?? 0}/100'),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisResult(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_isUploading)
              const LinearProgressIndicator(),
            if (_isUploading)
              const SizedBox(height: 12),
            if (_isUploading)
              Text(
                'Uploading photos and completing task...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isUploading ? null : _completeTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle),
                        const SizedBox(width: 8),
                        Text(_isUploading ? 'Processing...' : 'Complete Task'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    if (_capturedPhotos.length < 2) {
      return FloatingActionButton(
        onPressed: _capturePhoto,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.camera_alt),
      );
    }
    return null;
  }

  Future<void> _capturePhoto() async {
    if (_capturedPhotos.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 3 photos allowed'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final photo = await _photoService.capturePhoto();
    if (photo != null) {
      setState(() {
        _capturedPhotos.add(photo);
      });
    }
  }

  void _clearPhotos() {
    setState(() {
      _capturedPhotos.clear();
    });
  }

  Future<void> _refreshLocation() async {
    try {
      final location = await _locationService.getCurrentLocation();
      if (location != null) {
        setState(() {
          _locationData = location.toString();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error refreshing location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _completeTask() async {
    if (_isUploading) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Upload photos if any were captured
      List<String> photoUrls = [];
      if (_capturedPhotos.isNotEmpty) {
        photoUrls = await _photoService.uploadMultiplePhotos(
          _capturedPhotos,
          user.companyId,
          user.id,
          widget.task.id,
        );
      }

      // Analyze images if photos were captured
      if (_capturedPhotos.isNotEmpty) {
        setState(() {
          _isVerifying = true;
        });
        _imageAnalysisResults = await _analyzeImages(_capturedPhotos);
        setState(() {
          _isVerifying = false;
        });
      }

      // Complete the task
      await _taskService.completeTaskWithVerification(
        widget.task.id,
        user.id,
        widget.task.clientId,
        photoUrls,
        _imageAnalysisResults,
        _locationData,
        _notes,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task completed successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true); // Return success
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error completing task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<Map<String, dynamic>> _analyzeImages(List<File> images) async {
    // Simulate image analysis
    // In a real implementation, this would call an AI service
    await Future.delayed(const Duration(seconds: 2));

    return {
      'medication': 'Paracetamol 500mg',
      'dosage': 'Confirmed',
      'mealType': 'Breakfast',
      'qualityScore': 85,
      'analysisTime': DateTime.now().toIso8601String(),
    };
  }

  IconData _getTaskIcon(TaskType type) {
    switch (type) {
      case TaskType.medication:
        return Icons.medication;
      case TaskType.meal:
        return Icons.restaurant;
      case TaskType.hygiene:
        return Icons.shower;
      case TaskType.exercise:
        return Icons.fitness_center;
      case TaskType.companionship:
        return Icons.face;
      case TaskType.medical_appointment:
        return Icons.event;
      case TaskType.shopping:
        return Icons.shopping_cart;
      default:
        return Icons.task;
    }
  }

  Color _getTaskColor(TaskType type) {
    switch (type) {
      case TaskType.medication:
        return Colors.blue;
      case TaskType.meal:
        return Colors.orange;
      case TaskType.hygiene:
        return Colors.teal;
      case TaskType.exercise:
        return Colors.green;
      case TaskType.companionship:
        return Colors.purple;
      case TaskType.medical_appointment:
        return Colors.red;
      case TaskType.shopping:
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}