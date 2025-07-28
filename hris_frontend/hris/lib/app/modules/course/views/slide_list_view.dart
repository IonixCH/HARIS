import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'slide_detail_view.dart';

class SlideListView extends StatelessWidget {
  final List slides;
  final String courseName;

  const SlideListView({super.key, required this.slides, required this.courseName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(courseName, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF7B2FF2),
      ),
      body: ListView.builder(
        itemCount: slides.length,
        itemBuilder: (context, index) {
          final slide = slides[index];
          return ListTile(
            leading: Icon(
              slide['type'] == 'video'
                  ? Icons.ondemand_video
                  : slide['type'] == 'document'
                      ? Icons.description
                      : slide['type'] == 'quiz'
                          ? Icons.quiz
                          : Icons.slideshow,
              color: const Color(0xFF7B2FF2),
            ),
            title: Text(slide['title'] ?? '-'),
            subtitle: Text(slide['type']?.toString().capitalize ?? ''),
            onTap: () {
              Get.to(() => SlideDetailView(
                slide: slide,
                courseName: courseName,
              ));
            },
          );
        },
      ),
    );
  }
}