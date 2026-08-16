import 'package:flutter/material.dart';
import '../controllers/verification_controller.dart';

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.status, this.message});

  final SubmissionStatus status;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(status),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(_icon, color: _foregroundColor, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message ?? _defaultLabel,
                style: TextStyle(
                  color: _foregroundColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _defaultLabel {
    switch (status) {
      case SubmissionStatus.idle:
        return 'Idle';
      case SubmissionStatus.processing:
        return 'Processing…';
      case SubmissionStatus.success:
        return 'Success';
      case SubmissionStatus.quarantined:
        return 'Quarantined (Fail-Closed)';
    }
  }

  Color get _backgroundColor {
    switch (status) {
      case SubmissionStatus.idle:
        return const Color(0xFFF5F5F5);
      case SubmissionStatus.processing:
        return const Color(0xFFE3F2FD);
      case SubmissionStatus.success:
        return const Color(0xFFE8F5E9);
      case SubmissionStatus.quarantined:
        return const Color(0xFFFFEBEE);
    }
  }

  Color get _borderColor {
    switch (status) {
      case SubmissionStatus.idle:
        return const Color(0xFFBDBDBD);
      case SubmissionStatus.processing:
        return const Color(0xFF1976D2);
      case SubmissionStatus.success:
        return const Color(0xFF388E3C);
      case SubmissionStatus.quarantined:
        return const Color(0xFFD32F2F);
    }
  }

  Color get _foregroundColor {
    switch (status) {
      case SubmissionStatus.idle:
        return const Color(0xFF616161);
      case SubmissionStatus.processing:
        return const Color(0xFF1565C0);
      case SubmissionStatus.success:
        return const Color(0xFF2E7D32);
      case SubmissionStatus.quarantined:
        return const Color(0xFFC62828);
    }
  }

  IconData get _icon {
    switch (status) {
      case SubmissionStatus.idle:
        return Icons.radio_button_unchecked;
      case SubmissionStatus.processing:
        return Icons.sync;
      case SubmissionStatus.success:
        return Icons.check_circle_outline;
      case SubmissionStatus.quarantined:
        return Icons.block;
    }
  }
}
