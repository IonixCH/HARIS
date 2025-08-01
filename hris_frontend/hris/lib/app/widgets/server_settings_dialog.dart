import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/settings_service.dart';
import '../config/app_theme.dart';
import 'app_widgets.dart';

class ServerSettingsDialog extends StatefulWidget {
  const ServerSettingsDialog({super.key});

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  final SettingsService _settingsService = Get.find<SettingsService>();

  late TextEditingController _hostController;
  late TextEditingController _portController;
  late bool _useHttps;

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _hostController = TextEditingController(text: _settingsService.currentHost);
    _portController = TextEditingController(
      text: _settingsService.currentPort.toString(),
    );
    _useHttps = _settingsService.useHttps;
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.settings, color: AppTheme.primaryColor),
          SizedBox(width: 8),
          Text('Server Settings'),
        ],
      ),
      content: Container(
        width: double.maxFinite,
        constraints: BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: AppErrorMessage(message: _errorMessage!),
                  ),

                // Quick presets
                Text(
                  'Quick Presets',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                ...(_settingsService.predefinedConfigs.map(
                  (config) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(config.name),
                    subtitle: Text(config.url),
                    trailing: IconButton(
                      icon: Icon(Icons.arrow_forward_ios, size: 16),
                      onPressed: () => _applyPreset(config),
                    ),
                    onTap: () => _applyPreset(config),
                  ),
                )),

                Divider(height: 32),

                // Manual configuration
                Text(
                  'Manual Configuration',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),

                // Protocol selection
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Protocol:',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<bool>(
                          value: false,
                          groupValue: _useHttps,
                          onChanged: (value) =>
                              setState(() => _useHttps = value!),
                        ),
                        Text('HTTP'),
                        SizedBox(width: 16),
                        Radio<bool>(
                          value: true,
                          groupValue: _useHttps,
                          onChanged: (value) =>
                              setState(() => _useHttps = value!),
                        ),
                        Text('HTTPS'),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 16),

                // Host field
                TextFormField(
                  controller: _hostController,
                  decoration: InputDecoration(
                    labelText: 'Server Host/IP',
                    hintText:
                        'localhost, 192.168.1.100, abc123.ngrok-free.app, etc.',
                    prefixIcon: Icon(Icons.dns),
                    border: OutlineInputBorder(),
                    helperText:
                        'For ngrok: use the subdomain without http/https',
                    helperMaxLines: 2,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Host is required';
                    }
                    // Remove common protocols if user accidentally includes them
                    final cleanValue = value
                        .trim()
                        .replaceFirst(RegExp(r'^https?://'), '')
                        .replaceFirst(RegExp(r'/$'), '');
                    if (cleanValue != value.trim()) {
                      _hostController.text = cleanValue;
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16),

                // Port field
                TextFormField(
                  controller: _portController,
                  decoration: InputDecoration(
                    labelText: 'Port',
                    hintText: '8070 (default), 80 (HTTP), 443 (HTTPS)',
                    prefixIcon: Icon(Icons.router),
                    border: OutlineInputBorder(),
                    helperText: 'For ngrok: use 80 (HTTP) or 443 (HTTPS)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Port is required';
                    }
                    final port = int.tryParse(value);
                    if (port == null || port <= 0 || port > 65535) {
                      return 'Please enter a valid port (1-65535)';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16),

                // Current URL preview
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preview URL:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        _buildPreviewUrl(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Get.back(),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: _isLoading ? null : _resetToDefaults,
          child: Text('Reset'),
        ),
        TextButton(
          onPressed: _isLoading ? null : _testConnection,
          child: Text('Test'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveSettings,
          child: _isLoading
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('Save'),
        ),
      ],
    );
  }

  void _applyPreset(ServerConfig config) {
    setState(() {
      _hostController.text = config.host;
      _portController.text = config.port.toString();
      _useHttps = config.useHttps;
      _errorMessage = null;
    });
  }

  String _cleanHost(String host) {
    // Remove protocol and trailing slash
    return host
        .trim()
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceFirst(RegExp(r'/$'), '');
  }

  String _buildPreviewUrl() {
    final protocol = _useHttps ? 'https' : 'http';
    final host = _hostController.text.trim().isEmpty
        ? 'localhost'
        : _cleanHost(_hostController.text.trim());
    final port = _portController.text.trim().isEmpty
        ? '8070'
        : _portController.text.trim();
    final portInt = int.tryParse(port) ?? 8070;

    // Handle standard ports
    if ((protocol == 'https' && portInt == 443) ||
        (protocol == 'http' && portInt == 80)) {
      return '$protocol://$host/api';
    }

    return '$protocol://$host:$port/api';
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final host = _cleanHost(_hostController.text.trim());
      final port = int.parse(_portController.text.trim());

      // Create a temporary service for testing
      final tempService = SettingsService();
      await tempService.updateServerSettings(
        host: host,
        port: port,
        useHttps: _useHttps,
      );

      final success = await tempService.testConnection();

      if (success) {
        Get.snackbar(
          'Connection Test',
          'Successfully connected to the server!',
          icon: Icon(Icons.check_circle, color: Colors.green),
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          colorText: Colors.green,
        );
      } else {
        setState(() {
          _errorMessage =
              'Failed to connect to the server. Please check your settings and ensure the server is running.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Connection test failed: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final host = _cleanHost(_hostController.text.trim());
      final port = int.parse(_portController.text.trim());

      final success = await _settingsService.updateServerSettings(
        host: host,
        port: port,
        useHttps: _useHttps,
      );

      if (success) {
        Get.back(result: true);
        Get.snackbar(
          'Settings Saved',
          'Server settings updated successfully!',
          icon: Icon(Icons.check_circle, color: Colors.green),
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          colorText: Colors.green,
        );
      } else {
        setState(() {
          _errorMessage = 'Failed to save settings. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error saving settings: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resetToDefaults() async {
    await _settingsService.resetToDefaults();
    setState(() {
      _hostController.text = _settingsService.currentHost;
      _portController.text = _settingsService.currentPort.toString();
      _useHttps = _settingsService.useHttps;
      _errorMessage = null;
    });

    Get.snackbar(
      'Settings Reset',
      'Settings have been reset to defaults',
      icon: Icon(Icons.refresh, color: AppTheme.primaryColor),
    );
  }
}
