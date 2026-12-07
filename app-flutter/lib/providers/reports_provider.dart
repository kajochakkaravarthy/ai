import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/services.dart';

class ReportsState {
  final List<FieldReport> reports;
  final int pendingSyncCount;
  final bool isOffline;
  final String filterType;
  final String filterRegion;

  const ReportsState({
    this.reports = const [],
    this.pendingSyncCount = 0,
    this.isOffline = false,
    this.filterType = 'All',
    this.filterRegion = 'All India',
  });

  List<FieldReport> get filteredReports {
    return reports.where((r) {
      final matchType = filterType == 'All' ||
          r.type.toLowerCase() == filterType.toLowerCase() ||
          r.severity.toLowerCase() == filterType.toLowerCase();
      final matchRegion = filterRegion == 'All India' ||
          r.region.label.toLowerCase() == filterRegion.toLowerCase();
      return matchType && matchRegion;
    }).toList();
  }

  int get criticalCount =>
      filteredReports.where((r) => r.severity == 'Critical').length;
  int get verifiedCount =>
      filteredReports.where((r) => r.status == 'Verified').length;
  int get pendingCount =>
      filteredReports.where((r) => r.status == 'Pending').length;

  ReportsState copyWith({
    List<FieldReport>? reports,
    int? pendingSyncCount,
    bool? isOffline,
    String? filterType,
    String? filterRegion,
  }) {
    return ReportsState(
      reports: reports ?? this.reports,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      isOffline: isOffline ?? this.isOffline,
      filterType: filterType ?? this.filterType,
      filterRegion: filterRegion ?? this.filterRegion,
    );
  }
}

class ReportsNotifier extends Notifier<ReportsState> {
  static const String _storageKey = 'bharat-lens-storage';
  static const String _reportsSubKey = 'reports';

  @override
  ReportsState build() {
    _loadPersistedReports();
    return const ReportsState(reports: MockData.initialReports);
  }

  Future<void> _loadPersistedReports() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final stateMap = decoded['state'] as Map<String, dynamic>? ?? decoded;
        final reportsRaw = stateMap[_reportsSubKey] as List<dynamic>?;

        if (reportsRaw != null && reportsRaw.isNotEmpty) {
          final loaded = reportsRaw
              .map((r) => FieldReport.fromJson(r as Map<String, dynamic>))
              .toList();
          final pendingCount =
              loaded.where((r) => r.status == 'Pending').length;
          state = state.copyWith(
            reports: loaded,
            pendingSyncCount: pendingCount,
          );
        }
      }
    } catch (_) {
      // Graceful fallback to initial mock data
    }
  }

  Future<void> _persistReports(List<FieldReport> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      Map<String, dynamic> root = {};
      if (raw != null && raw.isNotEmpty) {
        try {
          root = jsonDecode(raw) as Map<String, dynamic>;
        } catch (_) {}
      }

      final stateMap = root['state'] as Map<String, dynamic>? ?? root;
      stateMap[_reportsSubKey] = list.map((r) => r.toJson()).toList();
      root['state'] = stateMap;

      await prefs.setString(_storageKey, jsonEncode(root));
    } catch (_) {}
  }

  void setFilterType(String type) {
    state = state.copyWith(filterType: type);
  }

  void setFilterRegion(String region) {
    state = state.copyWith(filterRegion: region);
  }

  void toggleOffline([bool? offline]) {
    final next = offline ?? !state.isOffline;
    if (state.isOffline && !next) {
      syncOfflineQueue();
    } else {
      state = state.copyWith(isOffline: next);
    }
  }

  Future<FieldReport> addReport({
    required String type,
    required String location,
    required String stateName,
    required RegionZone region,
    required String severity,
    required String reportedBy,
    String? coordinates,
  }) async {
    final newId = 'RPT-00${state.reports.length + 1}';
    final timeStr = DateFormat('hh:mm a').format(DateTime.now());

    final newReport = FieldReport(
      id: newId,
      location: location.isNotEmpty ? location : 'Indian Hill Sector',
      state: stateName.isNotEmpty ? stateName : 'India',
      region: region,
      type: type,
      severity: severity,
      reportedBy: reportedBy,
      time: timeStr,
      status: state.isOffline ? 'Pending' : 'Verified',
      coordinates: coordinates ?? 'Auto-tagged via GIS',
    );

    final updated = [newReport, ...state.reports];
    final newPendingCount =
        state.isOffline ? state.pendingSyncCount + 1 : state.pendingSyncCount;

    state = state.copyWith(
      reports: updated,
      pendingSyncCount: newPendingCount,
    );

    await _persistReports(updated);
    return newReport;
  }

  Future<void> syncOfflineQueue() async {
    if (state.pendingSyncCount > 0) {
      final updated = state.reports.map((r) {
        if (r.status == 'Pending') {
          return r.copyWith(status: 'Verified');
        }
        return r;
      }).toList();

      state = state.copyWith(
        reports: updated,
        pendingSyncCount: 0,
        isOffline: false,
      );
      await _persistReports(updated);
    } else {
      state = state.copyWith(isOffline: false);
    }
  }

  String generateCsv() {
    final headers = [
      'Report ID',
      'Location',
      'Region',
      'State',
      'Hazard Type',
      'Severity',
      'Reporter',
      'Time',
      'NDRF Status',
      'GPS Coordinates'
    ];

    final rows = state.filteredReports.map((r) => [
          '"${r.id}"',
          '"${r.location}"',
          '"${r.region.label}"',
          '"${r.state}"',
          '"${r.type}"',
          '"${r.severity}"',
          '"${r.reportedBy}"',
          '"${r.time}"',
          '"${r.status}"',
          '"${r.coordinates ?? ''}"'
        ]);

    return [headers.join(','), ...rows.map((row) => row.join(','))].join('\n');
  }
}

final reportsProvider =
    NotifierProvider<ReportsNotifier, ReportsState>(ReportsNotifier.new);
