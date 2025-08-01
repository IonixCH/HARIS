import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../config/app_theme.dart';
import '../../../widgets/app_widgets.dart';
import '../controllers/attendance_controller.dart';

class AttendanceView extends StatefulWidget {
  const AttendanceView({super.key});

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  final AttendanceController _controller = Get.find<AttendanceController>();

  @override
  void initState() {
    super.initState();
    _controller.fetchAttendanceHistory();
  }

  @override
  Widget build(BuildContext context) {
    // final primaryColor = AppTheme.primaryColor; // dihapus karena tidak terpakai
    const cardMainRadius = 14.0;
    const historyWrapperRadius = 22.0;
    const cardHistoryRadius = 14.0;
    const cardHistoryBg = Color(0xFFF5F8FE);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Header biru polos tanpa bengkok
          AppGradientBackground(
            colors: AppTheme.primaryGradient,
            child: SizedBox(
              height: 240, // sesuaikan tinggi agar proporsional
              width: double.infinity,
            ),
          ),
          // Main content
          SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Tambahkan jarak setelah header biru
                const SizedBox(height: 48),
                // Judul tanpa tombol back
                Padding(
                  padding: const EdgeInsets.only(
                    left: 14,
                    right: 14,
                    top: 0,
                    bottom: 0,
                  ),
                  child: Row(
                    children: const [
                      Text(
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
                        color: const Color.fromARGB(
                          255,
                          0,
                          0,
                          0,
                        ).withValues(alpha: 0.045),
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
                          color: Colors.white,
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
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
                          color: const Color.fromARGB(
                            255,
                            0,
                            0,
                            0,
                          ).withValues(alpha: 0.035),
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
                        Text(
                          "Period: ${DateFormat('MMMM yyyy').format(DateTime.now())}",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF7D8FAB),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Dynamic Card History (from controller)
                        Obx(() {
                          if (_controller.historyList.isEmpty) {
                            return const Center(
                              child: Text(
                                'No attendance history.',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            );
                          }
                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _controller.historyList.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = _controller.historyList[index];
                              Color statusColor;
                              switch (item.status.toLowerCase()) {
                                case 'on time':
                                  statusColor = const Color(0xFF2491F5);
                                  break;
                                case 'late':
                                  statusColor = Colors.red;
                                  break;
                                case 'overtime':
                                  statusColor = const Color(0xFF2491F5);
                                  break;
                                default:
                                  statusColor = Colors.grey;
                              }
                              return AttendanceHistoryCard(
                                date: item.date,
                                checkIn: item.checkIn,
                                checkOut: item.checkOut,
                                workingHours: item.workingHours,
                                status: item.status,
                                statusColor: statusColor,
                                cardColor: cardHistoryBg,
                                cardRadius: cardHistoryRadius,
                              );
                            },
                          );
                        }),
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
    required this.icon,
    required this.label,
    this.onTap,
  });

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
  final String workingHours;
  final String status;
  final Color statusColor;
  final Color cardColor;
  final double cardRadius;

  const AttendanceHistoryCard({
    super.key,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.workingHours,
    required this.status,
    required this.statusColor,
    required this.cardColor,
    required this.cardRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Info kiri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text(
                      "Check-in",
                      style: TextStyle(fontSize: 11, color: Color(0xFF7D8FAB)),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Check-out",
                      style: TextStyle(fontSize: 11, color: Color(0xFF7D8FAB)),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Hours",
                      style: TextStyle(fontSize: 11, color: Color(0xFF7D8FAB)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      checkIn,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Text(
                      checkOut,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      workingHours,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2491F5),
                      ),
                    ),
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

  const CurvedHeader({super.key, required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _CurvedHeaderPainter(color)),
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
      ..quadraticBezierTo(
        size.width / 2,
        size.height - 50,
        size.width,
        size.height,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
