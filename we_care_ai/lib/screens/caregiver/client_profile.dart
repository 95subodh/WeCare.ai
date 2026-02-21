import 'package:flutter/material.dart';
import 'package:we_care_ai/models/client.dart';
import 'package:we_care_ai/models/medical_condition.dart';
import 'package:we_care_ai/models/allergy.dart';

/// Screen for viewing detailed client information
class ClientProfileScreen extends StatelessWidget {
  final Client client;

  const ClientProfileScreen({
    Key? key,
    required this.client,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(client.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to edit client profile
            },
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 16),
            _buildBasicInfo(),
            const SizedBox(height: 16),
            _buildMedicalInformation(),
            const SizedBox(height: 16),
            _buildEmergencyContacts(),
            const SizedBox(height: 16),
            _buildCarePreferences(),
            const SizedBox(height: 16),
            _buildNotes(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue[100],
              child: Text(
                client.name[0],
                style: const TextStyle(fontSize: 32, color: Colors.blue),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Age: ${_calculateAge(client.dateOfBirth)}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gender: ${client.gender}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Room: ${client.roomNumber}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Basic Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Date of Birth', _formatDate(client.dateOfBirth)),
            _buildInfoRow('Admission Date', _formatDate(client.admissionDate)),
            _buildInfoRow('Primary Diagnosis', client.primaryDiagnosis),
            _buildInfoRow('Secondary Diagnosis', client.secondaryDiagnosis ?? 'None'),
            _buildInfoRow('Mobility Level', client.mobilityLevel),
            _buildInfoRow('Dietary Restrictions', client.dietaryRestrictions ?? 'None'),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalInformation() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medical Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            
            // Medical Conditions
            if (client.medicalConditions.isNotEmpty) ...[
              Text(
                'Medical Conditions',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...client.medicalConditions.map((condition) => _buildMedicalCondition(condition)).toList(),
              const SizedBox(height: 12),
            ],
            
            // Allergies
            if (client.allergies.isNotEmpty) ...[
              Text(
                'Allergies',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...client.allergies.map((allergy) => _buildAllergy(allergy)).toList(),
              const SizedBox(height: 12),
            ],
            
            // Medications
            if (client.currentMedications.isNotEmpty) ...[
              Text(
                'Current Medications',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...client.currentMedications.map((medication) => _buildMedication(medication)).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emergency Contacts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (client.emergencyContacts.isNotEmpty)
              ...client.emergencyContacts.map((contact) => _buildContact(contact)).toList()
            else
              const Text('No emergency contacts listed'),
          ],
        ),
      ),
    );
  }

  Widget _buildCarePreferences() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Care Preferences',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Preferred Language', client.preferredLanguage ?? 'English'),
            _buildInfoRow('Religious Preferences', client.religiousPreferences ?? 'None'),
            _buildInfoRow('Activity Preferences', client.activityPreferences ?? 'None specified'),
            _buildInfoRow('Food Preferences', client.foodPreferences ?? 'None specified'),
            if (client.specialInstructions != null) ...[
              const SizedBox(height: 8),
              Text(
                'Special Instructions:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(client.specialInstructions!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotes() {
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
            const SizedBox(height: 12),
            if (client.notes != null && client.notes!.isNotEmpty)
              Text(client.notes!)
            else
              const Text('No additional notes'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalCondition(MedicalCondition condition) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.medical_information, color: Colors.red[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  condition.name,
                  style: TextStyle(
                    color: Colors.red[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Diagnosed: ${_formatDate(condition.diagnosisDate)}',
                  style: TextStyle(color: Colors.red[600], fontSize: 12),
                ),
                if (condition.description != null)
                  Text(
                    condition.description!,
                    style: TextStyle(color: Colors.red[600], fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergy(Allergy allergy) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: Colors.orange[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allergy.name,
                  style: TextStyle(
                    color: Colors.orange[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Severity: ${allergy.severity}',
                  style: TextStyle(color: Colors.orange[600], fontSize: 12),
                ),
                if (allergy.reaction != null)
                  Text(
                    'Reaction: ${allergy.reaction!}',
                    style: TextStyle(color: Colors.orange[600], fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedication(String medication) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.medication, color: Colors.blue[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              medication,
              style: TextStyle(
                color: Colors.blue[800],
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContact(Map<String, String> contact) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            contact['name'] ?? 'Unknown',
            style: TextStyle(
              color: Colors.green[800],
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            contact['relationship'] ?? '',
            style: TextStyle(color: Colors.green[600], fontSize: 12),
          ),
          Text(
            contact['phone'] ?? '',
            style: TextStyle(color: Colors.green[600], fontSize: 12),
          ),
          if (contact['email'] != null)
            Text(
              contact['email']!,
              style: TextStyle(color: Colors.green[600], fontSize: 12),
            ),
        ],
      ),
    );
  }

  int _calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    final age = today.year - birthDate.year;
    final monthComparison = today.month - birthDate.month;
    final dayComparison = today.day - birthDate.day;
    
    if (monthComparison < 0 || (monthComparison == 0 && dayComparison < 0)) {
      return age - 1;
    }
    
    return age;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}