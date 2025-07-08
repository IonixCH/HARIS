import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/overtime_controller.dart';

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
                        const Text("Department"),
                        const SizedBox(height: 6),
                        Obx(() => controller.isLoadingData.value
                          ? const CircularProgressIndicator()
                          : DropdownButtonFormField<String>(
                              value: controller.selectedDepartment.value.isEmpty
                                  ? null
                                  : controller.selectedDepartment.value,
                              items: controller.departments
                                  .map((dept) => DropdownMenuItem(
                                    value: dept['name'].toString(),
                                    child: Text(dept['name'].toString())
                                  )).toList(),
                              onChanged: (val) => controller.selectedDepartment.value = val ?? '',
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.business),
                                border: OutlineInputBorder(),
                                hintText: 'Select Department',
                              ),
                            )),

                        const SizedBox(height: 20),
                        const Text("Overtime Date"),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.dateController,
                          readOnly: true,
                          onTap: controller.pickDate,
                          decoration: const InputDecoration(
                            hintText: "Choose overtime date",
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                        ),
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
                          child: Obx(() => ElevatedButton(
                            onPressed: controller.isLoading.value ? null : controller.submitOvertime,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              backgroundColor: Color(0xFF2567E8),
                            ),
                            child: controller.isLoading.value
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text("Submit", style: TextStyle(fontSize: 16, color: Colors.white)),
                          )),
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