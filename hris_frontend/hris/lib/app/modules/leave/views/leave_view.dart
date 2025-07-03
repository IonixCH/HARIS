import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/leave_controller.dart';

class LeaveView extends GetView<LeaveController> {
  const LeaveView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background kotak-kotak kalau kamu punya
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/bg_grid.png'), // opsional
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header biru
                Container(
                  height: 150,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2567E8),
                  ),
                  child: Row(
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
                        "Leave Request",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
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
                            Obx(() => DropdownButtonFormField<String>(
                                  value: controller.department.value.isEmpty
                                      ? null
                                      : controller.department.value,
                                  items: controller.departments
                                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                                      .toList(),
                                  onChanged: (val) => controller.department.value = val ?? '',
                                  decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.business),
                                    border: OutlineInputBorder(),
                                  ),
                                )),

                            const SizedBox(height: 20),
                            const Text("Leave Type"),
                            const SizedBox(height: 6),
                            Obx(() => DropdownButtonFormField<String>(
                                  value: controller.leaveType.value.isEmpty
                                      ? null
                                      : controller.leaveType.value,
                                  items: controller.leaveTypes
                                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                                      .toList(),
                                  onChanged: (val) => controller.leaveType.value = val ?? '',
                                  decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.category),
                                    border: OutlineInputBorder(),
                                  ),
                                )),

                            const SizedBox(height: 20),
                            const Text("Leave Date"),
                            const SizedBox(height: 6),
                            TextField(
                              controller: controller.dateController,
                              readOnly: true,
                              onTap: controller.pickDate,
                              decoration: const InputDecoration(
                                hintText: "Choose a date",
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
                              child: ElevatedButton(
                                onPressed: controller.submitLeave,
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  backgroundColor: Color(0xFF2567E8),
                                ),
                                child: const Text("Submit", style: TextStyle(fontSize: 16)),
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
