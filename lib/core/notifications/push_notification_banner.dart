import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/notifications/push_notification_service.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';

class PushNotificationBanner {
  PushNotificationBanner._();

  static void show(
    GlobalKey<ScaffoldMessengerState> messengerKey,
    RemoteMessage message, {
    required VoidCallback onTap,
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;

    final title =
        message.notification?.title ??
        message.data['title']?.toString() ??
        'Notifikasi Viaja';
    final body =
        message.notification?.body ?? message.data['message']?.toString() ?? '';
    if (title.trim().isEmpty && body.trim().isEmpty) return;

    final type = message.data['type']?.toString();
    final accent = PushNotificationService.accentColorForType(type);
    final icon = _iconForType(type);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        duration: const Duration(seconds: 4),
        content: Builder(
          builder: (context) => Material(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () {
                messenger.hideCurrentSnackBar();
                onTap();
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withValues(alpha: 0.28)),
                  boxShadow: [
                    BoxShadow(
                      color: context.isDarkMode
                          ? Colors.black.withValues(alpha: 0.28)
                          : AppColors.textDark.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: accent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          if (body.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: context.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Lihat',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static IconData _iconForType(String? type) {
    switch ((type ?? '').toLowerCase()) {
      case 'like':
      case 'comment':
      case 'follow':
        return Icons.favorite_rounded;
      case 'mission':
      case 'mission_complete':
        return Icons.flag_rounded;
      case 'reward':
      case 'promo':
      case 'event':
        return Icons.emoji_events_rounded;
      case 'security':
        return Icons.shield_rounded;
      case 'destination_nearby':
        return Icons.explore_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }
}
