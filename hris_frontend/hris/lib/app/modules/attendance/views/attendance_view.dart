import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:get/get.dart';

class AttendanceView extends StatelessWidget {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2567E8);
    const bgGrey = Color(0xFFF5F6FA);
    const cardMainRadius = 14.0;
    const historyWrapperRadius = 22.0;
    const cardHistoryRadius = 14.0;
    const cardHistoryBg = Color(0xFFF5F8FE);

    return Scaffold(
      backgroundColor: const Color(0xFF4A90E2),
      appBar: AppBar(
        title: const Text('Attendance'),
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Header biru polos tanpa bengkok
          Container(
            height: 240, // sesuaikan tinggi agar proporsional
            width: double.infinity,
            color: primaryColor,
          ),
          // Main content
          SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Tambahkan jarak setelah header biru
                const SizedBox(height: 48),
                // Back button dan judul
                Padding(
                  padding: const EdgeInsets.only(left: 14, right: 14, top: 0, bottom: 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(), // atau Navigator.pop(context)
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.all(5),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: primaryColor, size: 18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Attendance",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Card Attendance
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 50),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(cardMainRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.045),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total Attendance",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        "100%",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: bgGrey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ModeAttendanceItem(
                              icon: Icons.face_4_rounded,
                              label: 'Face',
                              onTap: () => Get.toNamed('/gps'),
                            ),
                            _ModeAttendanceItem(
                              icon: Icons.qr_code_2_rounded,
                              label: 'QR Code',
                              onTap: () => Get.toNamed('/qr'),
                            ),
                            _ModeAttendanceItem(
                              icon: Icons.credit_card,
                              label: 'RFID',
                              onTap: () => Get.toNamed('/rfid'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD9D9D9),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Kotak History (lebih besar)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(historyWrapperRadius),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.035),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "History",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Period: March 2025",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF7D8FAB),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Card History (5 data)
                        const AttendanceHistoryCard(
                          date: "29 Maret 2004",
                          checkIn: "08 : 30",
                          checkOut: "17 : 00",
                          status: "On Time",
                          statusColor: Color(0xFF2491F5),
                          cardColor: cardHistoryBg,
                          cardRadius: cardHistoryRadius,
                        ),
                        SizedBox(height: 10),
                        const AttendanceHistoryCard(
                          date: "30 Maret 2004",
                          checkIn: "08 : 45",
                          checkOut: "17 : 10",
                          status: "On Time",
                          statusColor: Color(0xFF2491F5),
                          cardColor: cardHistoryBg,
                          cardRadius: cardHistoryRadius,
                        ),
                        SizedBox(height: 10),
                        const AttendanceHistoryCard(
                          date: "31 Maret 2004",
                          checkIn: "09 : 00",
                          checkOut: "17 : 30",
                          status: "Late",
                          statusColor: Colors.red,
                          cardColor: cardHistoryBg,
                          cardRadius: cardHistoryRadius,
                        ),
                        SizedBox(height: 10),
                        const AttendanceHistoryCard(
                          date: "01 April 2004",
                          checkIn: "08 : 30",
                          checkOut: "20 : 00",
                          status: "Overtime",
                          statusColor: Color(0xFF2491F5),
                          cardColor: cardHistoryBg,
                          cardRadius: cardHistoryRadius,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget icon + label untuk mode absensi
class _ModeAttendanceItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  
  const _ModeAttendanceItem({
    Key? key,
    required this.icon,
    required this.label,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 30, color: Colors.black54),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7D8FAB),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Widget card history attendance
class AttendanceHistoryCard extends StatelessWidget {
  final String date;
  final String checkIn;
  final String checkOut;
  final String status;
  final Color statusColor;
  final Color cardColor;
  final double cardRadius;

  const AttendanceHistoryCard({
    Key? key,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.statusColor,
    required this.cardColor,
    required this.cardRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14,
                )),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Text("Check-in",
                        style: TextStyle(fontSize: 11)),
                    const SizedBox(width: 12),
                    const Text("Check-out",
                        style: TextStyle(fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Text(checkIn, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 18),
                    Text(checkOut, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom curved header widget
class CurvedHeader extends StatelessWidget {
  final double height;
  final Color color;

  const CurvedHeader({
    Key? key,
    required this.height,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _CurvedHeaderPainter(color),
      ),
    );
  }
}

// Custom painter for curved header
class _CurvedHeaderPainter extends CustomPainter {
  final Color color;

  _CurvedHeaderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..lineTo(0, size.height)
      ..quadraticBezierTo(size.width / 2, size.height - 50, size.width, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}