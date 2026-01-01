import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/net_worth_snapshot.dart';

class NetWorthService extends StateNotifier<List<NetWorthSnapshot>> {
  NetWorthService() : super([]) {
    _loadHistory();
  }

  Box<NetWorthSnapshot>? _box;

  Future<void> _loadHistory() async {
    if (_box == null) {
       if (!Hive.isBoxOpen('net_worth_history')) {
         _box = await Hive.openBox<NetWorthSnapshot>('net_worth_history');
       } else {
         _box = Hive.box<NetWorthSnapshot>('net_worth_history');
       }
    }
    
    state = _box!.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> logSnapshot(double totalAssets, double totalLiabilities) async {
    if (_box == null) await _loadHistory();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Check if we already have a snapshot for today
    final existingIndex = state.indexWhere((s) {
      final sDate = s.date;
      return sDate.year == today.year && sDate.month == today.month && sDate.day == today.day;
    });

    final newSnapshot = NetWorthSnapshot(
      date: now,
      netWorth: totalAssets - totalLiabilities,
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
    );

    if (existingIndex != -1) {
      // Update existing
      await _box!.putAt(existingIndex, newSnapshot);
    } else {
      // Add new
      await _box!.add(newSnapshot);
    }
    
    // Reload
    state = _box!.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }
}

final netWorthProvider = StateNotifierProvider<NetWorthService, List<NetWorthSnapshot>>((ref) {
  return NetWorthService();
});
