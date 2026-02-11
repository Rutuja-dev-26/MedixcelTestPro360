import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../common/utils.dart';

class PDFViewerScreen extends StatelessWidget {
  final String filePath;

  PDFViewerScreen({required this.filePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PDF Viewer"),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Download PDF',
            onPressed: () {
              Utils.downloadFile(filePath, 'downloaded_report.pdf');
            },
          ),
        ],
      ),
      body: SafeArea(child: SfPdfViewer.network(filePath)), // Load PDF from assets
    );
  }
}
