import 'package:flutter/material.dart';
import 'package:we_care_ai/models/ai_analysis_result.dart';

class AIFeedbackWidget extends StatelessWidget {
  final CaregiverFeedback feedback;
  final bool showDetailedFeedback;

  const AIFeedbackWidget({
    Key? key,
    required this.feedback,
    this.showDetailedFeedback = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with overall feedback
            _buildHeader(),
            const SizedBox(height: 12),

            // Quality and compliance scores
            _buildScores(),
            const SizedBox(height: 12),

            // Detailed feedback
            if (showDetailedFeedback) ...[
              _buildDetailedFeedback(),
              const SizedBox(height: 12),
            ],

            // Suggestions
            if (feedback.suggestions.isNotEmpty)
              _buildSuggestions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _buildFeedbackIcon(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Analysis Result',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                feedback.overallFeedback,
                style: TextStyle(
                  fontSize: 14,
                  color: _getFeedbackColor(feedback.complianceScore),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        _buildScoreBadge(),
      ],
    );
  }

  Widget _buildFeedbackIcon() {
    IconData icon;
    Color color;

    if (feedback.complianceScore >= 90) {
      icon = Icons.check_circle;
      color = Colors.green;
    } else if (feedback.complianceScore >= 70) {
      icon = Icons.warning_amber;
      color = Colors.orange;
    } else {
      icon = Icons.error;
      color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildScoreBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getScoreColor(feedback.complianceScore),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '${feedback.complianceScore.toStringAsFixed(0)}%',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildScores() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildScoreItem('Quality', feedback.qualityScore, Colors.blue),
        _buildScoreItem('Compliance', feedback.complianceScore, Colors.green),
      ],
    );
  }

  Widget _buildScoreItem(String label, double score, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          '${score.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: score / 100,
          backgroundColor: Colors.grey[200],
          color: color,
          minHeight: 6,
        ),
      ],
    );
  }

  Widget _buildDetailedFeedback() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detailed Feedback',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...feedback.feedback.map((message) => _buildFeedbackItem(message)),
      ],
    );
  }

  Widget _buildFeedbackItem(String message) {
    bool isPositive = message.contains('Excellent') || 
                     message.contains('Good') || 
                     message.contains('successfully');
    bool isWarning = message.contains('improvement') || 
                    message.contains('issues') || 
                    message.contains('concerns');
    bool isCritical = message.contains('significant') || 
                     message.contains('safety') || 
                     message.contains('immediately');

    Color iconColor;
    IconData icon;

    if (isPositive) {
      icon = Icons.check_circle;
      iconColor = Colors.green;
    } else if (isWarning) {
      icon = Icons.warning_amber;
      iconColor = Colors.orange;
    } else if (isCritical) {
      icon = Icons.error;
      iconColor = Colors.red;
    } else {
      icon = Icons.info;
      iconColor = Colors.blue;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Suggestions for Improvement',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...feedback.suggestions.map((suggestion) => _buildSuggestionItem(suggestion)),
      ],
    );
  }

  Widget _buildSuggestionItem(String suggestion) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb, color: Colors.yellow[700], size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              suggestion,
              style: const TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Color _getFeedbackColor(double complianceScore) {
    if (complianceScore >= 90) return Colors.green;
    if (complianceScore >= 70) return Colors.orange;
    return Colors.red;
  }

  Color _getScoreColor(double complianceScore) {
    if (complianceScore >= 90) return Colors.green;
    if (complianceScore >= 70) return Colors.orange;
    return Colors.red;
  }
}

class AIComplianceIndicator extends StatelessWidget {
  final double complianceScore;
  final String complianceText;
  final bool showDetails;

  const AIComplianceIndicator({
    Key? key,
    required this.complianceScore,
    required this.complianceText,
    this.showDetails = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getComplianceColor(complianceScore).withOpacity(0.1),
        border: Border.all(color: _getComplianceColor(complianceScore), width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Status Icon
          Icon(
            _getComplianceIcon(complianceScore),
            color: _getComplianceColor(complianceScore),
            size: 28,
          ),
          const SizedBox(width: 12),

          // Text Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Compliance Status',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  complianceText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getComplianceColor(complianceScore),
                  ),
                ),
                if (showDetails)
                  Text(
                    '${complianceScore.toStringAsFixed(0)}% compliant',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ),

          // Progress Indicator
          if (showDetails)
            Container(
              width: 60,
              height: 60,
              child: Stack(
                children: [
                  CircularProgressIndicator(
                    value: complianceScore / 100,
                    strokeWidth: 4,
                    color: _getComplianceColor(complianceScore),
                    backgroundColor: Colors.grey[200],
                  ),
                  Center(
                    child: Text(
                      '${complianceScore.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getComplianceColor(complianceScore),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  IconData _getComplianceIcon(double score) {
    if (score >= 90) return Icons.verified;
    if (score >= 70) return Icons.check_circle;
    if (score >= 50) return Icons.warning_amber;
    return Icons.error;
  }

  Color _getComplianceColor(double score) {
    if (score >= 90) return Colors.green;
    if (score >= 70) return Colors.orange;
    return Colors.red;
  }
}

class AIQualityIndicator extends StatelessWidget {
  final double qualityScore;
  final bool isHighQuality;
  final bool isGoodQuality;

  const AIQualityIndicator({
    Key? key,
    required this.qualityScore,
    required this.isHighQuality,
    required this.isGoodQuality,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _getQualityColor().withOpacity(0.1),
        border: Border.all(color: _getQualityColor(), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getQualityIcon(),
            color: _getQualityColor(),
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            _getQualityText(),
            style: TextStyle(
              fontSize: 12,
              color: _getQualityColor(),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getQualityIcon() {
    if (isHighQuality) return Icons.star;
    if (isGoodQuality) return Icons.check_circle;
    return Icons.warning_amber;
  }

  Color _getQualityColor() {
    if (isHighQuality) return Colors.green;
    if (isGoodQuality) return Colors.orange;
    return Colors.red;
  }

  String _getQualityText() {
    if (isHighQuality) return 'High Quality';
    if (isGoodQuality) return 'Good Quality';
    return 'Low Quality';
  }
}