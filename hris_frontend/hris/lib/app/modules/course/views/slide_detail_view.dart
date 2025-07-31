import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import 'package:flutter/services.dart';
import 'package:hris/app/services/settings_service.dart';

class SlideDetailView extends StatefulWidget {
  final int slideId;
  final String courseName;

  const SlideDetailView({
    super.key,
    required this.slideId,
    required this.courseName,
  });

  @override
  State<SlideDetailView> createState() => _SlideDetailViewState();
}

class _SlideDetailViewState extends State<SlideDetailView> {
  Map<String, dynamic>? slide;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchSlideDetail();
  }

  Future<void> fetchSlideDetail() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      // Ambil baseUrl dari SettingsService (mengacu ke server settings user)
      final baseUrl = Get.find<SettingsService>().baseUrl;
      final url = Uri.parse('$baseUrl/api/elearning/slide/${widget.slideId}');
      final resp = await http.get(url);
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        setState(() {
          slide = data['data'] ?? {};
          isLoading = false;
        });
      } else {
        setState(() {
          error = 'Gagal memuat slide (status {resp.statusCode})';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Gagal memuat slide: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          slide != null ? (slide!['title'] ?? '-') : '-',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF7B2FF2),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!))
          : slide == null
          ? const Center(child: Text('Slide tidak ditemukan'))
          : SingleChildScrollView(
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
    if (slide == null) return const SizedBox();
    Get.log('DEBUG SLIDE OBJECT:');
    print(slide);
    final type = (slide!['type'] ?? '').toLowerCase();
    if (type.contains('video')) {
      final videoUrl = slide!['video_url']?.toString() ?? '';
      final videoId = YoutubePlayer.convertUrlToId(videoUrl);
      if (videoId != null && videoId.isNotEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.ondemand_video,
              size: 48,
              color: Color(0xFF7B2FF2),
            ),
            const SizedBox(height: 16),
            Text(
              'Video: ${slide!['title'] ?? '-'}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            YoutubePlayer(
              controller: YoutubePlayerController(
                initialVideoId: videoId,
                flags: const YoutubePlayerFlags(autoPlay: false),
              ),
              showVideoProgressIndicator: true,
              progressIndicatorColor: Color(0xFF7B2FF2),
            ),
            const SizedBox(height: 16),
            if (videoUrl.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      videoUrl,
                      style: const TextStyle(fontSize: 14, color: Colors.blue),
                      maxLines: 2,
                      enableInteractiveSelection: true,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: 'Copy',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: videoUrl));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link video disalin!')),
                      );
                    },
                  ),
                ],
              ),
          ],
        );
      } else if (videoUrl.isNotEmpty) {
        // Fallback tombol buka di browser untuk semua link video
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.ondemand_video,
              size: 48,
              color: Color(0xFF7B2FF2),
            ),
            const SizedBox(height: 16),
            Text(
              'Video: ${slide!['title'] ?? '-'}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: const Text('Buka Video'),
              onPressed: () async {
                final uri = Uri.tryParse(videoUrl);
                if (uri != null && await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.platformDefault);
                }
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    videoUrl,
                    style: const TextStyle(fontSize: 14, color: Colors.blue),
                    maxLines: 2,
                    enableInteractiveSelection: true,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  tooltip: 'Copy',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: videoUrl));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link video disalin!')),
                    );
                  },
                ),
              ],
            ),
          ],
        );
      } else {
        // Jika tipe video tapi url kosong, tampilkan pesan khusus
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            Icon(Icons.ondemand_video, size: 48, color: Color(0xFF7B2FF2)),
            SizedBox(height: 16),
            Text(
              'Belum ada link video yang diisi pada slide ini',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        );
      }
    } else if (type == 'document' || type == 'pdf') {
      final pdfUrl =
          slide!['pdf_url']?.toString() ?? slide!['url']?.toString() ?? '';
      if (pdfUrl.isNotEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.description, size: 48, color: Color(0xFF7B2FF2)),
            const SizedBox(height: 16),
            Text(
              'Document: ${slide!['title'] ?? '-'}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 400,
              child: PDF().cachedFromUrl(
                pdfUrl,
                placeholder: (progress) =>
                    Center(child: Text('Loading PDF: $progress%')),
                errorWidget: (error) => Column(
                  children: [
                    Text('Gagal memuat PDF: $error'),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Buka PDF di browser'),
                      onPressed: () async {
                        final uri = Uri.tryParse(pdfUrl);
                        if (uri != null && await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.platformDefault,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }
      // Jika tidak ada pdf_url, fallback ke konten biasa
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.description, size: 48, color: Color(0xFF7B2FF2)),
          const SizedBox(height: 16),
          Text(
            'Document: ${slide!['title'] ?? '-'}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            color: Colors.black12,
            width: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Text(
                slide!['content']?.toString() ?? 'No content available',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      );
    } else if (type == 'quiz') {
      final quizContent = slide!['content']?.toString() ?? 'Quiz content here';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.quiz, size: 48, color: Color(0xFF7B2FF2)),
          const SizedBox(height: 16),
          Text(
            'Quiz: ${slide!['title'] ?? '-'}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            color: Colors.black12,
            child: Center(child: Text(quizContent)),
          ),
        ],
      );
    } else {
      return const Center(child: Text('Unknown slide type'));
    }
  }
}
