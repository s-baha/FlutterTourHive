// profile_state.dart
import 'package:flutter/material.dart';

class ProfileState {
  final ValueNotifier<int> currentIndex = ValueNotifier<int>(0);

  void setIndex(int index) {
    currentIndex.value = index;
  }
}

final profileState = ProfileState();
