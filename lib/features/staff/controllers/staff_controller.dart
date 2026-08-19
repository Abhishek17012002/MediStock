import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/mock/mock_data.dart';
import '../models/staff_model.dart';

final staffProvider = StateNotifierProvider<StaffNotifier, List<Staff>>((ref) {
  return StaffNotifier();
});

class StaffNotifier extends StateNotifier<List<Staff>> {
  StaffNotifier() : super(MockData.staffMembers);

  void addStaff(Staff staff) { state = [...state, staff]; }
  void updateStaff(Staff staff) {
    state = state.map((s) => s.staffId == staff.staffId ? staff : s).toList();
  }
  void deleteStaff(int id) { state = state.where((s) => s.staffId != id).toList(); }
}
