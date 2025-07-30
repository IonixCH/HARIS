import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/settings_service.dart';
import '../../../data/providers/api_service.dart';
import '../../../widgets/server_settings_dialog.dart';
import '../../../widgets/connection_status_widget.dart';
import '../../../config/app_theme.dart';

class ServerSettingsTestPage extends StatelessWidget {
  final SettingsService _settingsService = Get.find<SettingsService>();
  final ApiService _apiService = Get.find<ApiService>();

  ServerSettingsTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Server Settings Test'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Settings Card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.settings, color: AppTheme.primaryColor),
                        SizedBox(width: 8),
                        Text(
                          'Current Server Settings',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow('Host:', _settingsService.currentHost),
                          _buildInfoRow(
                            'Port:',
                            _settingsService.currentPort.toString(),
                          ),
                          _buildInfoRow(
                            'Protocol:',
                            _settingsService.useHttps ? 'HTTPS' : 'HTTP',
                          ),
                          _buildInfoRow('Full URL:', _settingsService.baseUrl),
                          _buildInfoRow(
                            'API URL:',
                            _settingsService.fullApiUrl,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Connection Status Card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wifi, color: AppTheme.primaryColor),
                        SizedBox(width: 8),
                        Text(
                          'Connection Status',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      child: ConnectionStatusWidget(showDetails: true),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Action Buttons
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showServerSettings(context),
                  icon: Icon(Icons.settings),
                  label: Text('Open Server Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),

                SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: _testConnection,
                  icon: Icon(Icons.wifi_find),
                  label: Text('Test Connection'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),

                SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: _resetSettings,
                  icon: Icon(Icons.refresh),
                  label: Text('Reset to Defaults'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ),

            Spacer(),

            // Quick Presets
            Text(
              'Quick Presets',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _settingsService.predefinedConfigs
                  .map(
                    (config) => OutlinedButton(
                      onPressed: () => _applyPreset(config),
                      child: Text(
                        '${config.name}\n${config.url}',
                        textAlign: TextAlign.center,
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.all(12),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontFamily: 'monospace', color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  void _showServerSettings(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ServerSettingsDialog(),
    );

    if (result == true) {
      Get.snackbar(
        'Settings Updated',
        'Server configuration has been updated successfully!',
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        colorText: Colors.green,
        icon: Icon(Icons.check_circle, color: Colors.green),
      );
    }
  }

  void _testConnection() async {
    Get.dialog(
      Center(
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Testing connection...'),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final success = await _apiService.testConnection();
      Get.back(); // Close loading dialog

      Get.snackbar(
        success ? 'Connection Successful' : 'Connection Failed',
        success
            ? 'Successfully connected to ${_settingsService.baseUrl}'
            : 'Could not connect to ${_settingsService.baseUrl}',
        backgroundColor: success
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        colorText: success ? Colors.green : Colors.red,
        icon: Icon(
          success ? Icons.check_circle : Icons.error,
          color: success ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar(
        'Connection Error',
        'Error testing connection: $e',
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        colorText: Colors.red,
        icon: Icon(Icons.error, color: Colors.red),
      );
    }
  }

  void _resetSettings() async {
    await _settingsService.resetToDefaults();
    Get.snackbar(
      'Settings Reset',
      'Server settings have been reset to defaults',
      backgroundColor: Colors.blue.withValues(alpha: 0.1),
      colorText: Colors.blue,
      icon: Icon(Icons.refresh, color: Colors.blue),
    );
  }

  void _applyPreset(ServerConfig config) async {
    final success = await _settingsService.updateServerSettings(
      host: config.host,
      port: config.port,
      useHttps: config.useHttps,
    );

    if (success) {
      Get.snackbar(
        'Preset Applied',
        'Applied ${config.name} configuration',
        backgroundColor: Colors.blue.withValues(alpha: 0.1),
        colorText: Colors.blue,
        icon: Icon(Icons.check, color: Colors.blue),
      );
    }
  }
}
