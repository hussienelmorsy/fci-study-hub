// lib/presentation/widgets/video_player_screen.dart
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:get/get.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerScreen({
    Key? key,
    required this.videoUrl,
  }) : super(key: key);

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with TickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLoading = true;
  bool _isLandscape = false;
  bool _showControls = true;
  String _seekIndicator = '';

  // Animation controllers
  late AnimationController _controlsAnimationController;
  late AnimationController _seekAnimationController;
  late AnimationController _playButtonAnimationController;
  late Animation<double> _controlsAnimation;
  late Animation<double> _seekAnimation;
  late Animation<double> _playButtonAnimation;

  @override
  void initState() {
    super.initState();

    // تهيئة animation controllers
    _controlsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _seekAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _playButtonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _controlsAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controlsAnimationController, curve: Curves.easeInOut),
    );
    _seekAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _seekAnimationController, curve: Curves.elasticOut),
    );
    _playButtonAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(
          parent: _playButtonAnimationController, curve: Curves.easeInOut),
    );

    // بدء عرض الأدوات
    _controlsAnimationController.forward();

    _initializeVideo();

    // إخفاء الأدوات تلقائياً بعد 3 ثواني
    _hideControlsAfterDelay();
  }

  Future<void> _initializeVideo() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _errorMessage = '';
      });

      log('محاولة تشغيل الفيديو: ${widget.videoUrl}', name: 'VideoPlayer');

      // التحقق من نوع المسار وإنشاء المتحكم المناسب
      if (widget.videoUrl.startsWith('assets/')) {
        // للملفات المحلية في assets
        await _initializeAssetVideo();
      } else if (widget.videoUrl.startsWith('http://') ||
          widget.videoUrl.startsWith('https://')) {
        // للروابط من الإنترنت
        await _initializeNetworkVideo();
      } else if (widget.videoUrl.startsWith('/') ||
          widget.videoUrl.contains(':\\')) {
        // للملفات المحلية في النظام
        await _initializeFileVideo();
      } else {
        // محاولة كـ asset أولاً
        await _initializeAssetVideo();
      }
    } catch (e) {
      log('خطأ في تهيئة الفيديو: $e', name: 'VideoPlayer');
      _handleError('فشل في تهيئة مشغل الفيديو: $e');
    }
  }

  Future<void> _initializeAssetVideo() async {
    try {
      log('محاولة تحميل الفيديو من assets: ${widget.videoUrl}',
          name: 'VideoPlayer');

      // محاولة تحميل الملف للتحقق من وجوده
      try {
        final ByteData data = await rootBundle.load(widget.videoUrl);
        log('تم العثور على الملف، الحجم: ${data.lengthInBytes} bytes',
            name: 'VideoPlayer');
      } catch (loadError) {
        log('فشل في تحميل الملف من assets: $loadError', name: 'VideoPlayer');

        // محاولة مع مسارات بديلة
        final alternativePaths = _getAlternativeAssetPaths(widget.videoUrl);
        bool foundAlternative = false;

        for (String altPath in alternativePaths) {
          try {
            await rootBundle.load(altPath);
            log('تم العثور على مسار بديل: $altPath', name: 'VideoPlayer');
            // استخدام المسار البديل
            _controller = VideoPlayerController.asset(altPath);
            foundAlternative = true;
            break;
          } catch (e) {
            log('المسار البديل فشل: $altPath - $e', name: 'VideoPlayer');
          }
        }

        if (!foundAlternative) {
          throw Exception(
              'الملف غير موجود في assets: ${widget.videoUrl}\nالمسارات المجربة: ${alternativePaths.join(", ")}');
        }
      }

      // إذا لم يتم إنشاء controller بعد، أنشئه الآن
      if (_controller == null) {
        _controller = VideoPlayerController.asset(widget.videoUrl);
      }

      await _controller!.initialize();

      setState(() {
        _isInitialized = true;
        _isLoading = false;
      });

      // بدء التشغيل التلقائي
      await _controller!.play();
      log('تم تشغيل الفيديو بنجاح من assets', name: 'VideoPlayer');
    } catch (e) {
      log('فشل تحميل الفيديو من assets: $e', name: 'VideoPlayer');
      throw Exception('فشل في تحميل الفيديو من assets: $e');
    }
  }

  List<String> _getAlternativeAssetPaths(String originalPath) {
    List<String> alternatives = [];

    // إزالة المسافات والرموز الخاصة
    String cleanPath = originalPath
        .replaceAll(' ', '_')
        .replaceAll('#', '')
        .replaceAll('&', 'and')
        .replaceAll('?', '')
        .replaceAll('!', '');

    if (cleanPath != originalPath) {
      alternatives.add(cleanPath);
    }

    // محاولة بدون رموز خاصة تماماً
    String simplePath = originalPath
        .replaceAll(RegExp(r'[^\w\./]'), '_')
        .replaceAll(RegExp(r'_+'), '_');

    if (simplePath != originalPath && !alternatives.contains(simplePath)) {
      alternatives.add(simplePath);
    }

    return alternatives;
  }

  Future<void> _initializeNetworkVideo() async {
    try {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller!.initialize();

      setState(() {
        _isInitialized = true;
        _isLoading = false;
      });

      await _controller!.play();
      log('تم تشغيل الفيديو بنجاح من الشبكة', name: 'VideoPlayer');
    } catch (e) {
      log('فشل تحميل الفيديو من الشبكة: $e', name: 'VideoPlayer');
      throw Exception('فشل في تحميل الفيديو من الرابط: $e');
    }
  }

  Future<void> _initializeFileVideo() async {
    try {
      final file = File(widget.videoUrl);
      if (!await file.exists()) {
        throw Exception('الملف غير موجود: ${widget.videoUrl}');
      }

      _controller = VideoPlayerController.file(file);
      await _controller!.initialize();

      setState(() {
        _isInitialized = true;
        _isLoading = false;
      });

      await _controller!.play();
      log('تم تشغيل الفيديو بنجاح من الملف المحلي', name: 'VideoPlayer');
    } catch (e) {
      log('فشل تحميل الفيديو من الملف: $e', name: 'VideoPlayer');
      throw Exception('فشل في تحميل الملف المحلي: $e');
    }
  }

  void _handleError(String message) {
    setState(() {
      _hasError = true;
      _errorMessage = message;
      _isLoading = false;
      _isInitialized = false;
    });

    Get.snackbar(
      'خطأ في تشغيل الفيديو',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 5),
    );

    log(message, name: 'خطأ في تشغيل الفيديو');
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controlsAnimationController.dispose();
    _seekAnimationController.dispose();
    _playButtonAnimationController.dispose();
    // إعادة تعيين اتجاه الشاشة للوضع الافتراضي
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  // دالة إخفاء الأدوات تلقائياً
  void _hideControlsAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        setState(() {
          _showControls = false;
        });
        _controlsAnimationController.reverse();
      }
    });
  }

  // دالة تبديل عرض الأدوات
  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_showControls) {
      _controlsAnimationController.forward();
      _hideControlsAfterDelay();
    } else {
      _controlsAnimationController.reverse();
    }
  }

  // دالة معدلة للتعامل مع الضغط على الفيديو
  void _onVideoTap() {
    // إذا كانت الأدوات مخفية، أظهرها
    if (!_showControls) {
      _toggleControls();
    } else {
      // إذا كانت الأدوات ظاهرة، أعد تعيين المؤقت
      _hideControlsAfterDelay();
    }
  }

  // دالة تبديل اتجاه الشاشة
  void _toggleOrientation() {
    setState(() {
      _isLandscape = !_isLandscape;
    });

    if (_isLandscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  // دالة التقديم السريع (+10 ثواني)
  void _seekForward() {
    if (_controller != null && _controller!.value.isInitialized) {
      final currentPosition = _controller!.value.position;
      final newPosition = currentPosition + const Duration(seconds: 10);
      final maxDuration = _controller!.value.duration;

      if (newPosition <= maxDuration) {
        _controller!.seekTo(newPosition);
        _showSeekIndicator('+10s');
      } else {
        _controller!.seekTo(maxDuration);
        _showSeekIndicator('End');
      }
    }
  }

  // دالة الإرجاع السريع (-10 ثواني)
  void _seekBackward() {
    if (_controller != null && _controller!.value.isInitialized) {
      final currentPosition = _controller!.value.position;
      final newPosition = currentPosition - const Duration(seconds: 10);

      if (newPosition >= Duration.zero) {
        _controller!.seekTo(newPosition);
        _showSeekIndicator('-10s');
      } else {
        _controller!.seekTo(Duration.zero);
        _showSeekIndicator('Start');
      }
    }
  }

  // دالة عرض مؤشر التقديم/الإرجاع
  void _showSeekIndicator(String text) {
    setState(() {
      _seekIndicator = text;
    });

    _seekAnimationController.reset();
    _seekAnimationController.forward();

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _seekIndicator = '';
        });
      }
    });
  }

  // دالة التحكم في زر التشغيل/الإيقاف المركزي
  void _togglePlayPause() {
    if (_controller != null && _controller!.value.isInitialized) {
      setState(() {
        if (_controller!.value.isPlaying) {
          _controller!.pause();
        } else {
          _controller!.play();
        }
      });

      // تأثير animation عند الضغط
      _playButtonAnimationController.forward().then((_) {
        _playButtonAnimationController.reverse();
      });

      // إعادة تعيين مؤقت إخفاء الأدوات
      _hideControlsAfterDelay();
    }
  }

  Widget _buildVideoPlayer() {
    if (_hasError) {
      return _buildErrorWidget();
    }

    if (_isLoading) {
      return _buildLoadingWidget();
    }

    if (_isInitialized && _controller != null) {
      return Center(
        child: AspectRatio(
          aspectRatio: _controller!.value.aspectRatio,
          child: GestureDetector(
            onTap: _onVideoTap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // الفيديو نفسه
                VideoPlayer(_controller!),

                // أزرار التقديم والإرجاع العائمة
                _buildSeekButtons(),

                // زر التشغيل/الإيقاف المركزي
                _buildCenterPlayButton(),

                // مؤشر التقديم/الإرجاع
                _buildSeekIndicator(),

                // أدوات التحكم السفلية
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _controlsAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _controlsAnimation.value,
                        child: _buildVideoControls(),
                      );
                    },
                  ),
                ),

                // أدوات التحكم العلوية
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedBuilder(
                    animation: _controlsAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _controlsAnimation.value,
                        child: _buildTopControls(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildLoadingWidget();
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'جاري تحميل الفيديو...',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            'خطأ في تشغيل الفيديو',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _initializeVideo();
            },
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoControls() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.7),
          ],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                _controller!.value.isPlaying
                    ? _controller!.pause()
                    : _controller!.play();
              });
            },
            icon: Icon(
              _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: VideoProgressIndicator(
              _controller!,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Colors.blue,
                bufferedColor: Colors.grey,
                backgroundColor: Colors.white24,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              _controller!
                  .setVolume(_controller!.value.volume == 0 ? 1.0 : 0.0);
              setState(() {});
            },
            icon: Icon(
              _controller!.value.volume == 0
                  ? Icons.volume_off
                  : Icons.volume_up,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // بناء زر التشغيل/الإيقاف المركزي
  Widget _buildCenterPlayButton() {
    if (!_showControls || !_isInitialized || _controller == null) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _playButtonAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _playButtonAnimation.value,
          child: GestureDetector(
            onTap: _togglePlayPause,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 56,
              ),
            ),
          ),
        );
      },
    );
  }

  // بناء أزرار التقديم والإرجاع العائمة
  Widget _buildSeekButtons() {
    if (!_showControls) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // زر الإرجاع -10 ثواني
        GestureDetector(
          onTap: _seekBackward,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.replay_10,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),

        const SizedBox(width: 160), // مساحة أكبر للزر المركزي

        // زر التقديم +10 ثواني
        GestureDetector(
          onTap: _seekForward,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.forward_10,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
      ],
    );
  }

  // بناء مؤشر التقديم/الإرجاع
  Widget _buildSeekIndicator() {
    if (_seekIndicator.isEmpty) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _seekAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _seekAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _seekIndicator,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  // بناء أدوات التحكم العلوية
  Widget _buildTopControls() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),

          // زر تبديل الاتجاه
          IconButton(
            onPressed: _toggleOrientation,
            icon: Icon(
              _isLandscape
                  ? Icons.screen_rotation_outlined
                  : Icons.rotate_90_degrees_ccw,
              color: Colors.white,
              size: 24,
            ),
            tooltip: _isLandscape ? 'الوضع الرأسي' : 'الوضع الأفقي',
          ),

          const Spacer(),

          // معلومات الفيديو (اختيارية)
          if (_controller != null && _controller!.value.isInitialized)
            Text(
              '${_formatDuration(_controller!.value.position)} / ${_formatDuration(_controller!.value.duration)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),

          const SizedBox(width: 16),
        ],
      ),
    );
  }

  // دالة تنسيق الوقت
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _isLandscape
          ? null
          : AppBar(
              title: const Text('مشغل الفيديو'),
              centerTitle: true,
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Get.back(),
              ),
              actions: [
                // زر تبديل الاتجاه في AppBar (للوضع الرأسي فقط)
                IconButton(
                  onPressed: _toggleOrientation,
                  icon: const Icon(Icons.rotate_90_degrees_ccw),
                  tooltip: 'الوضع الأفقي',
                ),

                // زر التحكم في الصوت
                if (_isInitialized && _controller != null)
                  IconButton(
                    onPressed: () {
                      _controller!.setVolume(
                          _controller!.value.volume == 0 ? 1.0 : 0.0);
                      setState(() {});
                    },
                    icon: Icon(
                      _controller?.value.volume == 0
                          ? Icons.volume_off
                          : Icons.volume_up,
                    ),
                    tooltip: _controller?.value.volume == 0
                        ? 'تشغيل الصوت'
                        : 'كتم الصوت',
                  ),
              ],
            ),
      body: SafeArea(
        child: _buildVideoPlayer(),
      ),
      // إزالة FloatingActionButton لأن لدينا أدوات تحكم مدمجة الآن
    );
  }
}
