// lib/debug_pdf_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'data/models/material_item_model.dart';
import 'presentation/screens/pdf_viewer_screen.dart';

class DebugPdfTestScreen extends StatefulWidget {
  const DebugPdfTestScreen({Key? key}) : super(key: key);

  @override
  State<DebugPdfTestScreen> createState() => _DebugPdfTestScreenState();
}

class _DebugPdfTestScreenState extends State<DebugPdfTestScreen> {
  List<String> availableAssets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAssets();
  }

  Future<void> _checkAssets() async {
    setState(() {
      isLoading = true;
    });

    final List<String> testPaths = [
      'assets/dummy/pdf/E-learning_ch1_Q.pdf',
      'assets/dummy/pdf/E-Learning_QA_ch1.pdf',
      'assets/dummy/pdf/Testbank E-Learning.pdf',
    ];

    List<String> available = [];

    for (String path in testPaths) {
      try {
        await rootBundle.load(path);
        available.add(path);
        print('✅ Found: $path');
      } catch (e) {
        print('❌ Not found: $path - Error: $e');
      }
    }

    setState(() {
      availableAssets = available;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug PDF Assets'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _checkAssets,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Checking PDF assets...'),
                ],
              ),
            )
          : Column(
              children: [
                // Status panel
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: availableAssets.isEmpty ? Colors.red.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: availableAssets.isEmpty ? Colors.red.withValues(alpha: 0.3) : Colors.green.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        availableAssets.isEmpty ? '❌ No PDF assets found!' : '✅ Found ${availableAssets.length} PDF assets',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: availableAssets.isEmpty ? Colors.red : Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (availableAssets.isEmpty)
                        const Text(
                          'Check:\n'
                          '• File names in assets/dummy/pdf/ directory\n'
                          '• pubspec.yaml asset declarations\n'
                          '• Run "flutter clean && flutter pub get"',
                          style: TextStyle(fontSize: 14),
                        )
                      else
                        const Text(
                          'PDF assets are properly configured and accessible.',
                          style: TextStyle(fontSize: 14),
                        ),
                    ],
                  ),
                ),

                // Available assets list
                if (availableAssets.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: availableAssets.length,
                      itemBuilder: (context, index) {
                        final assetPath = availableAssets[index];
                        final fileName = assetPath.split('/').last;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.green,
                              child: Icon(Icons.check, color: Colors.white),
                            ),
                            title: Text(
                              fileName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              assetPath,
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: const Icon(Icons.picture_as_pdf, color: Colors.red),
                            onTap: () {
                              // Test opening the PDF
                              final material = MaterialItemModel(
                                id: 'debug_$index',
                                title: 'Debug Test: $fileName',
                                url: assetPath,
                                type: 'pdfs',
                                description: 'Debug test for PDF asset loading',
                              );

                              Get.to(() => PdfViewerScreen(material: material));
                            },
                          ),
                        );
                      },
                    ),
                  ),

                // Instructions
                if (availableAssets.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          const Text(
                            'No PDF assets found!',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Please check the asset files and configuration.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _checkAssets,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
