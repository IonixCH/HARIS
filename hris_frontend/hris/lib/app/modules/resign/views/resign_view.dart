import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hris/app/modules/resign/controllers/resign_controller.dart';

class ResignView extends GetView<ResignController> {
  const ResignView({super.key});

  static const primary = Color(0xFF2567E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4285F4),
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 40),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 18,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xFF7C4DFF), size: 20),
                      onPressed: Get.back,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Resign',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Heading(),
                    const SizedBox(height: 24),

                    const _Label('Department'),
                    Obx(() => DropdownButtonFormField<String>(
                          value: controller.selectedDept.value,
                          decoration: _dec(
                            hint: 'Select Department',
                            icon: Icons.business,
                          ),
                          items: controller.departments
                              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                              .toList(),
                          onChanged: (val) => controller.selectedDept.value = val,
                        )),
                    const SizedBox(height: 20),

                    const _Label('Upload Resign Letter'),
                    Obx(() => GestureDetector(
                          onTap: controller.pickFile,
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: _dec(
                                hint: controller.letterPath.value ?? 'Select File',
                                icon: Icons.upload_file,
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(height: 20),

                    const _Label('Submission Resign Date'),
                    Obx(() => GestureDetector(
                          onTap: () => controller.pickDate(context, controller.submissionDate),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: _dec(
                                hint: controller.formatDate(controller.submissionDate.value) ==
                                        ''
                                    ? 'Enter Submission Resign Date'
                                    : controller.formatDate(controller.submissionDate.value),
                                icon: Icons.calendar_today,
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(height: 20),

                    const _Label('Resign Date'),
                    Obx(() => GestureDetector(
                          onTap: () => controller.pickDate(context, controller.resignDate),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: _dec(
                                hint: controller.formatDate(controller.resignDate.value) ==
                                        ''
                                    ? 'Enter Resign Date'
                                    : controller.formatDate(controller.resignDate.value),
                                icon: Icons.calendar_today,
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: controller.submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text('Upload',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec({required String hint, required IconData icon}) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF7C4DFF)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );
}

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Resign',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text('Ending employment by own choice',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      );
}
