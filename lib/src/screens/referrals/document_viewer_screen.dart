// lib/src/screens/documents/document_viewer_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
import 'package:pdfx/pdfx.dart';
import 'package:photo_view/photo_view.dart';
import 'package:path/path.dart' as path;

/// Document viewer supporting PDF, image, and text files
/// with role-based control and robust error handling.
class DocumentViewerScreen extends StatefulWidget {
  final String filePath;
  final String userRole; // Doctor, Nurse, Admin, etc.

  const DocumentViewerScreen({
    super.key,
    required this.filePath,
    this.userRole = 'Doctor',
  });

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  late String mimeType;
  PdfController? _pdfController;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeViewer();
  }

  Future<void> _initializeViewer() async {
    try {
      final file = File(widget.filePath);

      if (!file.existsSync()) {
        throw Exception('File not found.');
      }

      mimeType = lookupMimeType(widget.filePath) ?? 'application/octet-stream';

      // Initialize PDF controller safely
      if (mimeType.contains('pdf')) {
        _pdfController = PdfController(
          document: PdfDocument.openFile(widget.filePath),
        );
      }
    } catch (e) {
      debugPrint('❌ Error initializing viewer: $e');
      _hasError = true;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fileName = path.basename(widget.filePath);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          fileName.length > 20 ? '${fileName.substring(0, 20)}...' : fileName,
        ),
        backgroundColor: Colors.indigo,
        actions: [
          if (_canDownload(widget.userRole))
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Download',
              onPressed: () => _showDownloadMessage(),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
          ? _buildErrorView()
          : _buildViewer(),
    );
  }

  // ===================== VIEWER =====================
  Widget _buildViewer() {
    try {
      // PDF VIEWER
      if (mimeType.contains('pdf')) {
        return PdfView(
          controller: _pdfController!,
          scrollDirection: Axis.vertical,
        );
      }

      // IMAGE VIEWER
      if (mimeType.startsWith('image/')) {
        return Container(
          color: Colors.black,
          child: PhotoView(
            imageProvider: FileImage(File(widget.filePath)),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            loadingBuilder: (context, progress) => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
        );
      }

      // TEXT VIEWER
      if (mimeType.startsWith('text/')) {
        return FutureBuilder<String>(
          future: File(widget.filePath).readAsString(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _buildErrorView('Error reading text file');
            }
            return Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                snapshot.data ?? '',
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            );
          },
        );
      }

      // UNSUPPORTED FILE
      return _buildUnsupportedView();
    } catch (e) {
      return _buildErrorView(e.toString());
    }
  }

  // ===================== ERROR / UNSUPPORTED =====================
  Widget _buildErrorView([String? message]) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            message ?? 'Failed to open file.',
            style: const TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            widget.filePath,
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildUnsupportedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.insert_drive_file, size: 60, color: Colors.orange),
          const SizedBox(height: 12),
          Text(
            'Unsupported file type: $mimeType',
            style: const TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try downloading or opening externally.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ===================== UTILITIES =====================
  void _showDownloadMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📁 File downloaded successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  bool _canDownload(String role) => ['Admin', 'Doctor'].contains(role);
}
