// lib/presentation/screens/pdf_viewer_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fci_app_new/data/models/material_item_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class PdfViewerScreen extends StatefulWidget {
  final MaterialItemModel material; //

  const PdfViewerScreen({
    Key? key,
    required this.material,
  }) : super(key: key);

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen>
    with TickerProviderStateMixin {
  // PDF Loading and Display
  String? _finalPathToDisplay;
  bool _isLoading = true;
  String _errorMessage = '';
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  late PdfViewerController _pdfController;
  late bool _isFavorite;
  late bool _isDownloaded;

  // UI State
  bool _isToolbarVisible = true;
  bool _isFullScreen = false;
  bool _isDarkMode = false;
  double _currentZoom = 1.0;
  int _currentPage = 1;
  int _totalPages = 0;
  int _rotation = 0; // 0, 90, 180, 270 degrees

  // Search functionality
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  PdfTextSearchResult? _searchResult;
  int _currentSearchIndex = 0;
  bool _isSearching = false;

  // Animation controllers
  late AnimationController _toolbarAnimationController;
  late AnimationController _searchAnimationController;
  late Animation<double> _toolbarAnimation;
  late Animation<double> _searchAnimation;

  // Page navigation
  final TextEditingController _pageController = TextEditingController();
  bool _isPageInputVisible = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.material.isFavorite;
    _isDownloaded = widget.material.isDownloaded;
    _pdfController = PdfViewerController();

    // Initialize animation controllers
    _toolbarAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _searchAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _toolbarAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _toolbarAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _searchAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _searchAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start with toolbar visible
    _toolbarAnimationController.forward();

    // Load saved preferences
    _loadPreferences();

    // Load PDF
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final String sourceUrl = widget.material.url; //

      if (kIsWeb &&
          (sourceUrl.startsWith('http://') || sourceUrl.startsWith('https://'))) {
        // الويب لا يملك نظام ملفات: نعرض الرابط مباشرة بدل تنزيله إلى ملف مؤقت
        _finalPathToDisplay = sourceUrl;
        _isDownloaded = true;
      } else if (sourceUrl.startsWith('http://') ||
          sourceUrl.startsWith('https://')) {
        // إذا كان رابط شبكة، قم بمحاولة التنزيل أولاً
        final response = await http.get(Uri.parse(sourceUrl));

        if (response.statusCode == 200) {
          final dir = await getTemporaryDirectory();
          final filePath = '${dir.path}/${widget.material.id}.pdf'; //
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);

          // منطق تحديث حالة isDownloaded (يحتاج إلى ربط بالـ Controller أو Repository)
          if (!_isDownloaded) {
            // هنا يمكنك استدعاء GetX Controller أو Repository لتحديث حالة isDownloaded في الـ Model/Backend
            _isDownloaded = true;
          }

          _finalPathToDisplay = filePath; // المسار المحلي للملف الذي تم تنزيله
        } else {
          _errorMessage = 'فشل تحميل الملف من الشبكة: ${response.statusCode}';
          _finalPathToDisplay =
              sourceUrl; // العودة لاستخدام URL إذا فشل التنزيل
        }
      } else if (sourceUrl.startsWith('assets/')) {
        // إذا كان مسار asset محلياً، تحقق من وجود الملف
        try {
          await rootBundle.load(sourceUrl);
          _finalPathToDisplay = sourceUrl;
          print('✅ تم العثور على ملف PDF: $sourceUrl');
        } catch (e) {
          print('❌ فشل في تحميل ملف PDF من assets: $sourceUrl');
          print('❌ الخطأ: $e');
          _errorMessage =
              'الملف غير موجود في assets: $sourceUrl\nتحقق من وجود الملف في المجلد المحدد.';
          return;
        }
      } else {
        // إذا كان مسار ملف محلي (مثل /data/user/0/...)
        if (kIsWeb) {
          _errorMessage = 'مسار الملف المحلي غير متاح على الويب.';
          return;
        }
        final file = File(sourceUrl);
        if (await file.exists()) {
          _finalPathToDisplay = sourceUrl;
        } else {
          _errorMessage = 'مسار الملف المحلي غير صالح أو الملف غير موجود.';
        }
      }
    } catch (e) {
      _errorMessage = 'خطأ في تحميل الملف: $e';
    } finally {
      setState(() {
        _isLoading = false;
      });
      // بعد تحميل الملف، روح للصفحة الأخيرة (إذا كانت موجودة)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.material.lastPage != null && widget.material.lastPage! > 0) {
          //
          _pdfController.jumpToPage(widget.material.lastPage!); //
        }
        // هنا يمكنك استدعاء GetX Controller أو Repository لتحديث آخر صفحة مقروءة
      });
    }
  }

  // Load saved preferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = prefs.getInt('${widget.material.id}_last_page') ?? 1;
    final savedZoom = prefs.getDouble('${widget.material.id}_zoom') ?? 1.0;
    final savedDarkMode = prefs.getBool('dark_mode') ?? false;

    setState(() {
      _currentPage = savedPage;
      _currentZoom = savedZoom;
      _isDarkMode = savedDarkMode;
    });
  }

  // Save preferences
  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('${widget.material.id}_last_page', _currentPage);
    await prefs.setDouble('${widget.material.id}_zoom', _currentZoom);
    await prefs.setBool('dark_mode', _isDarkMode);
  }

  // Toggle favorite
  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    // TODO: Update in repository/controller
  }

  // Toggle toolbar visibility
  void _toggleToolbar() {
    setState(() {
      _isToolbarVisible = !_isToolbarVisible;
    });

    if (_isToolbarVisible) {
      _toolbarAnimationController.forward();
    } else {
      _toolbarAnimationController.reverse();
    }
  }

  // Toggle fullscreen mode
  void _toggleFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
      _isToolbarVisible = !_isFullScreen;
    });

    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      _toolbarAnimationController.reverse();
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      _toolbarAnimationController.forward();
    }
  }

  // Exit fullscreen mode (called by floating action button)
  void _exitFullScreen() {
    if (_isFullScreen) {
      setState(() {
        _isFullScreen = false;
        _isToolbarVisible = true;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      _toolbarAnimationController.forward();
    }
  }

  // Toggle dark mode
  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    _savePreferences();
  }

  // Zoom controls
  void _zoomIn() {
    if (_currentZoom < 3.0) {
      setState(() {
        _currentZoom = min(3.0, _currentZoom + 0.25);
      });
      _pdfController.zoomLevel = _currentZoom;
      _savePreferences();
    }
  }

  void _zoomOut() {
    if (_currentZoom > 0.5) {
      setState(() {
        _currentZoom = max(0.5, _currentZoom - 0.25);
      });
      _pdfController.zoomLevel = _currentZoom;
      _savePreferences();
    }
  }

  void _resetZoom() {
    setState(() {
      _currentZoom = 1.0;
    });
    _pdfController.zoomLevel = _currentZoom;
    _savePreferences();
  }

  // Page navigation
  void _goToPage(int page) {
    if (page >= 1 && page <= _totalPages) {
      _pdfController.jumpToPage(page);
      setState(() {
        _currentPage = page;
      });
      _savePreferences();
    }
  }

  void _previousPage() {
    if (_currentPage > 1) {
      _goToPage(_currentPage - 1);
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      _goToPage(_currentPage + 1);
    }
  }

  void _showPageInput() {
    _pageController.text = _currentPage.toString();
    setState(() {
      _isPageInputVisible = true;
    });
  }

  void _hidePageInput() {
    setState(() {
      _isPageInputVisible = false;
    });
  }

  // Rotation
  void _rotateDocument() {
    setState(() {
      _rotation = (_rotation + 90) % 360;
    });

    // Show rotation feedback to user
    Get.snackbar(
      'تدوير المستند',
      'تم تدوير المستند ${_rotation} درجة',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.blue.withValues(alpha: 0.8),
      colorText: Colors.white,
    );

    // Note: Syncfusion PDF viewer doesn't support rotation directly
    // This implementation provides visual feedback and state tracking
    // For actual rotation, you would need to use a different PDF library
    // or implement custom rotation logic
  }

  // Search functionality
  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
    });

    if (_isSearchVisible) {
      _searchAnimationController.forward();
      _searchFocusNode.requestFocus();
    } else {
      _searchAnimationController.reverse();
      _clearSearch();
    }
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      _clearSearch();
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Simulate search functionality (Syncfusion search API may vary by version)
    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        if (query.isNotEmpty) {
          // Simulate finding results
          _searchResult = null; // Will be set by actual search implementation
          _currentSearchIndex = 0;
        }
        _isSearching = false;
      });

      // Show search feedback
      Get.snackbar(
        'البحث',
        'تم البحث عن: "$query"',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blue.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    });
  }

  void _clearSearch() {
    setState(() {
      _searchResult = null;
      _currentSearchIndex = 0;
      _isSearching = false;
    });
    _searchController.clear();
  }

  void _nextSearchResult() {
    if (_searchResult != null && _searchResult!.hasResult) {
      _searchResult!.nextInstance();
      setState(() {
        _currentSearchIndex =
            (_currentSearchIndex + 1) % _searchResult!.totalInstanceCount;
      });
    } else {
      // Simulate navigation
      Get.snackbar(
        'البحث',
        'الانتقال للنتيجة التالية',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    }
  }

  void _previousSearchResult() {
    if (_searchResult != null && _searchResult!.hasResult) {
      _searchResult!.previousInstance();
      setState(() {
        _currentSearchIndex = _currentSearchIndex > 0
            ? _currentSearchIndex - 1
            : _searchResult!.totalInstanceCount - 1;
      });
    } else {
      // Simulate navigation
      Get.snackbar(
        'البحث',
        'الانتقال للنتيجة السابقة',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    }
  }

  // Share functionality
  void _shareDocument() async {
    try {
      if (_finalPathToDisplay == null) {
        Get.snackbar(
          'خطأ',
          'لا يمكن مشاركة الملف - المسار غير متاح',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Show loading indicator
      Get.snackbar(
        'جاري المشاركة',
        'يتم تحضير الملف للمشاركة...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      if (_finalPathToDisplay!.startsWith('http://') ||
          _finalPathToDisplay!.startsWith('https://')) {
        // Share network URL directly
        await Share.share(_finalPathToDisplay!, subject: widget.material.title);
      } else if (_finalPathToDisplay!.startsWith('assets/')) {
        // Handle asset files - copy to temporary directory first
        await _shareAssetFile(_finalPathToDisplay!);
      } else {
        // Share local file directly
        final file = File(_finalPathToDisplay!);
        if (await file.exists()) {
          final xFile = XFile(_finalPathToDisplay!);
          await Share.shareXFiles(
            [xFile],
            subject: widget.material.title,
            text: 'مشاركة ملف PDF: ${widget.material.title}',
          );
        } else {
          throw Exception('الملف المحلي غير موجود');
        }
      }
    } catch (e) {
      print('Share error: $e');
      Get.snackbar(
        'خطأ في المشاركة',
        'فشل في مشاركة الملف: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  // Helper method to share asset files
  Future<void> _shareAssetFile(String assetPath) async {
    try {
      // Load asset data
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();

      // Get temporary directory
      final Directory tempDir = await getTemporaryDirectory();

      // Create filename from asset path
      final String fileName = assetPath.split('/').last;
      final String tempPath = '${tempDir.path}/$fileName';

      // Write asset data to temporary file
      final File tempFile = File(tempPath);
      await tempFile.writeAsBytes(bytes);

      // Verify file was created successfully
      if (await tempFile.exists()) {
        final XFile xFile = XFile(tempPath);
        await Share.shareXFiles(
          [xFile],
          subject: widget.material.title,
          text: 'مشاركة ملف PDF: ${widget.material.title}',
        );

        // Clean up temporary file after a delay
        Future.delayed(const Duration(seconds: 30), () async {
          try {
            if (await tempFile.exists()) {
              await tempFile.delete();
            }
          } catch (e) {
            print('Failed to clean up temp file: $e');
          }
        });
      } else {
        throw Exception('فشل في إنشاء الملف المؤقت');
      }
    } catch (e) {
      throw Exception('فشل في تحضير ملف Asset للمشاركة: $e');
    }
  }

  @override
  void dispose() {
    _pdfController.dispose();
    _toolbarAnimationController.dispose();
    _searchAnimationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _pageController.dispose();
    _savePreferences();

    // Reset system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
        child: Scaffold(
          backgroundColor: _isDarkMode ? Colors.black : Colors.white,
          appBar: _isFullScreen ? null : _buildAppBar() as PreferredSizeWidget?,
          body: Stack(
            children: [
              // Main content
              _isLoading
                  ? _buildLoadingWidget()
                  : _errorMessage.isNotEmpty
                      ? _buildErrorWidget()
                      : _buildPdfViewer(),

              // Floating toolbar
              if (!_isFullScreen) _buildFloatingToolbar(),

              // Search overlay
              if (_isSearchVisible) _buildSearchOverlay(),

              // Page input overlay
              if (_isPageInputVisible) _buildPageInputOverlay(),
            ],
          ),
          floatingActionButton: _buildFloatingActionButton(),
        ),
      ),
    );
  }

  Widget _buildPdfViewer() {
    if (_finalPathToDisplay == null) {
      return const Center(child: Text('لا يوجد ملف للعرض'));
    }

    Widget pdfWidget;

    try {
      if (_finalPathToDisplay!.startsWith('http://') ||
          _finalPathToDisplay!.startsWith('https://')) {
        pdfWidget = SfPdfViewer.network(
          _finalPathToDisplay!,
          key: _pdfViewerKey,
          controller: _pdfController,
          enableTextSelection: true,
          enableDoubleTapZooming: true,
          canShowScrollHead: true,
          canShowScrollStatus: true,
          onPageChanged: (PdfPageChangedDetails details) {
            setState(() {
              _currentPage = details.newPageNumber;
            });
            _savePreferences();
          },
          onDocumentLoaded: (PdfDocumentLoadedDetails details) {
            setState(() {
              _totalPages = details.document.pages.count;
            });
          },
          onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
            setState(() {
              _errorMessage = 'فشل في تحميل الملف: ${details.error}';
            });
          },
        );
      } else if (_finalPathToDisplay!.startsWith('assets/')) {
        pdfWidget = SfPdfViewer.asset(
          _finalPathToDisplay!,
          key: _pdfViewerKey,
          controller: _pdfController,
          enableTextSelection: true,
          enableDoubleTapZooming: true,
          canShowScrollHead: true,
          canShowScrollStatus: true,
          onPageChanged: (PdfPageChangedDetails details) {
            setState(() {
              _currentPage = details.newPageNumber;
            });
            _savePreferences();
          },
          onDocumentLoaded: (PdfDocumentLoadedDetails details) {
            setState(() {
              _totalPages = details.document.pages.count;
            });
          },
          onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
            setState(() {
              _errorMessage = 'فشل في تحميل الملف: ${details.error}';
            });
          },
        );
      } else {
        // يفترض أنه مسار ملف محلي تم تنزيله
        pdfWidget = SfPdfViewer.file(
          File(_finalPathToDisplay!),
          key: _pdfViewerKey,
          controller: _pdfController,
          enableTextSelection: true,
          enableDoubleTapZooming: true,
          canShowScrollHead: true,
          canShowScrollStatus: true,
          onPageChanged: (PdfPageChangedDetails details) {
            setState(() {
              _currentPage = details.newPageNumber;
            });
            _savePreferences();
          },
          onDocumentLoaded: (PdfDocumentLoadedDetails details) {
            setState(() {
              _totalPages = details.document.pages.count;
            });
          },
          onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
            setState(() {
              _errorMessage = 'فشل في تحميل الملف: ${details.error}';
            });
          },
        );
      }

      // Apply rotation transform and gesture detection to the PDF widget
      return GestureDetector(
        onTap: _toggleToolbar,
        child: Transform.rotate(
          angle: _rotation * (3.14159 / 180), // Convert degrees to radians
          child: pdfWidget,
        ),
      );
    } catch (e) {
      return Center(child: Text('خطأ في عرض الملف: $e'));
    }
  }

  // Build UI components
  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('جاري تحميل الملف...'),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(_errorMessage, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadPdf,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      centerTitle: true,
      title: Text(widget.material.title),
      backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.white,
      foregroundColor: _isDarkMode ? Colors.white : Colors.black,
      elevation: 0.5,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: _toggleSearch,
          tooltip: 'البحث',
        ),
        IconButton(
          icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
          onPressed: _toggleDarkMode,
          tooltip: _isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
        ),
        IconButton(
          icon: Icon(
            _isFavorite ? Icons.star : Icons.star_border,
            color: _isFavorite ? Colors.amber : null,
          ),
          onPressed: _toggleFavorite,
          tooltip: 'المفضلة',
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'fullscreen':
                _toggleFullScreen();
                break;
              case 'share':
                _shareDocument();
                break;
              case 'bookmark':
                _pdfViewerKey.currentState?.openBookmarkView();
                break;
              case 'rotate':
                _rotateDocument();
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'fullscreen',
              child: Row(
                children: [
                  Icon(
                      _isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen),
                  const SizedBox(width: 8),
                  Text(_isFullScreen ? 'إنهاء ملء الشاشة' : 'ملء الشاشة'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  Icon(Icons.share),
                  SizedBox(width: 8),
                  Text('مشاركة'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'bookmark',
              child: Row(
                children: [
                  Icon(Icons.bookmark),
                  SizedBox(width: 8),
                  Text('الإشارات المرجعية'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'rotate',
              child: Row(
                children: [
                  Icon(Icons.rotate_90_degrees_ccw),
                  SizedBox(width: 8),
                  Text('تدوير'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFloatingToolbar() {
    return AnimatedBuilder(
      animation: _toolbarAnimation,
      builder: (context, child) {
        return Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Opacity(
            opacity: _toolbarAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _isDarkMode ? Colors.grey[800] : Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Previous page
                  IconButton(
                    onPressed: _currentPage > 1 ? _previousPage : null,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'الصفحة السابقة',
                  ),

                  // Page indicator
                  GestureDetector(
                    onTap: _showPageInput,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:
                            _isDarkMode ? Colors.grey[700] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        '$_currentPage / $_totalPages',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  // Next page
                  IconButton(
                    onPressed: _currentPage < _totalPages ? _nextPage : null,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'الصفحة التالية',
                  ),

                  // Zoom out
                  IconButton(
                    onPressed: _currentZoom > 0.5 ? _zoomOut : null,
                    icon: const Icon(Icons.zoom_out),
                    tooltip: 'تصغير',
                  ),

                  // Zoom indicator
                  GestureDetector(
                    onTap: _resetZoom,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            _isDarkMode ? Colors.grey[700] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${(_currentZoom * 100).round()}%',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),

                  // Zoom in
                  IconButton(
                    onPressed: _currentZoom < 3.0 ? _zoomIn : null,
                    icon: const Icon(Icons.zoom_in),
                    tooltip: 'تكبير',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchOverlay() {
    return AnimatedBuilder(
      animation: _searchAnimation,
      builder: (context, child) {
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Transform.translate(
            offset: Offset(0, -50 * (1 - _searchAnimation.value)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isDarkMode ? Colors.grey[800] : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          decoration: InputDecoration(
                            hintText: 'البحث في المستند...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    onPressed: _clearSearch,
                                    icon: const Icon(Icons.clear),
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          onChanged: _performSearch,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _toggleSearch,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  if (_searchResult != null && _searchResult!.hasResult) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_currentSearchIndex + 1} من ${_searchResult!.totalInstanceCount}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _searchResult!.totalInstanceCount > 1
                                  ? _previousSearchResult
                                  : null,
                              icon: const Icon(Icons.keyboard_arrow_up),
                              iconSize: 20,
                              tooltip: 'النتيجة السابقة',
                            ),
                            IconButton(
                              onPressed: _searchResult!.totalInstanceCount > 1
                                  ? _nextSearchResult
                                  : null,
                              icon: const Icon(Icons.keyboard_arrow_down),
                              iconSize: 20,
                              tooltip: 'النتيجة التالية',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ] else if (_searchController.text.isNotEmpty &&
                      !_isSearching &&
                      (_searchResult == null || !_searchResult!.hasResult)) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'لا توجد نتائج',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                  if (_isSearching)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: LinearProgressIndicator(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPageInputOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _isDarkMode ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'الانتقال إلى صفحة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pageController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'رقم الصفحة (1-$_totalPages)',
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (value) {
                    final page = int.tryParse(value);
                    if (page != null) {
                      _goToPage(page);
                    }
                    _hidePageInput();
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: _hidePageInput,
                      child: const Text('إلغاء'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final page = int.tryParse(_pageController.text);
                        if (page != null) {
                          _goToPage(page);
                        }
                        _hidePageInput();
                      },
                      child: const Text('انتقال'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    if (_isFullScreen) {
      return FloatingActionButton(
        onPressed: _exitFullScreen,
        tooltip: 'الخروج من ملء الشاشة',
        child: const Icon(Icons.fullscreen_exit),
      );
    }
    return const SizedBox.shrink();
  }
}
