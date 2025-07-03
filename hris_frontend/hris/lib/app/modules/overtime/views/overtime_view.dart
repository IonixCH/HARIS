import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/overtime_controller.dart';
import 'lib/app/config/app_theme.dart';

class OvertimeView extends GetView<OvertimeController> {
  const OvertimeView({Key? key}) : super(key: key);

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
                    'Overtime',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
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
                        const Text("Department"),
                        const SizedBox(height: 6),
                        Obx(() => DropdownButtonFormField<String>(
                              value: controller.selectedDepartment.value.isEmpty
                                  ? null
                                  : controller.selectedDepartment.value,
                              items: controller.departments
                                  .map((dep) => DropdownMenuItem(
                                        value: dep,
                                        child: Text(dep),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                controller.selectedDepartment.value = val ?? '';
                              },
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.apartment),
                              ),
                            )),
                        const SizedBox(height: 20),
                        const Text("Overtime Hours"),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.hourController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: "Enter hours",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.access_time),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text("Overtime Reason"),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.reasonController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: "Add a reason to work overtime here ...",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: controller.submitOvertime,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              backgroundColor: Color(0xFF2567E8)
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
      ),
    );
  }
}