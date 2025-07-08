import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hris/app/data/providers/api_service.dart';

class TestApiScreen extends StatefulWidget {
  @override
  _TestApiScreenState createState() => _TestApiScreenState();
}

class _TestApiScreenState extends State<TestApiScreen> {
  final ApiService _apiService = Get.find<ApiService>();
  List<Map<String, dynamic>> departments = [];
  List<Map<String, dynamic>> leaveTypes = [];
  String statusMessage = '';

  @override
  void initState() {
    super.initState();
    testApis();
  }

  Future<void> testApis() async {
    setState(() {
      statusMessage = 'Testing APIs...';
    });

    try {
      // Test departments
      final deptsResponse = await _apiService.getDepartments();
      if (deptsResponse.success) {
        setState(() {
          departments = deptsResponse.data ?? [];
          statusMessage = 'Departments loaded: ${departments.length}';
        });
        print('Departments data: ${departments}');
      } else {
        setState(() {
          statusMessage = 'Failed to load departments: ${deptsResponse.message}';
        });
        print('Departments error: ${deptsResponse.message}');
      }

      // Test leave types
      final leaveTypesResponse = await _apiService.getLeaveTypes();
      if (leaveTypesResponse.success) {
        setState(() {
          leaveTypes = leaveTypesResponse.data ?? [];
          statusMessage += '\nLeave types loaded: ${leaveTypes.length}';
        });
        print('Leave types data: ${leaveTypes}');
      } else {
        setState(() {
          statusMessage += '\nFailed to load leave types: ${leaveTypesResponse.message}';
        });
        print('Leave types error: ${leaveTypesResponse.message}');
      }
    } catch (e) {
      setState(() {
        statusMessage = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('API Test')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: $statusMessage'),
            SizedBox(height: 20),
            Text('Departments:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...departments.map((dept) => Text('- ${dept['name']} (ID: ${dept['id']})')),
            SizedBox(height: 20),
            Text('Leave Types:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...leaveTypes.map((type) => Text('- ${type['name']} (ID: ${type['id']})')),
          ],
        ),
      ),
    );
  }
}
