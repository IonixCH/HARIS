import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/settings_service.dart';
import '../data/providers/api_service.dart';

class ConnectionStatusWidget extends StatefulWidget {
  final bool showDetails;
  
  const ConnectionStatusWidget({
    super.key,
    this.showDetails = false,
  });

  @override
  State<ConnectionStatusWidget> createState() => _ConnectionStatusWidgetState();
}

class _ConnectionStatusWidgetState extends State<ConnectionStatusWidget> {
  final SettingsService _settingsService = Get.find<SettingsService>();
  final ApiService _apiService = Get.find<ApiService>();
  
  bool? _isConnected;
  bool _isChecking = false;
  
  @override
  void initState() {
    super.initState();
    if (widget.showDetails) {
      _checkConnection();
    }
  }
  
  Future<void> _checkConnection() async {
    if (_isChecking) return;
    
    setState(() {
      _isChecking = true;
    });
    
    try {
      final result = await _apiService.testConnection();
      if (mounted) {
        setState(() {
          _isConnected = result;
          _isChecking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnected = false;
          _isChecking = false;
        });
      }
    }
  }
  
  Color get _statusColor {
    if (_isChecking) return Colors.orange;
    if (_isConnected == null) return Colors.grey;
    return _isConnected! ? Colors.green : Colors.red;
  }
  
  String get _statusText {
    if (_isChecking) return 'Checking...';
    if (_isConnected == null) return 'Unknown';
    return _isConnected! ? 'Connected' : 'Disconnected';
  }
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.showDetails ? _checkConnection : null,
      child: Obx(() => Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.showDetails ? 16 : 12, 
          vertical: widget.showDetails ? 12 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(widget.showDetails ? 12 : 20),
        ),
        child: widget.showDetails ? _buildDetailedView() : _buildCompactView(),
      )),
    );
  }
  
  String get _serverTypeHint {
    final host = _settingsService.currentHost.toLowerCase();
    final port = _settingsService.currentPort;
    final isHttps = _settingsService.useHttps;
    
    if (host.contains('ngrok')) {
      return isHttps ? '🔒 Ngrok (HTTPS)' : '🌐 Ngrok (HTTP)';
    } else if (host == 'localhost' || host == '127.0.0.1') {
      return '🏠 Local Server';
    } else if (host == '10.0.2.2') {
      return '📱 Android Emulator';
    } else if (host.startsWith('192.168.') || host.startsWith('10.') || host.startsWith('172.')) {
      return '🏢 Local Network';
    } else {
      return isHttps ? '🔒 Remote Server' : '🌐 Remote Server';
    }
  }
  
  Widget _buildCompactView() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: _statusColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 8),
        Text(
          _serverTypeHint.split(' ')[0], // Just the emoji
          style: TextStyle(fontSize: 12),
        ),
        SizedBox(width: 4),
        Text(
          _settingsService.currentHost.length > 15 
            ? '${_settingsService.currentHost.substring(0, 12)}...'
            : _settingsService.currentHost,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
  
  Widget _buildDetailedView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _statusColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _statusText,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _serverTypeHint,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.showDetails)
              Icon(
                Icons.refresh,
                color: Colors.white,
                size: 16,
              ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          _settingsService.baseUrl,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 11,
            fontFamily: 'monospace',
          ),
        ),
        if (_isConnected == false && !_isChecking)
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Tap to retry',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}
