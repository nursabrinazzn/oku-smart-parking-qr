import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class SessionTimeoutWrapper extends StatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;
  final Duration timeoutDuration;

  const SessionTimeoutWrapper({
    super.key,
    required this.child,
    required this.navigatorKey,
    this.timeoutDuration = const Duration(minutes: 5),
  });

  @override
  State<SessionTimeoutWrapper> createState() => _SessionTimeoutWrapperState();
}

class _SessionTimeoutWrapperState extends State<SessionTimeoutWrapper> {
  Timer? _inactivityTimer;

  @override
  void initState() {
    super.initState();
    _resetTimer();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _resetTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(widget.timeoutDuration, _handleTimeout);
  }

  Future<void> _handleTimeout() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _resetTimer();
      return;
    }

    await AuthService().logout();

    final nav = widget.navigatorKey.currentState;
    if (nav != null) {
      if (kIsWeb) {
        nav.pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
          arguments: 'Administrator',
        );
      } else {
        nav.pushNamedAndRemoveUntil('/role', (route) => false);
      }

      final ctx = widget.navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Logged out automatically after 5 minutes of inactivity.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetTimer(),
      onPointerMove: (_) => _resetTimer(),
      onPointerSignal: (_) => _resetTimer(),
      child: widget.child,
    );
  }
}