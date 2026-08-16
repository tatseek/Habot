import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../services/friction_tracking_service.dart';
import '../../domain/entities/verification_data.dart';
import '../controllers/verification_controller.dart';
import '../widgets/profile_header.dart';
import '../widgets/status_banner.dart';
import '../widgets/submit_button.dart';
import '../widgets/verification_field.dart';

class LsaVerificationScreen extends StatefulWidget {
  const LsaVerificationScreen({super.key});

  @override
  State<LsaVerificationScreen> createState() => _LsaVerificationScreenState();
}

class _LsaVerificationScreenState extends State<LsaVerificationScreen> {
  final _controller = VerificationController();

  final _lsaIdController = TextEditingController(text: AppConstants.prefillLsaId);
  final _consentCodeController = TextEditingController();
  final _predecessorIdController = TextEditingController(text: AppConstants.systemPredecessorId);

  late final FrictionTrackingService _frictionTracker;

  SubmissionStatus _status = SubmissionStatus.idle;
  String _statusMessage = 'Idle';
  bool _isLocked = false;
  int _formKey = 0;

  @override
  void initState() {
    super.initState();
    _frictionTracker = FrictionTrackingService(
      fieldName: AppConstants.frictionFieldName,
      onFrictionDetected: _onFrictionDetected,
      thresholdSeconds: AppConstants.frictionThresholdSeconds,
    );
  }

  void _onFrictionDetected(String fieldName, double duration) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '[UI_FRICTION] Field: $fieldName | Hesitation: ${duration.toStringAsFixed(1)}s',
          style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
        ),
        backgroundColor: const Color(0xFF374151),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _status = SubmissionStatus.processing;
      _statusMessage = 'Processing…';
      _isLocked = false;
    });

    final data = VerificationData(
      lsaId: _lsaIdController.text.trim(),
      parentConsentCode: _consentCodeController.text.trim(),
      predecessorId: _predecessorIdController.text.trim().isEmpty
          ? null
          : _predecessorIdController.text.trim(),
    );

    final result = await _controller.submit(data);

    if (!mounted) return;

    setState(() {
      _status = result.status;
      _statusMessage = result.message;
      if (result.status == SubmissionStatus.quarantined) {
        _isLocked = true;
        _consentCodeController.text = '';
      }
    });

    if (result.status == SubmissionStatus.quarantined) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'BLOCKED: ${result.message}',
            style: const TextStyle(fontSize: 12),
          ),
          backgroundColor: const Color(0xFFC62828),
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _resetForm() {
    _lsaIdController.text = AppConstants.prefillLsaId;
    _consentCodeController.text = '';
    _predecessorIdController.text = AppConstants.systemPredecessorId;
    setState(() {
      _status = SubmissionStatus.idle;
      _statusMessage = 'Idle';
      _isLocked = false;
      _formKey++;
    });
  }

  void _simulateMissingLineage() {
    setState(() {
      _predecessorIdController.clear();
    });
  }

  Future<void> _simulateApiFailure() async {
    if (_consentCodeController.text.trim().isEmpty) {
      _consentCodeController.text = 'PCC-2026-9901';
    }
    _predecessorIdController.text = AppConstants.systemPredecessorId;

    setState(() {
      _status = SubmissionStatus.processing;
      _statusMessage = 'Processing…';
      _isLocked = false;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    setState(() {
      _status = SubmissionStatus.quarantined;
      _statusMessage = 'Data Quarantined – Compliance Failure';
      _isLocked = true;
      _consentCodeController.text = '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'CASE 3: API returned 500 → volatile memory purged → execution halted',
          style: TextStyle(fontSize: 12),
        ),
        backgroundColor: Color(0xFFB45309),
        duration: Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _lsaIdController.dispose();
    _consentCodeController.dispose();
    _predecessorIdController.dispose();
    _frictionTracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE5E7EB)),
        ),
        title: const Text(
          'HabotConnect',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined, color: Color(0xFF6B7280), size: 20),
            tooltip: 'Reset form',
            onPressed: _resetForm,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileHeader(
                title: AppConstants.appTitle,
                subtitle: AppConstants.appSubtitle,
              ),
              const SizedBox(height: 20),
              StatusBanner(status: _status, message: _statusMessage),
              const SizedBox(height: 24),
              KeyedSubtree(
                key: ValueKey(_formKey),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(label: 'Identity Fields'),
                    const SizedBox(height: 12),
                    VerificationField(
                      label: 'LSA ID',
                      controller: _lsaIdController,
                      hintText: 'LSA-XXXX',
                      prefilled: true,
                      enabled: _status != SubmissionStatus.processing,
                    ),
                    const SizedBox(height: 16),
                    VerificationField(
                      label: 'Parent Consent Code',
                      controller: _consentCodeController,
                      hintText: 'PCC-YYYY-NNNN',
                      enabled: _status != SubmissionStatus.processing && !_isLocked,
                      onFocusChange: (hasFocus) {
                        if (hasFocus) {
                          _frictionTracker.onFocus();
                        } else {
                          _frictionTracker.onBlur();
                        }
                      },
                      onChanged: (_) => _frictionTracker.onInteraction(),
                    ),
                    const SizedBox(height: 24),
                    _SectionLabel(label: 'Data Lineage'),
                    const SizedBox(height: 12),
                    VerificationField(
                      label: 'Predecessor ID',
                      controller: _predecessorIdController,
                      readOnly: true,
                      hintText: 'System-assigned lineage ID',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SubmitButton(
                onPressed: _handleSubmit,
                isProcessing: _status == SubmissionStatus.processing,
                isLocked: _isLocked,
              ),
              if (_isLocked) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: _resetForm,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reset & Try Again'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF6B7280),
                      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              _DebugPanel(
                onSimulateMissingLineage: _simulateMissingLineage,
                onSimulateApiFailure: _simulateApiFailure,
                onReset: _resetForm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Color(0xFF9CA3AF),
        letterSpacing: 1.0,
      ),
    );
  }
}

class _DebugPanel extends StatelessWidget {
  const _DebugPanel({
    required this.onSimulateMissingLineage,
    required this.onSimulateApiFailure,
    required this.onReset,
  });

  final VoidCallback onSimulateMissingLineage;
  final VoidCallback onSimulateApiFailure;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bug_report_outlined, size: 14, color: Color(0xFF6B7280)),
              SizedBox(width: 6),
              Text(
                'DEMO CONTROLS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DebugButton(
                label: 'Case 2: Remove Lineage',
                icon: Icons.link_off,
                color: const Color(0xFFDC2626),
                onPressed: onSimulateMissingLineage,
              ),
              _DebugButton(
                label: 'Case 3: Simulate API 500',
                icon: Icons.cloud_off,
                color: const Color(0xFFB45309),
                onPressed: onSimulateApiFailure,
              ),
              _DebugButton(
                label: 'Reset to Valid State',
                icon: Icons.refresh,
                color: const Color(0xFF2563EB),
                onPressed: onReset,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DebugButton extends StatelessWidget {
  const _DebugButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 13),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.4)),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}
