import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/auth_service.dart';

class LeaveController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  var department = ''.obs;
  var leaveType = ''.obs;
  var isLoading = false.obs;
  var isLoadingData = false.obs;

  final leaveTypes = <Map<String, dynamic>>[].obs;

  final staticLeaveTypes = [
    'Paid Time Off',
    'Sick Time Off',
    'Unpaid',
    'Compensatory Days',
    'Extra Hours',
    'Parental Leaves',
    'Training Time Off',
    'Annual Leave',
    'Sick Leave',
    'Emergency Leave',
    'Personal Leave',
    'Maternity Leave',
    'Paternity Leave',
  ];

  final dateFromController = TextEditingController();
  final dateToController = TextEditingController();
  final reasonController = TextEditingController();

  // Observable variables
  final selectedDateFrom = DateTime.now().obs;
  final selectedDateTo = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  // Set department berdasarkan user yang login
  void _setUserDepartment() {
    final authService = Get.find<AuthService>();
    final user = authService.currentUser;

    if (user?.departmentName != null && user!.departmentName!.isNotEmpty) {
      // Langsung pakai nama department lengkap tanpa dipotong
      department.value = user.departmentName!;
      Get.log('Auto-filled department: ${user.departmentName}');
    }
  }

  Future<void> loadInitialData() async {
    isLoadingData.value = true;

    await loadLeaveTypes();
    _setUserDepartment();

    isLoadingData.value = false;
  }

  Future<void> loadLeaveTypes() async {
    try {
      Get.log('🔄 Loading leave types from API...');
      final response = await _apiService.getLeaveTypes();

      if (response.success && response.data != null) {
        leaveTypes.value = response.data!;
        Get.log('✅ Loaded ${leaveTypes.length} leave types from API:');
        for (var type in leaveTypes) {
          Get.log('   - ID: ${type['id']}, Name: ${type['name']}');
        }
      } else {
        Get.log(
          '⚠️ API failed, using fallback leave types: ${response.message}',
        );
        // Fallback to static leave types if API fails
        leaveTypes.value = staticLeaveTypes
            .map(
              (type) => {
                'id': staticLeaveTypes.indexOf(type) + 1,
                'name': type,
              },
            )
            .toList();
        Get.log('📋 Fallback types loaded: ${leaveTypes.length} types');
      }
    } catch (e) {
      Get.log('❌ Error loading leave types: $e');
      // Fallback to static leave types
      leaveTypes.value = staticLeaveTypes
          .map(
            (type) => {'id': staticLeaveTypes.indexOf(type) + 1, 'name': type},
          )
          .toList();
      Get.log('🔄 Using fallback leave types: ${leaveTypes.length} types');
    }
  }

  void pickDateFrom() async {
    DateTime? datePicked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDateFrom.value,
      firstDate: DateTime.now(), // Minimum tanggal hari ini
      lastDate: DateTime(2100),
    );
    if (datePicked != null) {
      selectedDateFrom.value = datePicked;
      dateFromController.text = DateFormat('yyyy-MM-dd').format(datePicked);

      // Auto-clear date To jika sudah ada dan lebih awal dari date From yang baru
      if (dateToController.text.isNotEmpty) {
        DateTime dateTo = DateFormat('yyyy-MM-dd').parse(dateToController.text);
        if (dateTo.isBefore(datePicked)) {
          dateToController.clear();
          Get.snackbar(
            'Tanggal Diperbarui',
            'Tanggal selesai telah dihapus karena lebih awal dari tanggal mulai yang baru.',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
            icon: Icon(Icons.date_range, color: Colors.white),
          );
        }
      }
    }
  }

  void pickDateTo() async {
    DateTime? datePicked = await showDatePicker(
      context: Get.context!,
      initialDate: selectedDateTo.value,
      firstDate:
          DateTime.now(), // Fix: gunakan DateTime.now() bukan selectedDateFrom
      lastDate: DateTime(2100),
    );
    if (datePicked != null) {
      selectedDateTo.value = datePicked;
      dateToController.text = DateFormat('yyyy-MM-dd').format(datePicked);

      // Validasi: pastikan date To tidak lebih awal dari date From
      if (dateFromController.text.isNotEmpty) {
        DateTime dateFrom = DateFormat(
          'yyyy-MM-dd',
        ).parse(dateFromController.text);
        if (datePicked.isBefore(dateFrom)) {
          Get.snackbar(
            'Tanggal Tidak Valid',
            'Tanggal selesai tidak boleh lebih awal dari tanggal mulai.',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
            icon: Icon(Icons.warning, color: Colors.white),
          );
          dateToController.clear();
          return;
        }
      }
    }
  }

  Future<void> submitLeave() async {
    // Validate form
    if (department.value.isEmpty ||
        leaveType.value.isEmpty ||
        dateFromController.text.isEmpty ||
        dateToController.text.isEmpty ||
        reasonController.text.isEmpty) {
      Get.snackbar(
        'Form Incomplete',
        'Please fill out all required fields before submitting.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(8),
        borderRadius: 8,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.warning, color: Colors.white),
      );
      return;
    }

    try {
      isLoading.value = true;

      // Check authentication first and try to refresh if needed
      final authService = Get.find<AuthService>();
      if (!authService.isLoggedIn || authService.sessionToken.isEmpty) {
        Get.log(
          '❌ Authentication failed: isLoggedIn=${authService.isLoggedIn}, token=${authService.sessionToken.length} chars',
        );
        Get.snackbar(
          'Perlu Login',
          'Silakan login terlebih dahulu untuk mengajukan permohonan cuti.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          icon: Icon(Icons.login, color: Colors.white),
        );
        Get.offNamed('/login');
        return;
      }

      // Additional session validation - try to refresh user data to ensure session is still valid
      try {
        Get.log('🔄 Validating session...');
        // This will throw an error if session is invalid
        await _apiService.getLeaveTypes();
        Get.log('✅ Session validation successful');
      } catch (sessionError) {
        Get.log('❌ Session validation failed: $sessionError');
        Get.snackbar(
          'Sesi Berakhir',
          'Sesi login Anda telah berakhir. Silakan login kembali untuk melanjutkan.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          icon: Icon(Icons.refresh, color: Colors.white),
        );
        Get.offNamed('/login');
        return;
      }

      Get.log('📤 Submitting leave request...');
      Get.log(
        '🔑 Session token: ${authService.sessionToken.substring(0, 10)}...',
      );
      Get.log(
        '📋 Form data: Department=${department.value}, LeaveType=${leaveType.value}, From=${dateFromController.text}, To=${dateToController.text}',
      );

      // Prepare data for Odoo
      final leaveTypeId = _getLeaveTypeId(leaveType.value);
      final leaveData = {
        'employee_id': 1,
        'holiday_status_id': leaveTypeId,
        'department_name': department.value, // Langsung pakai nama department
        'request_date_from': dateFromController.text,
        'request_date_to': dateToController.text,
        'name': reasonController.text,
        'notes': reasonController.text,
        'auto_submit': true,
      };

      Get.log('📋 Leave data: $leaveData');
      Get.log(
        '🆔 Leave type ID resolved: $leaveTypeId for "${leaveType.value}"',
      );

      final response = await _apiService.submitLeaveRequest(leaveData);

      Get.log(
        '📥 API Response: success=${response.success}, message=${response.message}',
      );
      Get.log('📊 Response data: ${response.data}');

      if (response.success) {
        Get.log('✅ Leave request submitted successfully!');
        Get.snackbar(
          'Permohonan Cuti Berhasil',
          'Permohonan cuti Anda telah berhasil dikirim dan sedang menunggu persetujuan.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
          icon: Icon(Icons.check_circle, color: Colors.white),
        );

        // Clear form setelah berhasil
        _clearForm();

        // Refresh leave types untuk prevent cache issues
        Get.log('🔄 Refreshing leave types...');
        await loadLeaveTypes();

        // Don't navigate back immediately, let user see success message
        await Future.delayed(const Duration(seconds: 1));
        Get.back();
      } else {
        Get.log('❌ Server returned error: ${response.message}');
        // Store the response message for use in catch block
        throw Exception('SERVER_ERROR: ${response.message}');
      }
    } catch (e) {
      Get.log('❌ Submit error details: $e');
      Get.log('📱 Error type: ${e.runtimeType}');

      // Better error messages with more specific debugging
      String errorMessage = 'Gagal mengirim permohonan cuti';
      String errorTitle = 'Pengiriman Gagal';
      bool shouldLogout = false;

      final errorString = e.toString().toLowerCase();

      // First, try to parse backend error message if available
      if (errorString.startsWith('exception: server_error:')) {
        // Extract backend error message
        final backendMessage = e.toString().replaceFirst(
          'Exception: SERVER_ERROR: ',
          '',
        );

        // Translate backend messages to user-friendly Indonesian
        if (backendMessage.toLowerCase().contains('session expired') ||
            backendMessage.toLowerCase().contains('invalid session')) {
          errorTitle = 'Sesi Berakhir';
          errorMessage =
              'Sesi login Anda telah berakhir. Silakan login kembali untuk melanjutkan.';
          shouldLogout = true;
        } else if (backendMessage.toLowerCase().contains('authentication') ||
            backendMessage.toLowerCase().contains('login')) {
          errorTitle = 'Perlu Login';
          errorMessage = 'Silakan login terlebih dahulu untuk mengajukan cuti.';
          shouldLogout = true;
        } else if (backendMessage.toLowerCase().contains('employee profile') ||
            backendMessage.toLowerCase().contains('employee record')) {
          errorTitle = 'Data Belum Lengkap';
          errorMessage =
              'Data karyawan belum lengkap. Silakan hubungi bagian HR untuk melengkapi profil Anda.';
        } else if (backendMessage.toLowerCase().contains('working calendar') ||
            backendMessage.toLowerCase().contains('calendar not configured')) {
          errorTitle = 'Jadwal Kerja Belum Diatur';
          errorMessage =
              'Jadwal kerja Anda belum diatur dalam sistem. Silakan hubungi bagian HR untuk pengaturan jadwal kerja.';
        } else if (backendMessage.toLowerCase().contains(
              'insufficient leave',
            ) ||
            backendMessage.toLowerCase().contains('leave balance')) {
          errorTitle = 'Saldo Cuti Tidak Cukup';
          errorMessage =
              'Sisa cuti Anda tidak mencukupi untuk periode yang dipilih. Silakan periksa saldo cuti Anda.';
        } else if (backendMessage.toLowerCase().contains('date') &&
            backendMessage.toLowerCase().contains('invalid')) {
          errorTitle = 'Tanggal Tidak Valid';
          errorMessage =
              'Tanggal yang dipilih tidak valid. Pastikan tanggal mulai tidak lebih besar dari tanggal selesai.';
        } else if (backendMessage.toLowerCase().contains('permission') ||
            backendMessage.toLowerCase().contains('access')) {
          errorTitle = 'Akses Ditolak';
          errorMessage =
              'Anda tidak memiliki izin untuk melakukan tindakan ini. Silakan hubungi administrator.';
        } else {
          // Use backend message directly if it's already user-friendly
          errorTitle = 'Terjadi Kesalahan';
          errorMessage = backendMessage.isNotEmpty
              ? backendMessage
              : 'Terjadi kesalahan saat memproses permohonan cuti Anda.';
        }
      } else {
        // Fallback to client-side error detection with user-friendly messages
        if (errorString.contains('working calendar') ||
            errorString.contains('calendar not configured')) {
          errorTitle = 'Jadwal Kerja Belum Diatur';
          errorMessage =
              'Jadwal kerja Anda belum diatur dalam sistem. Silakan hubungi bagian HR untuk pengaturan jadwal kerja.';
          Get.log('📅 Working calendar configuration error detected');
        } else if (errorString.contains('server configuration') ||
            errorString.contains('rpc_error')) {
          errorTitle = 'Gangguan Sistem';
          errorMessage =
              'Sistem sedang mengalami gangguan. Silakan coba lagi dalam beberapa saat atau hubungi administrator.';
          Get.log('⚙️ Server configuration error detected');
        } else if (errorString.contains('failed to fetch') ||
            errorString.contains('clientexception')) {
          errorTitle = 'Gangguan Koneksi';
          errorMessage =
              'Terjadi gangguan koneksi. Permohonan cuti mungkin sudah berhasil dikirim. Silakan periksa riwayat cuti untuk memastikan.';
          Get.log('🌐 Network error detected');
        } else if (errorString.contains('session token') ||
            errorString.contains('401') ||
            errorString.contains('unauthorized')) {
          errorTitle = 'Sesi Berakhir';
          errorMessage =
              'Sesi login Anda telah berakhir. Silakan login kembali untuk melanjutkan.';
          shouldLogout = true;
          Get.log('🔑 Authentication error detected');
        } else if (errorString.contains('timeoutexception') ||
            errorString.contains('timeout')) {
          errorTitle = 'Waktu Habis';
          errorMessage =
              'Proses memakan waktu terlalu lama. Permohonan cuti mungkin sudah diproses. Silakan periksa riwayat cuti Anda.';
          Get.log('⏰ Timeout error detected');
        } else if (errorString.contains('socket') ||
            errorString.contains('network')) {
          errorTitle = 'Masalah Koneksi';
          errorMessage =
              'Koneksi internet bermasalah. Periksa koneksi internet Anda dan coba lagi.';
          Get.log('🔌 Socket/Network error detected');
        } else {
          errorTitle = 'Terjadi Kesalahan';
          errorMessage =
              'Terjadi kesalahan yang tidak terduga. Silakan coba lagi atau hubungi administrator jika masalah berlanjut.';
          Get.log('❓ Unknown error type');
        }
      }

      Get.snackbar(
        errorTitle,
        errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        icon: Icon(
          shouldLogout ? Icons.logout : Icons.error_outline,
          color: Colors.white,
        ),
      );

      if (shouldLogout) {
        await Future.delayed(const Duration(seconds: 2));
        Get.offNamed('/login');
      }
    } finally {
      isLoading.value = false;
      Get.log('🏁 Submit process completed');
    }
  }

  int _getLeaveTypeId(String leaveTypeName) {
    final leaveTypeItem = leaveTypes.firstWhere(
      (type) => type['name'] == leaveTypeName,
      orElse: () => {'id': 1},
    );
    return leaveTypeItem['id'] ?? 1;
  }

  void _clearForm() {
    Get.log('🧹 Clearing form data...');

    // Jangan clear department, biarkan tetap terisi dengan department user
    // department.value = '';
    final oldLeaveType = leaveType.value;
    leaveType.value = '';
    dateFromController.clear();
    dateToController.clear();
    reasonController.clear();

    Get.log(
      '📝 Form cleared: LeaveType changed from "$oldLeaveType" to "${leaveType.value}"',
    );

    // Set ulang department user
    _setUserDepartment();
    Get.log('🏢 Department reset to: ${department.value}');
  }

  // Method untuk reset form secara manual (jika diperlukan)
  void resetForm() {
    department.value = '';
    leaveType.value = '';
    dateFromController.clear();
    dateToController.clear();
    reasonController.clear();
  }

  @override
  void onClose() {
    dateFromController.dispose();
    dateToController.dispose();
    reasonController.dispose();
    super.onClose();
  }
}
