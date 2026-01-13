import 'package:flutter/material.dart';
import '../../services/openai_service.dart';

class SleepRecommendationScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? sleepSuggestions;
  
  const SleepRecommendationScreen({super.key, this.sleepSuggestions});

  @override
  State<SleepRecommendationScreen> createState() => _SleepRecommendationScreenState();
}

class _SleepRecommendationScreenState extends State<SleepRecommendationScreen> {
  bool _isLoading = false;
  String? _aiTips;
  final OpenAIService _openAIService = OpenAIService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Sleep Recommendations'),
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
            const Text('Sleep Recommendations', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('AI-powered personalized sleep insights', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            
            // Loading state
            if (_isLoading) ...[
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Getting AI recommendations...'),
                  ],
                ),
              ),
            ]
            // No recommendations state
            else if (widget.sleepSuggestions == null) ...[
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No recommendations yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Complete sleep setup to get personalized recommendations',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ]
            // Recommendations display
            else ...[
              // Sleep Schedule Recommendations
              _buildRecommendationsSection(),
              
              const SizedBox(height: 24),
              
              // AI Wellness Tips Section
              _buildWellnessTipsSection(),
              
              const SizedBox(height: 32),
              
              // Proceed Button
              _buildProceedButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weekly Sleep Schedule',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.sleepSuggestions!.length,
          itemBuilder: (context, index) {
            final suggestion = widget.sleepSuggestions![index];
            return _buildRecommendationCard(suggestion);
          },
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> suggestion) {
    final day = suggestion['day'] ?? '';
    final sleepStart = suggestion['sleep_start'] ?? '';
    final sleepEnd = suggestion['sleep_end'] ?? '';
    final hours = suggestion['hours'] ?? 0;
    final status = suggestion['status'] ?? '';
    final meetsTarget = status.toLowerCase().contains('meets goal');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Day
            Expanded(
              flex: 2,
              child: Text(
                day,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Sleep time with bed icon
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  const Icon(Icons.bed, size: 20, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    '$sleepStart - $sleepEnd',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            // Hours with alarm icon
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  const Icon(Icons.access_time, size: 20, color: Color(0xFF1565C0)),
                  const SizedBox(width: 4),
                  Text(
                    '${hours}h',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: meetsTarget ? Colors.green[100] : Colors.red[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                meetsTarget ? 'Meets Goal' : 'Below Target',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: meetsTarget ? Colors.green[800] : Colors.red[800],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWellnessTipsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(thickness: 1),
        const SizedBox(height: 16),
        const Text(
          'AI Wellness Tips',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        
        if (_aiTips != null) ...[
          _buildTipsCard(),
        ] else ...[
          _buildPlaceholderCard(),
        ],
        
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _getAITips,
            icon: const Icon(Icons.lightbulb_outline),
            label: const Text('Get AI Tip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[50]!, const Color(0xFF1565C0).withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            color: Colors.blue[600],
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _aiTips!,
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline,
            color: Colors.grey[500],
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tap "Get AI Tip" to receive personalized sleep advice based on your schedule',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProceedButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, '/sleep_logging'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: const Text(
          'Proceed to Sleep Logging',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _getAITips() async {
    if (widget.sleepSuggestions == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final tips = await _openAIService.getSleepTips(widget.sleepSuggestions!);
      setState(() {
        _aiTips = tips;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get AI tips: ${e.toString()}'),
            backgroundColor: const Color(0xFF1565C0),
          ),
        );
      }
    }
  }
}