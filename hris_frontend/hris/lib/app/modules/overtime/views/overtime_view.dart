import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/overtime_controller.dart';

class OvertimeView extends GetView<OvertimeController> {
  const OvertimeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            //HEADER
            Container(
              height: 150,
              padding: const EdgeInsets.only(left: 16, right: 16, top: 30),
              color: Color(0xFF2567E8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.arrow_back, color: Color(0xFF2567E8)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Overtime Request',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.toNamed('/test-api'),
                    child: const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.api, color: Color(0xFF2567E8)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -30),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Department (Read-only, Auto-filled)
                        const Text("Department"),
                        const SizedBox(height: 6),
                        Obx(() => TextFormField(
                          controller: TextEditingController(
                            text: controller.department.value,
                          ),
                          readOnly: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.business),
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                            ),
                            hintText: 'Department',
                            filled: true,
                            fillColor: Colors.grey.withValues(alpha: 0.1),
                          ),
                        )),
                        const SizedBox(height: 20),

                        // Overtime Type Dropdown
                        const Text("Overtime Type"),
                        const SizedBox(height: 6),
                        Obx(() => controller.isLoadingOvertimeTypes.value
                          ? const CircularProgressIndicator()
                          : DropdownButtonFormField<String>(
                              value: controller.selectedOvertimeType.value.isEmpty
                                  ? null
                                  : controller.selectedOvertimeType.value,
                              items: controller.overtimeTypes
  .map((type) => DropdownMenuItem<String>(
        value: type['name'],
        child: Text(
          '${type['name']} (${type['type']}, ${type['duration_type']})',
          style: const TextStyle(fontSize: 16),
        ),
      ))
  .toList(),
                              onChanged: (value) {
                                controller.selectedOvertimeType.value = value ?? '';
                              },
                              decoration: InputDecoration(
                                hintText: 'Select Overtime Type',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                prefixIcon: const Icon(Icons.category),
                              ),
                            ),
                        ),
                        const SizedBox(height: 20),

                        // Date From
                        const Text("Date From"),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: controller.dateFromController,
                          readOnly: true,
                          onTap: controller.pickDateFrom,
                          decoration: InputDecoration(
                            hintText: 'Select start date and time',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Date To
                        const Text("Date To"),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: controller.dateToController,
                          readOnly: true,
                          onTap: controller.pickDateTo,
                          decoration: InputDecoration(
                            hintText: 'Select end date and time',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            prefixIcon: const Icon(Icons.calendar_today_outlined),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Calculated Hours (Read-only)
                        const Text("Calculated Hours"),
                        const SizedBox(height: 6),
                        Obx(() => Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.grey[100],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time, color: Colors.grey),
                              const SizedBox(width: 12),
                              Text(
                                _formatHours(controller.calculatedHours.value),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        )),
                        const SizedBox(height: 30),

                        // Submit Button
                        Obx(() => SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: controller.isLoading.value 
                              ? null 
                              : controller.submitOvertime,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2567E8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: controller.isLoading.value
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'Submit',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatHours(double hours) {
    final int jam = hours.floor();
    final int menit = ((hours - jam) * 60).round();
    if (jam > 0 && menit > 0) {
      return '$jam hours $menit minutes';
    } else if (jam > 0) {
      return '$jam hours';
    } else {
      return '$menit minutes';
    }
  }
}