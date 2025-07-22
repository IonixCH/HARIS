import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/settings_service.dart';

class SimpleServerDialog extends StatefulWidget {
  const SimpleServerDialog({super.key});

  @override
  State<SimpleServerDialog> createState() => _SimpleServerDialogState();
}

class _SimpleServerDialogState extends State<SimpleServerDialog> {
  final SettingsService _settingsService = Get.find<SettingsService>();
  
  late TextEditingController _urlController;
  bool _isLoading = false;
  String? _connectionStatus;
  
  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: _settingsService.baseUrl);
  }
  
  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }
  
  Future<void> _testAndSave() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = null;
    });
    
    try {
      final url = _urlController.text.trim();
      
      // Parse URL
      final uri = Uri.tryParse(url);
      if (uri == null) {
        setState(() {
          _connectionStatus = 'Invalid URL format';
          _isLoading = false;
        });
        return;
      }
      
      final host = uri.host;
      final port = uri.hasPort ? uri.port : (uri.scheme == 'https' ? 443 : 80);
      final useHttps = uri.scheme == 'https';
      
      // Update settings
      final success = await _settingsService.updateServerSettings(
        host: host,
        port: port,
        useHttps: useHttps,
      );
      
      if (!success) {
        setState(() {
          _connectionStatus = 'Failed to save settings';
          _isLoading = false;
        });
        return;
      }
      
      // Test connection
      final connectionOk = await _settingsService.testConnection();
      
      setState(() {
        _connectionStatus = connectionOk ? 'Connection successful!' : 'Connection failed - check URL and server';
        _isLoading = false;
      });
      
      if (connectionOk) {
        // Close dialog after 1 second
        Future.delayed(Duration(seconds: 1), () {
          if (mounted) Navigator.of(context).pop(true);
        });
      }
      
    } catch (e) {
      setState(() {
        _connectionStatus = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }
  
  void _usePreset(String url) {
    _urlController.text = url;
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.settings, color: Theme.of(context).primaryColor),
          SizedBox(width: 8),
          Text('Server Settings'),
        ],
      ),
      content: Container(
        width: double.maxFinite,
        constraints: BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick presets
            Text(
              'Quick Options:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPresetChip('Localhost', 'http://localhost:8069'),
                _buildPresetChip('Android Emu', 'http://10.0.2.2:8069'),
                _buildPresetChip('Local IP', 'http://192.168.1.100:8069'),
              ],
            ),
            
            SizedBox(height: 16),
            Divider(),
            SizedBox(height: 16),
            
            // Manual URL input
            Text(
              'Server URL:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                hintText: 'http://localhost:8069 or https://abc123.ngrok-free.app',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
                helperText: 'Enter complete URL with http:// or https://',
                helperMaxLines: 2,
              ),
            ),
            
            SizedBox(height: 16),
            
            // Connection status
            if (_connectionStatus != null)
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _connectionStatus!.contains('successful') 
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _connectionStatus!.contains('successful')
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _connectionStatus!.contains('successful')
                          ? Icons.check_circle
                          : Icons.error,
                      color: _connectionStatus!.contains('successful')
                          ? Colors.green
                          : Colors.red,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _connectionStatus!,
                        style: TextStyle(
                          color: _connectionStatus!.contains('successful')
                              ? Colors.green.shade800
                              : Colors.red.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _testAndSave,
          child: _isLoading
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('Test & Save'),
        ),
      ],
    );
  }
  
  Widget _buildPresetChip(String label, String url) {
    return ActionChip(
      label: Text(label),
      onPressed: () => _usePreset(url),
      backgroundColor: Colors.blue.shade50,
      side: BorderSide(color: Colors.blue.shade200),
    );
  }
}
