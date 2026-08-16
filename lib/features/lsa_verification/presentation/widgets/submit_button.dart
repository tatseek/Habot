import 'package:flutter/material.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.onPressed,
    required this.isProcessing,
    required this.isLocked,
  });

  final VoidCallback? onPressed;
  final bool isProcessing;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final bool canPress = !isProcessing && !isLocked && onPressed != null;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: canPress ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isLocked
              ? const Color(0xFF9CA3AF)
              : Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: isLocked ? const Color(0xFF9CA3AF) : const Color(0xFFE5E7EB),
          disabledForegroundColor: Colors.white.withOpacity(0.7),
          elevation: canPress ? 2 : 0,
          shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: isProcessing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isLocked ? Icons.lock : Icons.verified_outlined,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isLocked ? 'Submission Locked' : 'Verify & Submit',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
