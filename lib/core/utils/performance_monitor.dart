// lib/core/utils/performance_monitor.dart
import 'dart:developer';
import 'package:flutter/foundation.dart';

/// Performance monitoring utility for the application
class PerformanceMonitor {
  static final Map<String, DateTime> _startTimes = {};
  static final Map<String, List<int>> _measurements = {};
  
  /// Start measuring performance for a specific operation
  static void startMeasurement(String operationName) {
    if (kDebugMode) {
      _startTimes[operationName] = DateTime.now();
    }
  }
  
  /// End measurement and log the duration
  static void endMeasurement(String operationName) {
    if (kDebugMode && _startTimes.containsKey(operationName)) {
      final startTime = _startTimes[operationName]!;
      final duration = DateTime.now().difference(startTime).inMilliseconds;
      
      // Store measurement
      _measurements.putIfAbsent(operationName, () => []);
      _measurements[operationName]!.add(duration);
      
      // Log the measurement
      log('$operationName took ${duration}ms', name: 'PerformanceMonitor');
      
      // Clean up
      _startTimes.remove(operationName);
    }
  }
  
  /// Get average performance for an operation
  static double? getAveragePerformance(String operationName) {
    if (!_measurements.containsKey(operationName) || 
        _measurements[operationName]!.isEmpty) {
      return null;
    }
    
    final measurements = _measurements[operationName]!;
    final sum = measurements.reduce((a, b) => a + b);
    return sum / measurements.length;
  }
  
  /// Get performance statistics
  static Map<String, dynamic> getPerformanceStats() {
    final stats = <String, dynamic>{};
    
    for (final entry in _measurements.entries) {
      if (entry.value.isNotEmpty) {
        final measurements = entry.value;
        final sum = measurements.reduce((a, b) => a + b);
        final average = sum / measurements.length;
        final min = measurements.reduce((a, b) => a < b ? a : b);
        final max = measurements.reduce((a, b) => a > b ? a : b);
        
        stats[entry.key] = {
          'count': measurements.length,
          'average': average,
          'min': min,
          'max': max,
          'total': sum,
        };
      }
    }
    
    return stats;
  }
  
  /// Clear all measurements
  static void clearMeasurements() {
    _measurements.clear();
    _startTimes.clear();
  }
  
  /// Log performance summary
  static void logPerformanceSummary() {
    if (kDebugMode) {
      final stats = getPerformanceStats();
      if (stats.isNotEmpty) {
        log('Performance Summary:', name: 'PerformanceMonitor');
        for (final entry in stats.entries) {
          final data = entry.value as Map<String, dynamic>;
          log('${entry.key}: avg=${data['average'].toStringAsFixed(1)}ms, '
              'min=${data['min']}ms, max=${data['max']}ms, '
              'count=${data['count']}', name: 'PerformanceMonitor');
        }
      }
    }
  }
  
  /// Measure a function execution time
  static T measureFunction<T>(String operationName, T Function() function) {
    startMeasurement(operationName);
    try {
      return function();
    } finally {
      endMeasurement(operationName);
    }
  }
  
  /// Measure an async function execution time
  static Future<T> measureAsyncFunction<T>(
    String operationName, 
    Future<T> Function() function
  ) async {
    startMeasurement(operationName);
    try {
      return await function();
    } finally {
      endMeasurement(operationName);
    }
  }
}
