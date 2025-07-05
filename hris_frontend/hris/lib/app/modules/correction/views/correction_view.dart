import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/correction_controller.dart';

class CorrectionView extends GetView<CorrectionController> {
  const CorrectionView({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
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
                    "Attendance Correction",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Form content dengan corner radius menggunakan Transform.translate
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
                        const Text(
                          "Request Attendance Correction",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),

                        // Date Field
                        _buildInputField(
                          label: "Date",
                          hint: "Select date to correct",
                          controller: controller.dateController,
                          readOnly: true,
                          onTap: () => controller.selectDate(context),
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                        const SizedBox(height: 16),

                        // Correction Type
                        Obx(() => _buildDropdownField(
                          label: "Correction Type",
                          hint: "Select correction type",
                          value: controller.selectedCorrectionType.value,
                          items: const [
                            'Check In Time',
                            'Check Out Time',
                            'Missing Check In',
                            'Missing Check Out',
                            'Wrong Location',
                            'Other',
                          ],
                          onChanged: (value) => controller.selectedCorrectionType.value = value ?? '',
                        )),
                        const SizedBox(height: 16),

                        // Current Time (if applicable)
                        Obx(() => controller.selectedCorrectionType.value.contains('Time') 
                          ? Column(
                              children: [
                                _buildInputField(
                                  label: "Current Time",
                                  hint: "Current recorded time",
                                  controller: controller.currentTimeController,
                                  readOnly: true,
                                ),
                                const SizedBox(height: 16),
                                _buildInputField(
                                  label: "Correct Time",
                                  hint: "Enter correct time",
                                  controller: controller.correctTimeController,
                                  readOnly: true,
                                  onTap: () => controller.selectTime(context),
                                  suffixIcon: const Icon(Icons.access_time),
                                ),
                                const SizedBox(height: 16),
                              ],
                            )
                          : const SizedBox()),

                        // Reason
                        _buildInputField(
                          label: "Reason",
                          hint: "Please explain the reason for correction",
                          controller: controller.reasonController,
                          maxLines: 4,
                        ),
                        const SizedBox(height: 16),

                        // Supporting Documents (optional)
                        _buildInputField(
                          label: "Supporting Documents (Optional)",
                          hint: "Attach relevant documents",
                          controller: controller.documentsController,
                          readOnly: true,
                          onTap: () => controller.selectDocuments(),
                          suffixIcon: const Icon(Icons.attachment),
                        ),
                        const SizedBox(height: 30),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: Obx(() => ElevatedButton(
                            onPressed: controller.isLoading.value 
                                ? null 
                                : () => controller.submitCorrectionRequest(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2567E8),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: controller.isLoading.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text(
                                    "Submit Request",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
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

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2567E8)),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value.isEmpty ? null : value,
          hint: Text(hint),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Text(item),
          )).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2567E8)),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }
}
