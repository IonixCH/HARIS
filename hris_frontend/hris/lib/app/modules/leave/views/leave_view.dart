import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/app_theme.dart';
import '../controllers/leave_controller.dart';

class LeaveView extends GetView<LeaveController> {
  const LeaveView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: SafeArea(
        child: Stack(
          children: [
            // Background kotak-kotak kalau kamu punya (disabled)
            // Container(
            //   decoration: const BoxDecoration(
            //     image: DecorationImage(
            //       image: AssetImage('assets/bg_grid.png'),
            //       fit: BoxFit.cover,
            //     ),
            //   ),
            // ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 160,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(color: AppTheme.primaryColor),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: const CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.arrow_back,
                            color: Color(0xFF2567E8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        "Leave Request",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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

                // Body putih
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
                            const Text("Department"),
                            const SizedBox(height: 6),
                            Obx(
                              () => controller.isLoadingData.value
                                  ? const CircularProgressIndicator()
                                  : TextFormField(
                                      controller: TextEditingController(
                                        text: controller.department.value,
                                      ),
                                      readOnly: true,
                                      decoration: InputDecoration(
                                        prefixIcon: const Icon(Icons.business),
                                        border: const OutlineInputBorder(),
                                        hintText: 'Department',
                                        filled: true,
                                        fillColor: Colors.grey.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                    ),
                            ),

                            const SizedBox(height: 20),
                            const Text("Leave Type"),
                            const SizedBox(height: 6),
                            Obx(
                              () => controller.isLoadingData.value
                                  ? const CircularProgressIndicator()
                                  : DropdownButtonFormField<String>(
                                      value: controller.leaveType.value.isEmpty
                                          ? null
                                          : controller.leaveType.value,
                                      items: controller.leaveTypes
                                          .map(
                                            (type) => DropdownMenuItem(
                                              value: type['name'].toString(),
                                              child: Text(
                                                type['name'].toString(),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) =>
                                          controller.leaveType.value =
                                              val ?? '',
                                      decoration: const InputDecoration(
                                        prefixIcon: Icon(Icons.category),
                                        border: OutlineInputBorder(),
                                        hintText: 'Select Leave Type',
                                      ),
                                    ),
                            ),

                            const SizedBox(height: 20),
                            const Text("Leave Date From"),
                            const SizedBox(height: 6),
                            TextField(
                              controller: controller.dateFromController,
                              readOnly: true,
                              onTap: controller.pickDateFrom,
                              decoration: const InputDecoration(
                                hintText: "Choose start date",
                                prefixIcon: Icon(Icons.calendar_today),
                                border: OutlineInputBorder(),
                              ),
                            ),

                            const SizedBox(height: 20),
                            const Text("Leave Date To"),
                            const SizedBox(height: 6),
                            TextField(
                              controller: controller.dateToController,
                              readOnly: true,
                              onTap: controller.pickDateTo,
                              decoration: const InputDecoration(
                                hintText: "Choose end date",
                                prefixIcon: Icon(Icons.calendar_today),
                                border: OutlineInputBorder(),
                              ),
                            ),

                            const SizedBox(height: 20),
                            const Text("Reason"),
                            const SizedBox(height: 6),
                            TextField(
                              controller: controller.reasonController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText: "Add a reason for leave here ...",
                                border: OutlineInputBorder(),
                              ),
                            ),

                            const SizedBox(height: 40),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: Obx(
                                () => ElevatedButton(
                                  onPressed: controller.isLoading.value
                                      ? null
                                      : controller.submitLeave,
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    backgroundColor: Color(0xFF2567E8),
                                  ),
                                  child: controller.isLoading.value
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                      : const Text(
                                          "Submit",
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
