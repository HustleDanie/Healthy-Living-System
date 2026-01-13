import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/openai_service.dart';
import '../../state/app_state.dart';

class SleepSetupScreen extends StatefulWidget {
  const SleepSetupScreen({super.key});

  @override
  State<SleepSetupScreen> createState() => _SleepSetupScreenState();
}

class _SleepSetupScreenState extends State<SleepSetupScreen> {
  TimeOfDay _bedTime = const TimeOfDay(hour: 22, minute: 30);
  bool _enableAlarm = true;
  
  // AI integration variables
  Map<String, List<Map<String, String>>> _busyHours = {};
  bool _isLoading = false;
  List<Map<String, dynamic>>? _sleepSuggestions;
  final OpenAIService _openAIService = OpenAIService();
  
  final List<String> _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Sleep Setup'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1565C0)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Color(0xFF1565C0)),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, 
              '/home', 
              (route) => false,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sleep Setup', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Configure your sleep preferences and schedule', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            
            // Basic Sleep Settings
            _buildBasicSettingsCard(),
            
            const SizedBox(height: 24),
            
            // Schedule Analysis Section
            _buildScheduleAnalysisSection(),
            
            const SizedBox(height: 24),
            
            // AI Suggestions (if available)
            if (_sleepSuggestions != null) _buildAISuggestions(),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicSettingsCard() {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.settings,
                        color: Colors.blue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Basic Sleep Settings',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Target Sleep Hours (from personalization)
                Row(
                  children: [
                    const Icon(Icons.bedtime, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Text('Target Sleep Hours: ${appState.dailySleepRequirement.round()}h'),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Personalized",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Set during personalization - ${appState.dailySleepRequirement.toStringAsFixed(1)} hours per night",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Bedtime'),
                  subtitle: Text(_bedTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: _selectBedTime,
                ),
                SwitchListTile(
                  title: const Text('Enable Sleep Alarm'),
                  value: _enableAlarm,
                  activeColor: Colors.blue,
                  onChanged: (value) => setState(() => _enableAlarm = value),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduleAnalysisSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.work,
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Weekly Schedule Analysis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Add your busy hours for each day to get AI-powered sleep schedule recommendations:',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ..._weekdays.map((day) => _buildDayScheduleInput(day)).toList(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _analyzeSchedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isLoading ? 'Analyzing...' : 'Analyze Schedule',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            if (_isLoading) ...[
              const SizedBox(height: 16),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('AI is analyzing your schedule...'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayScheduleInput(String day) {
    final busyHours = _busyHours[day] ?? [];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                day,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              IconButton(
                onPressed: () => _addBusyHour(day),
                icon: const Icon(Icons.add, color: Color(0xFF1565C0)),
                iconSize: 20,
              ),
            ],
          ),
          if (busyHours.isEmpty)
            const Text(
              'No busy hours added',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            )
          else
            ...busyHours.asMap().entries.map((entry) {
              final index = entry.key;
              final busyHour = entry.value;
              return _buildBusyHourRow(day, index, busyHour);
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildBusyHourRow(String day, int index, Map<String, String> busyHour) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${busyHour['start']} - ${busyHour['end']}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          IconButton(
            onPressed: () => _removeBusyHour(day, index),
            icon: const Icon(Icons.remove_circle, color: Color(0xFF1565C0)),
            iconSize: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestions() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.bedtime,
                    color: Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'AI Sleep Recommendations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._sleepSuggestions!.map((suggestion) => _buildSuggestionCard(suggestion)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionCard(Map<String, dynamic> suggestion) {
    final status = suggestion['status'] ?? '';
    final meetsTarget = status.toLowerCase().contains('meets goal');
    final day = suggestion['day'] ?? '';
    final sleepStart = suggestion['sleep_start'] ?? '';
    final sleepEnd = suggestion['sleep_end'] ?? '';
    final hours = suggestion['hours'] ?? 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: meetsTarget 
              ? [Colors.green.withOpacity(0.1), Colors.green.withOpacity(0.05)]
              : [Colors.orange.withOpacity(0.1), Colors.orange.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: meetsTarget 
              ? Colors.green.withOpacity(0.2)
              : Colors.orange.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                day,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: meetsTarget ? Colors.green : Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  meetsTarget ? 'Meets 8h goal ✅' : 'Below target ⚠️',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Sleep: $sleepStart - $sleepEnd (${hours}h)',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveSettings,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save'),
          ),
        ),
      ],
    );
  }

  void _addBusyHour(String day) async {
    final startTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    
    if (startTime != null) {
      final endTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: startTime.hour + 1, minute: startTime.minute),
      );
      
      if (endTime != null) {
        setState(() {
          _busyHours[day] ??= [];
          _busyHours[day]!.add({
            'start': '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
            'end': '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
          });
        });
      }
    }
  }

  void _removeBusyHour(String day, int index) {
    setState(() {
      _busyHours[day]!.removeAt(index);
      if (_busyHours[day]!.isEmpty) {
        _busyHours.remove(day);
      }
    });
  }

  Future<void> _analyzeSchedule() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final suggestions = await _openAIService.analyzeSleepSchedule(_busyHours);
      
      setState(() {
        _sleepSuggestions = suggestions;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sleep schedule analyzed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error analyzing schedule: ${e.toString()}'),
          backgroundColor: const Color(0xFF1565C0),
        ),
      );
    }
  }

  Future<void> _selectBedTime() async {
    final picked = await showTimePicker(context: context, initialTime: _bedTime);
    if (picked != null) setState(() => _bedTime = picked);
  }

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sleep settings saved!'), backgroundColor: Colors.green),
    );
    Navigator.pop(context);
  }
}