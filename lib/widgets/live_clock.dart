import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:taskify/responsiveness.dart';

/// Displays the current time, updating every second.
///
/// Usage: just drop <LiveClock() /> anywhere in your widget tree,
/// e.g. at the top of your Home screen's Column.
class LiveClock extends StatefulWidget {
  const LiveClock({super.key});

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();

    // Fires every second, calling setState so the widget rebuilds with
    // the latest time. Without this, the clock would only ever show
    // whatever time it was when the screen first opened.
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    // IMPORTANT: cancel the timer when this widget is removed from the
    // tree (e.g. user navigates away). Otherwise it keeps firing in the
    // background forever, calling setState on a widget that no longer
    // exists — a classic memory leak / "setState after dispose" error.
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Change the pattern below to whatever format you want, e.g.:
    // 'hh:mm a'      -> 03:45 PM
    // 'HH:mm:ss'     -> 15:45:30 (24-hour, with seconds)
    // 'EEEE, MMM d'  -> Friday, Jul 31  (if you want date instead)
    final formattedTime = DateFormat(' hh:mm a ').format(_now);
    final formattedDate = DateFormat(' EEEE, MMM d ').format(_now);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // highlighter-marker background
          Stack(
            children: [
              Positioned(
                left: 0,
                bottom: 8,
                child: Container(
                  height: 35,
                  width: 165, // tweak based on actual time width
                  color: const Color(0xFFFFD93D), // yellow highlighter accent
                ),
              ),
              Text(
                formattedTime,
                style: GoogleFonts.fredoka(
                  fontStyle: FontStyle.italic,
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                formattedDate,
                style: GoogleFonts.comfortaa(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

        ],
      ),
    );

  }
}