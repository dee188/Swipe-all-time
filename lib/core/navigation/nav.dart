import 'package:flutter/material.dart';

class Nav {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static NavigatorState? get nav => key.currentState;
  static BuildContext? get ctx => key.currentContext;
}
