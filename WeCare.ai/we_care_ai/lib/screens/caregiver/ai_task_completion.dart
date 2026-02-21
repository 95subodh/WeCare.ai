import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:we_care_ai/models/ai_analysis_result.dart';
import 'package:we_care_ai/models/task.dart';
import 'package:we_care_ai/services/ai_photo_service.dart';
import 'package:we_care_ai/services/photo_service.dart';
import 'package:we_care_ai/services/compliance_service.dart';
import 'package:we_care_ai/services/task_service.dart';
import 'package:we_care_ai/widgets/ai_feedback_widget.dart';
import 'package:we_care_ai/widgets/ai_compliance_indicator.dart';

class AITaskCompletionScreen extends StatefulWidget {
  final Task task;
  final PhotoService photoService;
  final AIPhotoService aiPhotoService;
  final ComplianceService complianceService;
  final TaskService taskService;

  const AITaskCompletionScreen({
    Key? key,
    required this.task,
    required this.photoService,
    required this.aiPhotoService,
    required this.complianceService,
    required this.taskService,
  }) : super(key: key);

  @override
  _AITaskCompletionScreenState createState() => _AITaskCompletionScreenState();
}

class _AITaskCompletionScreenState extends State<AITaskCompletionScreen> {
  late CameraController _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isTakingPhoto = false;
  bool _isAnalyzing = false;
  List<File> _capturedPhotos = [];
  List<PhotoAnalysisResult> _analysisResults = [];
  List<CaregiverFeedback> _feedbackResults = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        _cameraController = CameraController(
          _cameras[0],
          ResolutionPreset.high,
        );
        await _cameraController.initialize();
        if (!mounted) return;
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      print('Camera initialization failed: $e');
    }
  }

  Future<void> _takePhoto() async {
    if (!_isCameraInitialized || _isTakingPhoto) return;

    setState(() {
      _isTakingPhoto = true;
    });

    try {
      final XFile photo = await _cameraController.takePicture();
      final File photoFile = File(photo.path);
      
      setState(() {
        _capturedPhotos.add(photoFile);
        _isTakingPhoto = false;
      });

      // Analyze photo with AI
      await _analyzePhoto(photoFile);
    } catch (e) {
      print('Photo capture failed: $e');
      setState(() {
        _isTakingPhoto = false;
      });
    }
  }

  Future<void> _analyzePhoto(File photoFile) async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final result = await widget.aiPhotoService.analyzePhoto(photoFile, widget.task);
      final feedback = widget.aiPhotoService.getCaregiverFeedback(result);

      setState(() {
        _analysisResults.add(result);
        _feedbackResults.add(feedback);
        _isAnalyzing = false;
      });
    } catch (e) {
      print('AI analysis failed: $e');
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _completeTask() async {
    try {
      // Upload all photos with AI analysis
      for (int i = 0; i < _capturedPhotos.length; i++) {
        await widget.photoService.uploadPhoto(
          imageFile: _capturedPhotos[i],
          taskId: widget.task.id,
          clientId: widget.task.clientId,
          description: 'AI-analyzed photo for ${widget.task.title}',
          taskType: widget.task.type,
        );
      }

      // Mark task as completed
      await widget.taskService.completeTask(widget.task.id);

      // Show completion dialog
      _showCompletionDialog();
    } catch (e) {
      print('Task completion failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to complete task: $e')),
      );
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Task Completed Successfully!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Photos have been uploaded and analyzed.'),
              const SizedBox(height: 16),
              _buildComplianceSummary(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to task dashboard
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildComplianceSummary() {
    if (_analysisResults.isEmpty) return Container();

    final avgQuality = _analysisResults.fold(0.0, (sum, result) => sum + result.qualityScore) / _analysisResults.length;
    final avgCompliance = _analysisResults.fold(0.0, (sum, result) => sum + result.overallCompliance) / _analysisResults.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Summary:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Average Quality Score: ${avgQuality.toStringAsFixed(1)}%'),
        Text('Average Compliance Score: ${avgCompliance.toStringAsFixed(1)}%'),
        const SizedBox(height: 16),
        if (_feedbackResults.isNotEmpty) ...[
          const Text('Feedback:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._feedbackResults.map((feedback) => 
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feedback.overallFeedback, style: TextStyle(
                  color: _getFeedbackColor(feedback.overallCompliance),
                  fontWeight: FontWeight.bold,
                )),
                ...feedback.feedback.map((f) => Text('• $f', style: const TextStyle(fontSize: 12))),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Color _getFeedbackColor(double complianceScore) {
    if (complianceScore >= 90) return Colors.green;
    if (complianceScore >= 70) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AI Task Completion - ${widget.task.title}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: _showTaskDetails,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Task Information
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.task.title,
                    style: Theme.of(context).textTheme.headline6,
                  ),
                  const SizedBox(height: 8),
                  Text(widget.task.description),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(widget.task.type.toUpperCase()),
                        backgroundColor: _getTaskTypeColor(widget.task.type),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(widget.task.priority.toUpperCase()),
                        backgroundColor: _getPriorityColor(widget.task.priority),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Camera Preview
          if (_isCameraInitialized)
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: CameraPreview(_cameraController),
            ),
          if (!_isCameraInitialized && !_isTakingPhoto)
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Camera not available')),
            ),

          const SizedBox(height: 16),

          // AI Analysis Status
          if (_analysisResults.isNotEmpty)
            _buildAnalysisResults(),

          const SizedBox(height: 16),

          // Captured Photos
          if (_capturedPhotos.isNotEmpty)
            _buildCapturedPhotos(),
        ],
      ),
    );
  }

  Widget _buildAnalysisResults() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Analysis Results', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricCard('Quality', _analysisResults.last.qualityScore, Colors.blue),
                _buildMetricCard('Compliance', _analysisResults.last.overallCompliance, Colors.green),
                _buildMetricCard('Faces', _analysisResults.last.facesDetected.toDouble(), Colors.orange),
              ],
            ),
            const SizedBox(height: 12),
            if (_analysisResults.last.hasComplianceIssues)
              _buildIssuesList(_analysisResults.last.complianceFlags, 'Compliance Issues'),
            if (_analysisResults.last.hasSafetyIssues)
              _buildIssuesList(_analysisResults.last.safetyIssues, 'Safety Issues'),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, double value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value is int ? value.toString() : '${value.toStringAsFixed(1)}%',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildIssuesList(List<String> issues, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        const SizedBox(height: 4),
        ...issues.map((issue) => Text('• $issue', style: const TextStyle(fontSize: 12))),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCapturedPhotos() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Captured Photos', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: _capturedPhotos.length,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Image.file(
                    _capturedPhotos[index],
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    if (_isTakingPhoto || _isAnalyzing) {
      return FloatingActionButton(
        onPressed: null,
        child: const CircularProgressIndicator(color: Colors.white),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FloatingActionButton.extended(
          onPressed: _takePhoto,
          label: const Text('Take Photo'),
          icon: const Icon(Icons.camera_alt),
          backgroundColor: Colors.blue,
        ),
        const SizedBox(width: 16),
        if (_capturedPhotos.isNotEmpty)
          FloatingActionButton.extended(
            onPressed: _completeTask,
            label: const Text('Complete Task'),
            icon: const Icon(Icons.check),
            backgroundColor: Colors.green,
          ),
      ],
    );
  }

  void _showTaskDetails() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(widget.task.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Description: ${widget.task.description}'),
                const SizedBox(height: 8),
                Text('Type: ${widget.task.type}'),
                const SizedBox(height: 8),
                Text('Priority: ${widget.task.priority}'),
                const SizedBox(height: 8),
                Text('Client: ${widget.task.clientId}'),
                const SizedBox(height: 8),
                Text('Created: ${widget.task.createdAt.toString()}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Color _getTaskTypeColor(String type) {
    switch (type) {
      case 'medication': return Colors.red[100]!;
      case 'hygiene': return Colors.blue[100]!;
      case 'meal': return Colors.orange[100]!;
      case 'exercise': return Colors.green[100]!;
      default: return Colors.grey[100]!;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high': return Colors.red[100]!;
      case 'medium': return Colors.orange[100]!;
      case 'low': return Colors.green[100]!;
      default: return Colors.grey[100]!;
    }
  }
}