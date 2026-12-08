import 'package:flutter/material.dart';
import 'package:viaja_app/core/routing/app_nav.dart';

/// Bertanya dulu sebelum form yang sudah diubah ditinggalkan. Menutup lewat
/// [AppNav.pop] (setelah terkirim) tidak ditanya. Tombol kembali dan "Batal"
/// di form harus memakai `Navigator.of(context).maybePop()`.
class DiscardChangesGuard extends StatelessWidget {
  final bool Function() hasChanges;
  final String title;
  final String message;
  final Widget child;

  const DiscardChangesGuard({
    super.key,
    required this.hasChanges,
    required this.child,
    this.title = 'Buang isian?',
    this.message = 'Isian yang belum dikirim akan hilang.',
  });

  Future<bool> _confirm(BuildContext context) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut Mengisi'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (hasChanges() && !await _confirm(context)) return;
        if (context.mounted) AppNav.pop(context);
      },
      child: child,
    );
  }
}
