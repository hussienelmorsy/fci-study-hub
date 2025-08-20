// lib/test_share_fix.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'data/models/material_item_model.dart';
import 'presentation/screens/pdf_viewer_screen.dart';

class TestShareFixScreen extends StatelessWidget {
  const TestShareFixScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> testPdfs = [
      // Asset PDF files (the problematic ones)
      {
        'title': '📄 Asset PDF 1 - E-Learning QA',
        'url': 'assets/dummy/pdf/E-Learning_QA_ch1.pdf',
        'type': 'asset',
        'description': 'Test sharing asset PDF file',
        'category': 'Asset Test'
      },
      {
        'title': '📄 Asset PDF 2 - E-Learning Ch1',
        'url': 'assets/dummy/pdf/E-learning_ch1_Q.pdf',
        'type': 'asset',
        'description': 'Test sharing asset PDF file',
        'category': 'Asset Test'
      },
      {
        'title': '📄 Asset PDF 3 - Testbank',
        'url': 'assets/dummy/pdf/Testbank E-Learning.pdf',
        'type': 'asset',
        'description': 'Test sharing asset PDF file',
        'category': 'Asset Test'
      },
      
      // Network PDF files
      {
        'title': '🌐 Network PDF - Sample',
        'url': 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
        'type': 'network',
        'description': 'Test sharing network PDF file',
        'category': 'Network Test'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test PDF Share Fix'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Instructions panel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🔧 PDF Share Fix Test',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Testing the fix for PDF sharing functionality:\n\n'
                  '✅ Asset files: Copy to temp directory before sharing\n'
                  '✅ Network files: Share URL directly\n'
                  '✅ Local files: Share file path directly\n'
                  '✅ Error handling: Proper error messages\n'
                  '✅ Loading indicators: User feedback\n'
                  '✅ Cleanup: Temporary files removed after sharing',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '📋 Test Steps:\n'
                    '1. Open any PDF file\n'
                    '2. Tap the three-dot menu (⋮)\n'
                    '3. Select "مشاركة" (Share)\n'
                    '4. Verify sharing dialog appears\n'
                    '5. Check for proper file handling',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          
          // PDF list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: testPdfs.length,
              itemBuilder: (context, index) {
                final pdf = testPdfs[index];
                final isAsset = pdf['type'] == 'asset';
                final isNetwork = pdf['type'] == 'network';
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isAsset 
                          ? Colors.orange 
                          : isNetwork 
                              ? Colors.blue 
                              : Colors.green,
                      child: Icon(
                        isAsset 
                            ? Icons.folder 
                            : isNetwork 
                                ? Icons.cloud 
                                : Icons.storage,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      pdf['title']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pdf['description']!,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isAsset 
                                    ? Colors.orange.withValues(alpha: 0.2)
                                    : isNetwork 
                                        ? Colors.blue.withValues(alpha: 0.2)
                                        : Colors.green.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                pdf['category']!,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isAsset 
                                      ? Colors.orange[700]
                                      : isNetwork 
                                          ? Colors.blue[700]
                                          : Colors.green[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isAsset)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'FIXED',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.picture_as_pdf, color: Colors.red),
                    onTap: () {
                      // Create MaterialItemModel for testing
                      final material = MaterialItemModel(
                        id: 'share_test_$index',
                        title: pdf['title']!,
                        url: pdf['url']!,
                        type: 'pdfs',
                        description: pdf['description']!,
                      );
                      
                      Get.to(() => PdfViewerScreen(material: material));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
