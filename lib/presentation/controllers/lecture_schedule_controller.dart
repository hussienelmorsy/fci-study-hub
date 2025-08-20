// lib/presentation/controllers/lecture_schedule_controller.dart
import 'dart:async';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:fci_app_new/data/models/lecture_time_model.dart'; //
import 'package:fci_app_new/domain/usecases/get_all_lecture_times_use_case.dart'; //
import 'package:dio/dio.dart';
import 'package:intl/intl.dart'; //

// Enum for tab types
enum ScheduleTab { lectures, upcoming }

class LectureScheduleController extends GetxController {
  final GetAllLectureTimesUseCase _getAllLectureTimesUseCase; //

  final RxList<LectureTimeModel> lectureTimes = <LectureTimeModel>[].obs; //
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  // Tab management
  final Rx<ScheduleTab> currentTab = ScheduleTab.lectures.obs;

  // Countdown timer
  final RxString countdownText = ''.obs;
  Timer? _countdownTimer;

  LectureScheduleController(this._getAllLectureTimesUseCase); //

  @override
  void onInit() {
    super.onInit();
    fetchLectureTimes();
    _startCountdownTimer();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    super.onClose();
  }

  Future<void> fetchLectureTimes() async {
    isLoading(true);
    errorMessage('');
    try {
      final fetchedTimes = await _getAllLectureTimesUseCase.call();

      // Sort lectures based on current time (upcoming lectures first)
      fetchedTimes.sort((a, b) => _sortByCurrentTime(a.rangeTime, b.rangeTime));

      lectureTimes.assignAll(fetchedTimes);
    } on DioException catch (e) {
      errorMessage('خطأ في الشبكة/الـ API: ${e.message}'.tr);
      log('DioException in LectureScheduleController: $e');
    } catch (e) {
      errorMessage('حدث خطأ غير متوقع: ${e.toString()}'.tr);
      log('Unhandled error in LectureScheduleController: $e');
    } finally {
      isLoading(false);
    }
  }

//

  Future<void> fetchLectureTimesSortedByUpcoming() async {
    isLoading(true);
    errorMessage('');
    try {
      final fetchedTimes = await _getAllLectureTimesUseCase.call();

      final now = DateTime.now();

      // Sort based on whether lecture is upcoming or past
      fetchedTimes.sort((a, b) {
        final aTime = _parseTimeString(a.rangeTime);
        final bTime = _parseTimeString(b.rangeTime);

        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;

        final aIsAfterNow = aTime.isAfter(now);
        final bIsAfterNow = bTime.isAfter(now);

        // لو a لسه قدام و b عدّت، خليه يظهر قبل
        if (aIsAfterNow && !bIsAfterNow) return -1;
        if (!aIsAfterNow && bIsAfterNow) return 1;

        // لو الاتنين قدام أو الاتنين عدّوا، رتب عادي
        return aTime.compareTo(bTime);
      });

      lectureTimes.assignAll(fetchedTimes);
    } on DioException catch (e) {
      errorMessage('خطأ في الشبكة/الـ API: ${e.message}'.tr);
      log('DioException in LectureScheduleController: $e');
    } catch (e) {
      errorMessage('حدث خطأ غير متوقع: ${e.toString()}'.tr);
      log('Unhandled error in LectureScheduleController: $e');
    } finally {
      isLoading(false);
    }
  }

  // Tab management methods
  void switchTab(ScheduleTab tab) {
    currentTab.value = tab;
    if (tab == ScheduleTab.upcoming) {
      _startCountdownTimer();
    }
  }

  // Countdown timer methods
  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _updateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    final nextLecture = _getNextLecture();
    if (nextLecture != null) {
      final timeUntilNext = _calculateTimeUntilLecture(nextLecture.rangeTime);
      countdownText.value = timeUntilNext;
    } else {
      countdownText.value = 'لا توجد محاضرات قادمة';
    }
  }

  LectureTimeModel? _getNextLecture() {
    // Since lectures are already sorted by upcoming time,
    // the first lecture in the list is the next upcoming lecture
    if (lectureTimes.isEmpty) return null;

    log('Next lecture: ${lectureTimes.first.courseName} at ${lectureTimes.first.rangeTime}');
    return lectureTimes.first;
  }

  String _calculateTimeUntilLecture(String rangeTime) {
    // Use the new parsing method that handles Arabic numerals and AM/PM
    final lectureTime = _parseTimeStringNew(rangeTime);
    if (lectureTime == null) return '00:00';

    final now = DateTime.now();

    // Get the next occurrence of this lecture time
    final nextOccurrence = _getNextOccurrenceTime(lectureTime, now);
    final difference = nextOccurrence.difference(now);

    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;

    // Always show hours:minutes format
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  // Get total minutes remaining for progress calculation
  int get totalMinutesRemaining {
    if (lectureTimes.isEmpty) return 0;

    final nextLecture = lectureTimes.first;
    final lectureTime = _parseTimeStringNew(nextLecture.rangeTime);
    if (lectureTime == null) return 0;

    final now = DateTime.now();
    final nextOccurrence = _getNextOccurrenceTime(lectureTime, now);
    final difference = nextOccurrence.difference(now);

    return difference.inMinutes;
  }

  // Get progress percentage (0.0 to 1.0) for border animation
  double get countdownProgress {
    final totalMinutes = totalMinutesRemaining;
    if (totalMinutes <= 0) return 0.0;

    // Assume max countdown is 24 hours (1440 minutes)
    const maxMinutes = 1440;
    final progress = 1.0 - (totalMinutes / maxMinutes);
    return progress.clamp(0.0, 1.0);
  }

  DateTime? _parseTimeString(String rangeTime) {
    try {
      // Extract start time from range like "10:00 صباحًا - 12:00 ظهرًا"
      final parts = rangeTime.split(' - ');
      if (parts.isEmpty) return null;

      final startTimePart = parts[0].trim();
      final timeMatch = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(startTimePart);

      if (timeMatch != null) {
        int hour = int.parse(timeMatch.group(1)!);
        final minute = int.parse(timeMatch.group(2)!);

        // Handle AM/PM (simplified)
        if (startTimePart.contains('مساءً') ||
            startTimePart.contains('ظهرًا')) {
          if (hour != 12) hour += 12;
        } else if (startTimePart.contains('صباحًا') && hour == 12) {
          hour = 0;
        }

        final now = DateTime.now();
        return DateTime(now.year, now.month, now.day, hour, minute);
      }
    } catch (e) {
      log('Error parsing time string: $rangeTime, error: $e');
    }
    return null;
  }

  // Sort lectures based on current time (upcoming lectures first)
  int _sortByCurrentTime(String timeA, String timeB) {
    final now = DateTime.now();
    log('Current time: $now');

    // Parse both times
    final lectureTimeA = _parseTimeStringNew(timeA);
    final lectureTimeB = _parseTimeStringNew(timeB);

    // Handle null cases
    if (lectureTimeA == null && lectureTimeB == null) return 0;
    if (lectureTimeA == null) return 1;
    if (lectureTimeB == null) return -1;

    // Calculate actual next occurrence time for each lecture
    final nextTimeA = _getNextOccurrenceTime(lectureTimeA, now);
    final nextTimeB = _getNextOccurrenceTime(lectureTimeB, now);

    log('Comparing: $timeA -> $nextTimeA vs $timeB -> $nextTimeB');

    // Sort by next occurrence time (earliest first)
    final result = nextTimeA.compareTo(nextTimeB);
    log('Comparison result: $result');
    return result;
  }

  // Get the next occurrence time for a lecture (today if not passed, tomorrow if passed)
  DateTime _getNextOccurrenceTime(DateTime lectureTime, DateTime now) {
    // If lecture time is still in the future today, return it
    if (lectureTime.isAfter(now)) {
      return lectureTime;
    }

    // If lecture time has passed today, return tomorrow's occurrence
    return DateTime(
      now.year,
      now.month,
      now.day + 1,
      lectureTime.hour,
      lectureTime.minute,
    );
  }

  // Updated time parsing method to handle Arabic numerals and AM/PM format
  DateTime? _parseTimeStringNew(String rangeTime) {
    try {
      log('Parsing time string: $rangeTime');

      // Convert Arabic numerals to English numerals
      String cleaned = rangeTime;
      const arabicNumerals = '٠١٢٣٤٥٦٧٨٩';
      const englishNumerals = '0123456789';

      for (int i = 0; i < arabicNumerals.length; i++) {
        cleaned = cleaned.replaceAll(arabicNumerals[i], englishNumerals[i]);
      }

      log('After converting numerals: $cleaned');

      // Extract start time from range like "9:00 AM - 11:00 AM"
      final parts = cleaned.split(' - ');
      if (parts.isEmpty) return null;

      final startTimePart = parts[0].trim();
      log('Start time part: $startTimePart');

      // Parse time with AM/PM format
      try {
        final now = DateTime.now();
        final parsedTime = DateFormat('h:mm a', 'en').parse(startTimePart);

        // Create DateTime with today's date and parsed time
        final result = DateTime(
          now.year,
          now.month,
          now.day,
          parsedTime.hour,
          parsedTime.minute,
        );

        log('Parsed time result: $result');
        return result;
      } catch (e) {
        log('Error parsing time with DateFormat: $startTimePart, error: $e');

        // Fallback: try manual parsing
        return _manualTimeParse(startTimePart);
      }
    } catch (e) {
      log('Error parsing time string: $rangeTime, error: $e');
    }
    return null;
  }

  // Manual time parsing as fallback
  DateTime? _manualTimeParse(String timeStr) {
    try {
      // Remove extra spaces and normalize
      final cleaned = timeStr.trim().replaceAll(RegExp(r'\s+'), ' ');
      log('Manual parsing: $cleaned');

      // Match pattern like "7:00 AM" or "1:00 PM"
      final match = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)', caseSensitive: false)
          .firstMatch(cleaned);

      if (match != null) {
        int hour = int.parse(match.group(1)!);
        final minute = int.parse(match.group(2)!);
        final ampm = match.group(3)!.toUpperCase();

        // Convert to 24-hour format
        if (ampm == 'PM' && hour != 12) {
          hour += 12;
        } else if (ampm == 'AM' && hour == 12) {
          hour = 0;
        }

        final now = DateTime.now();
        final result = DateTime(now.year, now.month, now.day, hour, minute);
        log('Manual parse result: $result');
        return result;
      }
    } catch (e) {
      log('Manual parsing failed: $e');
    }
    return null;
  }
}
