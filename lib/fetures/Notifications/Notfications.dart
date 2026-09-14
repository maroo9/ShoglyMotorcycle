import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Core/ColorsManger/Colorsmanger.dart';
import '../../l10n/app_localizations.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  // ============================================================
  // NOTIFICATIONS STREAM
  // ============================================================

  Stream<List<Map<String, dynamic>>> _notificationsStream() {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Stream.empty();
    }

    final lowercaseStream = FirebaseFirestore.instance
        .collection('notifications')
        .snapshots();

    return lowercaseStream.asyncMap((lowercaseSnapshot) async {
      final uppercaseSnapshot = await FirebaseFirestore.instance
          .collection('Notifications')
          .get();

      final rawDocs = <Map<String, dynamic>>[
        ...lowercaseSnapshot.docs.map((doc) => doc.data()),
        ...uppercaseSnapshot.docs.map((doc) => doc.data()),
      ];

      final docs = <Map<String, dynamic>>[];
      final seen = <String>{};

      for (final data in rawDocs) {
        final userId =
        (data['userId'] ?? '').toString().trim();

        // Only show notifications for current user
        if (userId != currentUser.uid) {
          continue;
        }

        final dedupeKey =
            '${data['title']}|'
            '${data['body']}|'
            '${data['type']}|'
            '${data['status']}|'
            '${data['motorcycleId']}|'
            '$userId';

        if (seen.add(dedupeKey)) {
          docs.add(data);
        }
      }

      // Sort newest first
      docs.sort((a, b) {
        final aTime = a['createdAt'];
        final bTime = b['createdAt'];

        final aDate = aTime is Timestamp
            ? aTime.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);

        final bDate = bTime is Timestamp
            ? bTime.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0);

        return bDate.compareTo(aDate);
      });

      return docs;
    });
  }

  // ============================================================
  // FORMAT CREATED AT
  // ============================================================

  String _formatCreatedAt(
      Timestamp? timestamp,
      ) {
    if (timestamp == null) {
      return 'Just now';
    }

    final createdAt = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours} h ago';
    }

    return '${createdAt.year}/'
        '${createdAt.month.toString().padLeft(2, '0')}/'
        '${createdAt.day.toString().padLeft(2, '0')}';
  }

  // ============================================================
  // ICON
  // ============================================================

  IconData _iconForType(String type) {
    switch (type) {
      case 'accepted':
        return Icons.check_circle;

      case 'declined':
        return Icons.cancel;

      case 'request':
        return Icons.mail_outline;

      case 'renewal':
        return Icons.event_repeat;

      default:
        return Icons.notifications_none;
    }
  }

  // ============================================================
  // ICON COLOR
  // ============================================================

  Color _iconColorForType(String type) {
    switch (type) {
      case 'accepted':
        return Colors.green;

      case 'declined':
        return Colors.redAccent;

      case 'request':
        return Colors.orange;

      case 'renewal':
        return Colorsmanger.darkblue;

      default:
        return Colorsmanger.darkblue;
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colorsmanger.bg,

      appBar: AppBar(
        backgroundColor: Colorsmanger.darkblue,
        foregroundColor: Colors.white,

        title: Text(
          local.notifications,
          style: GoogleFonts.dmSerifDisplay(
            fontWeight: FontWeight.w400,
          ),
        ),
      ),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _notificationsStream(),

        builder: (context, snapshot) {
          // ==================================================
          // LOADING
          // ==================================================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ==================================================
          // ERROR
          // ==================================================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Text(
                  'Failed to load notifications: '
                      '${snapshot.error}',

                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // ==================================================
          // DATA
          // ==================================================

          final docs = snapshot.data ?? [];

          // ==================================================
          // EMPTY
          // ==================================================

          if (docs.isEmpty) {
            return Center(
              child: Text(
               AppLocalizations.of(context)!.no_notifications,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
            );
          }

          // ==================================================
          // LIST
          // ==================================================

          return ListView.separated(
            padding: const EdgeInsets.all(16),

            itemCount: docs.length,

            separatorBuilder: (_, __) =>
            const SizedBox(height: 12),

            itemBuilder: (context, index) {
              final data = docs[index];

              final type =
              (data['type'] ?? '').toString();

              final status =
              (data['status'] ?? 'unread').toString();

              final createdAt =
              data['createdAt'] as Timestamp?;

              // ==================================================
              // MOTORCYCLE ID
              // ==================================================

              final motorcycleId =
              (data['motorcycleId'] ?? '').toString();

              // ==================================================
              // TITLE + BODY
              // ==================================================

              String title;
              String body;

              if (type == 'renewal') {
                title = local.renewal_reminder_title(motorcycleId)
                    .replaceFirst(
                  '{motorcycleId}',
                  motorcycleId,
                );

                body = local.renewal_reminder_body;
              } else {
                title =
                    (data['title'] ?? local.no_notifications)
                        .toString();

                body =
                    (data['body'] ?? '')
                        .toString();
              }

              // ==================================================
              // CARD
              // ==================================================

              return Container(
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(18),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: 0.05),

                      blurRadius: 12,

                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    // ==================================================
                    // ICON
                    // ==================================================

                    CircleAvatar(
                      radius: 22,

                      backgroundColor:
                      _iconColorForType(type)
                          .withValues(alpha: 0.12),

                      child: Icon(
                        _iconForType(type),

                        color:
                        _iconColorForType(type),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // ==================================================
                    // CONTENT
                    // ==================================================

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          // ==================================================
                          // TITLE
                          // ==================================================

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,

                                  style:
                                  GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight:
                                    FontWeight.w700,
                                    color:
                                    Colors.black87,
                                  ),
                                ),
                              ),

                              // ==================================================
                              // NEW
                              // ==================================================

                              if (status
                                  .toLowerCase() ==
                                  'unread')
                                Container(
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),

                                  decoration:
                                  BoxDecoration(
                                    color: Colorsmanger
                                        .darkblue,

                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      30,
                                    ),
                                  ),

                                  child: Text(
                                    local.new_notification,

                                    style:
                                    GoogleFonts.inter(
                                      color:
                                      Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          // ==================================================
                          // BODY
                          // ==================================================

                          Text(
                            body.isEmpty
                                ? local
                                .no_notifications
                                : body,

                            style:
                            GoogleFonts.inter(
                              fontSize: 13,
                              color:
                              Colors.grey.shade700,
                              height: 1.35,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // ==================================================
                          // DATE
                          // ==================================================

                          Text(
                            _formatCreatedAt(
                              createdAt,
                            ),

                            style:
                            GoogleFonts.inter(
                              fontSize: 12,
                              color:
                              Colors.grey.shade500,
                              fontWeight:
                              FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}