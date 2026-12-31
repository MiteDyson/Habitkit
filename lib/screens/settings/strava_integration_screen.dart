import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../services/strava_auth_service.dart';
import '../../widgets/themed_card.dart';

class StravaIntegrationScreen extends StatefulWidget {
  const StravaIntegrationScreen({super.key});

  @override
  State<StravaIntegrationScreen> createState() => _StravaIntegrationScreenState();
}

class _StravaIntegrationScreenState extends State<StravaIntegrationScreen> {
  bool _isConnected = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() => _isLoading = true);
    final isConnected = await StravaAuthService.instance.isConnected();
    if (mounted) {
      setState(() {
        _isConnected = isConnected;
        _isLoading = false;
      });
    }
  }

  Future<void> _connect() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await StravaAuthService.instance.authenticate();
      if (mounted) {
        setState(() {
          _isConnected = success;
          _isLoading = false;
          if (!success) {
            _errorMessage = 'Connection cancelled or failed. Please check your credentials and try again.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Network error or invalid configuration: $e';
        });
      }
    }
  }

  Future<void> _disconnect() async {
    setState(() => _isLoading = true);
    await StravaAuthService.instance.disconnect();
    if (mounted) {
      setState(() {
        _isConnected = false;
        _isLoading = false;
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(
            LucideIcons.arrowLeft300,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'Strava Integration',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sync activities with your habits',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Connect your Strava account to import activities when you choose to sync. Your habit history remains stored locally.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.alertCircle300, color: Colors.red, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              ThemedCard(
                color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFC4C02).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(LucideIcons.activity300, color: Color(0xFFFC4C02)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Strava',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _isLoading
                                            ? Colors.grey
                                            : _isConnected
                                                ? Colors.green
                                                : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _isLoading
                                          ? 'Checking status...'
                                          : _isConnected
                                              ? 'Connected'
                                              : 'Not connected',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDark ? const Color(0xFFaaaaaa) : const Color(0xFF666666),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : _isConnected
                                  ? _disconnect
                                  : _connect,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isConnected
                                ? (isDark ? const Color(0xFF2a2a2a) : const Color(0xFFf0f0f0))
                                : const Color(0xFFFC4C02),
                            foregroundColor: _isConnected
                                ? (isDark ? Colors.white : Colors.black)
                                : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey),
                                )
                              : Text(
                                  _isConnected ? 'Disconnect' : 'Connect to Strava',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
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
