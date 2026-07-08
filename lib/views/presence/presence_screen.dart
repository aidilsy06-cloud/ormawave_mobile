import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event_model.dart';
import '../../providers/event_provider.dart';

class PresenceScreen extends StatefulWidget {
  final EventModel event;

  const PresenceScreen({super.key, required this.event});

  @override
  State<PresenceScreen> createState() => _PresenceScreenState();
}

class _PresenceScreenState extends State<PresenceScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSuccess = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<EventProvider>(context, listen: false);
    final success = await provider.submitPresence(
      widget.event.id,
      _codeController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _isSuccess = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Kode presensi salah atau tidak valid.'),
          backgroundColor: AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventProv = Provider.of<EventProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Presensi Kegiatan'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _isSuccess ? _buildSuccessView() : _buildInputView(eventProv),
        ),
      ),
    );
  }

  Widget _buildInputView(EventProvider eventProv) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Graphic header
          Icon(
            Icons.pin_rounded,
            size: 80,
            color: AppTheme.primary.withOpacity(0.8),
          ),
          const SizedBox(height: 24),
          Text(
            widget.event.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Masukkan kode presensi digital yang diberikan oleh panitia/pengurus untuk mencatat kehadiran Anda.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),

          // Code Field
          TextFormField(
            controller: _codeController,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
            decoration: const InputDecoration(
              hintText: 'KODE',
              hintStyle: TextStyle(
                fontSize: 20,
                color: AppTheme.textMuted,
                letterSpacing: 2,
              ),
              contentPadding: EdgeInsets.symmetric(vertical: 20),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Kode presensi tidak boleh kosong';
              }
              return null;
            },
          ),
          const SizedBox(height: 36),

          // Submit Button
          eventProv.isLoading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
              : ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Verifikasi Kehadiran'),
                ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            size: 96,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Presensi Berhasil! 🎉',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Kehadiran Anda pada kegiatan "${widget.event.title}" telah tercatat secara sistematis di server ORMAWAVE.',
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),
        ElevatedButton(
          onPressed: () {
            // Pop back to home
            Navigator.of(context).pop();
          },
          child: const Text('Kembali ke Dashboard'),
        ),
      ],
    );
  }
}
