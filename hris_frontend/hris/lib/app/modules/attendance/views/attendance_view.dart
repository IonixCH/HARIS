import 'package:flutter/material.dart';

// Custom Painter untuk header biru bengkok (curve/wave)
class CurvedHeader extends StatelessWidget {
  final double height;
  final Color color;
  const CurvedHeader({Key? key, required this.height, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _CurvedHeaderPainter(color),
      ),
    );
  }
}

class _CurvedHeaderPainter extends CustomPainter {
  final Color color;
  _CurvedHeaderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..lineTo(0, size.height * 0.83)
      ..quadraticBezierTo(
        size.width * 0.5, size.height,
        size.width, size.height * 0.83,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedHeaderPainter oldDelegate) => false;
}

// Main Attendance Page
class AttendanceView extends StatelessWidget {
  const AttendanceView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2567E8);
    const bgGrey = Color(0xFFF5F6FA);
    const cardMainRadius = 28.0;
    const historyWrapperRadius = 28.0;
    const cardHistoryRadius = 22.0;
    const cardHistoryBg = Color(0xFFF5F8FE);

    return Scaffold(
      backgroundColor: bgGrey,
      body: Stack(
        children: [
          // Header biru bengkok
          const CurvedHeader(height: 235, color: primaryColor),

          // Main content
          SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Back button dan judul
                Padding(
                  padding: const EdgeInsets.only(left: 18, right: 18, top: 18, bottom: 0),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.all(7),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: primaryColor, size: 20),
                      ),
                      const SizedBox(width: 13),
                      const Text(
                        "Attendance",
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 17),

                // Card Attendance (floating di atas)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding: const EdgeInsets.fromLTRB(26, 22, 26, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(cardMainRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.045),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total Attendance",
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 1),
                      const Text(
                        "100%",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: bgGrey,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ModeAttendanceItem(
                              icon: Icons.face_4_rounded,
                              label: 'Face',
                            ),
                            _ModeAttendanceItem(
                              icon: Icons.qr_code_2_rounded,
                              label: 'QR Code',
                            ),
                            _ModeAttendanceItem(
                              icon: Icons.credit_card, // RFID
                              label: 'RFID',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 8,
                              height: 8,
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
                const SizedBox(height: 34),

                // Kotak putih besar wrapping history
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(historyWrapperRadius),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.035),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "History",
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Period: March 2025",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF7D8FAB),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Card History
                        const AttendanceHistoryCard(
                          date: "29 Maret 2004",
                          checkIn: "08 : 30",
                          checkOut: "17 : 00",
                          status: "On Time",
                          statusColor: Color(0xFF2491F5),
                          cardColor: cardHistoryBg,
                        ),
                        SizedBox(height: 16),
                        const AttendanceHistoryCard(
                          date: "29 Maret 2004",
                          checkIn: "08 : 30",
                          checkOut: "20 : 00",
                          status: "Overtime",
                          statusColor: Color(0xFF2491F5),
                          cardColor: cardHistoryBg,
                        ),
                        SizedBox(height: 16),
                        const AttendanceHistoryCard(
                          date: "29 Maret 2004",
                          checkIn: "10 : 00",
                          checkOut: "17 : 00",
                          status: "Late",
                          statusColor: Colors.red,
                          cardColor: cardHistoryBg,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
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
  const _ModeAttendanceItem({
    Key? key,
    required this.icon,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(icon, size: 38, color: Colors.black54),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF7D8FAB),
            fontSize: 15.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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

  const AttendanceHistoryCard({
    Key? key,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.statusColor,
    required this.cardColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const cardHistoryRadius = 22.0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 19, horizontal: 23),
      decoration: BoxDecoration(
        color: cardColor, // biru muda
        borderRadius: BorderRadius.all(Radius.circular(cardHistoryRadius)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Info kiri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 18,
                )),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text("Check-in",
                        style: TextStyle(fontSize: 15)),
                    const SizedBox(width: 23),
                    const Text("Check-out",
                        style: TextStyle(fontSize: 15)),
                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    Text(checkIn, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 35),
                    Text(checkOut, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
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
                fontSize: 17,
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
