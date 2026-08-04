import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Call this from anywhere with a BuildContext to show the custom snackbar:
///
/// showTaskCompletedSnackbar(
///   context,
///   title: 'TASK COMPLETED! 🎉',
///   message: '"done" moved to completed archive.',
///   onUndo: () {
///     // revert the task's status back to "current"
///   },
/// );
void showTaskCompletedSnackbar(
    BuildContext context, {
      required String title,
      required String message,
      required VoidCallback onUndo,
      Duration duration = const Duration(seconds: 20),
    }) {
  final messenger = ScaffoldMessenger.of(context);

  // Clears any snackbar already showing first, so they don't stack up
  // if the user completes multiple tasks quickly.
  messenger.hideCurrentSnackBar();

  messenger.showSnackBar(
    SnackBar(
      // We're rendering our own card look (border, shadow, shape) inside
      // `content`, so the actual SnackBar chrome needs to get out of the way:
      // transparent background, zero elevation, zero padding.
      backgroundColor: Colors.transparent,
      elevation: 0,
      //behavior: SnackBarBehavior.floating,
      duration: duration,
      padding: EdgeInsets.zero,
      content: _TaskCompletedSnackbarContent(
        title: title,
        message: message,
        onUndo: onUndo,
        duration: duration,
        onClose: () => messenger.hideCurrentSnackBar(),
      ),
    ),
  );
}

class _TaskCompletedSnackbarContent extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback onUndo;
  final VoidCallback onClose;
  final Duration duration;

  const _TaskCompletedSnackbarContent({
    required this.title,
    required this.message,
    required this.onUndo,
    required this.onClose,
    required this.duration,
  });

  @override
  State<_TaskCompletedSnackbarContent> createState() =>
      _TaskCompletedSnackbarContentState();
}

class _TaskCompletedSnackbarContentState
    extends State<_TaskCompletedSnackbarContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // Palette from the reference image
  static const Color bgMint = Color(0xFFB9F3D6);
  static const Color trackGray = Color(0xFFCFE9DC);
  static const Color progressGreen = Color(0xFF1F9A6C);
  static const Color undoGreen = Color(0xFF1F9A6C);

  @override
  void initState() {
    super.initState();
    // Runs from 1.0 -> 0.0 over the snackbar's visible duration.
    // We use this same value to shrink the progress bar, so it's always
    // perfectly in sync with when the snackbar will actually auto-dismiss.
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addListener(() => setState(() {}))
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Material(
        // Material + color: transparent lets our custom Container below
        // fully control the look, while still getting proper text/icon
        // theming and ink behavior from the framework.
        //color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: bgMint,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black, width: 2.5),
            boxShadow: const [
              BoxShadow(color: Colors.black, offset: Offset(4, 4), blurRadius: 0),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(width: 10),

                  // Title + message
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.nunito(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.message,
                          style: GoogleFonts.nunito(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),

                  // UNDO pill button
                  GestureDetector(
                    onTap: () {
                      widget.onUndo();
                      widget.onClose();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: undoGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Text(
                        'UNDO',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Close (X) button

                ],
              ),
              const SizedBox(height: 10),

              // Animated countdown progress bar — shrinks in sync with
              // the SnackBar's own auto-dismiss duration.
              // _controller runs 0.0 -> 1.0 over `duration`, so
              // (1 - value) goes from 1.0 (full bar) down to 0.0 (empty).
              Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: (1 - _controller.value).clamp(0.0, 1.0),
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: progressGreen,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}