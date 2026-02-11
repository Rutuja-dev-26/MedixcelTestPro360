import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

class PdfViewerDownloadScreen extends StatefulWidget {
  final String filePath;

  PdfViewerDownloadScreen({required this.filePath});
  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerDownloadScreen> {
  String pdfPath = '';

  @override
  void initState() {
    super.initState();
    _downloadAndDisplayPdf();
  }

  Future<void> _downloadAndDisplayPdf() async {
   // String url = "https://www.w3.org/WAI/WCAG21/quickref/pdf/quickref-wcag21.pdf"; // Example PDF URL
    String downloadedFilePath = await downloadPdf(widget.filePath);
    setState(() {
      pdfPath = downloadedFilePath;
    });
  }

  Future<String> downloadPdf(String url) async {
    var dio = Dio();
    Directory dir = Directory('/storage/emulated/0/Download');
    String fileName = "downloaded_file.pdf";
    String filePath = "${dir.path}/$fileName";

    await dio.download(url, filePath);

    return filePath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("PDF Viewer")),
      body: pdfPath.isEmpty
          ? Center(child: CircularProgressIndicator())
          : PDFView(
        filePath: pdfPath,
      ),
    );
  }
}