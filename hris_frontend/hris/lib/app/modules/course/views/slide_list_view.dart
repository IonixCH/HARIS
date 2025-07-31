import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'slide_detail_view.dart';

// NOTE: Untuk memastikan AppBar tidak putih di seluruh aplikasi,
// pastikan ThemeData di main.dart seperti berikut:
// theme: ThemeData(
//   appBarTheme: const AppBarTheme(
//     backgroundColor: Color(0xFF7B2FF2),
//     foregroundColor: Colors.white,
//   ),
// ),
//
// Untuk widget maps, pastikan diberi height fix, misal:
// SizedBox(height: 300, child: GoogleMap(...)),

class SlideListView extends StatefulWidget {
  final List slides;
  final String courseName;

  const SlideListView({
    super.key,
    required this.slides,
    required this.courseName,
  });

  @override
  State<SlideListView> createState() => _SlideListViewState();
}

class _SlideListViewState extends State<SlideListView> {
  final Set<int> accessedSlides = <int>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.courseName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF7B2FF2), // pastikan warna ungu
        foregroundColor: Colors.white, // pastikan teks/icon putih
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        itemCount: widget.slides.length,
        itemBuilder: (context, index) {
          final slide = widget.slides[index];
          final isAccessed = accessedSlides.contains(index);
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.white,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  accessedSlides.add(index);
                });
                Get.to(
                  () => SlideDetailView(
                    slideId: slide['id'],
                    courseName: widget.courseName,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Slide Icon
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        slide['type'] == 'video'
                            ? Icons.ondemand_video
                            : slide['type'] == 'document'
                            ? Icons.description
                            : slide['type'] == 'quiz'
                            ? Icons.quiz
                            : Icons.slideshow,
                        color: const Color(0xFF7B2FF2),
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Slide Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            slide['title'] ?? '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            slide['type']?.toString().capitalize ?? '',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Check mark if accessed
                    if (isAccessed)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 4),
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.green[600],
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
