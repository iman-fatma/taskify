import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum NeoSnackType { success, error, info, warning }

class NeoSnack {
  NeoSnack._();

  /// FAB.large is 96 wide + 16 gap from the screen edge + 12 gap before the
  /// snackbar = 124. Change this if you change the FAB size.
  static const double _fabReserve = 124;

  static void show(
      BuildContext context, {
        required String title,
        required String message,
        NeoSnackType type = NeoSnackType.success,
        VoidCallback? onUndo,
        Duration duration = const Duration(seconds: 4),
        bool leaveRoomForFab = true,
      }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        // Right margin keeps the snackbar clear of the FAB.
        // Bottom 16 lines it up with the FAB's bottom edge.
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          leaveRoomForFab ? _fabReserve : 20,
          16,
        ),
        clipBehavior: Clip.none, // otherwise the offset shadow gets clipped
        duration: duration,
        content: _NeoSnackContent(
          title: title,
          message: message,
          type: type,
          onUndo: onUndo,
          duration: duration,
        ),
      ),
    );
  }
}

class _NeoSnackContent extends StatefulWidget {
  final String title;
  final String message;
  final NeoSnackType type;
  final VoidCallback? onUndo;
  final Duration duration;

  const _NeoSnackContent({
    required this.title,
    required this.message,
    required this.type,
    required this.duration,
    this.onUndo,
  });

  @override
  State<_NeoSnackContent> createState() => _NeoSnackContentState();
}

class _NeoSnackContentState extends State<_NeoSnackContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  // background, accent, icon
  (Color, Color, IconData) get _style => switch (widget.type) {
    NeoSnackType.success => (
    const Color(0xFFD1FAE5),
    const Color(0xFF10B981),
    Icons.check_circle_outline_rounded
    ),
    NeoSnackType.error => (
    const Color(0xFFFEE2E2),
    const Color(0xFFEF4444),
    Icons.error_outline_rounded
    ),
    NeoSnackType.info => (
    const Color(0xFFDBEAFE),
    const Color(0xFF3B82F6),
    Icons.info_outline_rounded
    ),
    NeoSnackType.warning => (
    const Color(0xFFFEF3C7),
    const Color(0xFFF59E0B),
    Icons.warning_amber_rounded
    ),
  };

  void _close(SnackBarClosedReason reason) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar(reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final (bg, accent, icon) = _style;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(5, 5), blurRadius: 0),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: icon + title + close
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Icon(icon, color: Colors.black, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.fredoka(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _close(SnackBarClosedReason.dismiss),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: const Icon(Icons.close_rounded,
                      size: 14, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Row 2: message gets the full width
          Text(
            widget.message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.nunito(
              color: Colors.black,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),

          // Row 3: UNDO (optional) + countdown bar
          Row(
            children: [
              if (widget.onUndo != null) ...[
                GestureDetector(
                  onTap: () {
                    widget.onUndo!();
                    _close(SnackBarClosedReason.action);
                  },
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Text(
                      'UNDO',
                      style: GoogleFonts.fredoka(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AnimatedBuilder(
                      animation: _progress,
                      builder: (_, __) => Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: 1 - _progress.value,
                          child: Container(color: accent),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}