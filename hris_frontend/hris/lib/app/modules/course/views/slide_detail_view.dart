import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SlideDetailView extends StatelessWidget {
  final Map<String, dynamic> slide;
  final String courseName;

  const SlideDetailView({super.key, required this.slide, required this.courseName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(slide['title'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF7B2FF2),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Card(
            elevation: 4,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _buildSlideContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlideContent() {
    final type = (slide['type'] ?? '').toLowerCase();
    if (type == 'video') {
      // TODO: Integrasi video player
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.ondemand_video, size: 48, color: Color(0xFF7B2FF2)),
          const SizedBox(height: 16),
          Text('Video: ${slide['title'] ?? '-'}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            height: 200,
            color: Colors.black12,
            child: const Center(child: Text('Video player here')),
          ),
        ],
      );
    } else if (type == 'document') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.description, size: 48, color: Color(0xFF7B2FF2)),
          const SizedBox(height: 16),
          Text('Document: ${slide['title'] ?? '-'}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            height: 200,
            color: Colors.black12,
            width: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Text(
                slide['content']?.toString() ?? 'No content available',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      );
    } else if (type == 'quiz') {
      // TODO: Integrasi quiz
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.quiz, size: 48, color: Color(0xFF7B2FF2)),
          const SizedBox(height: 16),
          Text('Quiz: ${slide['title'] ?? '-'}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            height: 200,
            color: Colors.black12,
            child: const Center(child: Text('Quiz content here')),
          ),
        ],
      );
    } else {
      return const Center(child: Text('Unknown slide type'));
    }
  }
}
