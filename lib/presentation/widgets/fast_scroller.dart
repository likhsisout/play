import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/title_cleaner.dart';
import '../../domain/track.dart';

/// Material 3 Expressive Alphabetical Fast Scroller.
/// Supports mixed Latin (A-Z, #) and Bengali (অ-হ) initial characters.
/// Displays an animated bubble with selection haptics during drag.
class FastScroller extends StatefulWidget {
  final ScrollController controller;
  final List<Track> tracks;
  final double itemExtent;
  final Widget child;

  const FastScroller({
    super.key,
    required this.controller,
    required this.tracks,
    this.itemExtent = 72.0,
    required this.child,
  });

  @override
  State<FastScroller> createState() => _FastScrollerState();
}

class _FastScrollerState extends State<FastScroller> {
  final GlobalKey _railKey = GlobalKey();
  bool _isDragging = false;
  String _activeLetter = '';
  double _bubbleY = 0.0;

  // Cached section map: Letter -> First Index in tracks list
  final Map<String, int> _sectionOffsets = {};
  final List<String> _alphabetLetters = [];

  @override
  void initState() {
    super.initState();
    _computeSections();
  }

  @override
  void didUpdateWidget(covariant FastScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tracks != widget.tracks) {
      _computeSections();
    }
  }

  void _computeSections() {
    _sectionOffsets.clear();
    _alphabetLetters.clear();

    if (widget.tracks.length < 15) return;

    for (int i = 0; i < widget.tracks.length; i++) {
      final title = TitleCleaner.clean(widget.tracks[i].title).trim();
      if (title.isEmpty) continue;

      final firstChar = title[0].toUpperCase();
      final key = _normalizeKey(firstChar);

      if (!_sectionOffsets.containsKey(key)) {
        _sectionOffsets[key] = i;
        _alphabetLetters.add(key);
      }
    }
  }

  String _normalizeKey(String char) {
    final code = char.codeUnitAt(0);
    // Latin A-Z
    if (code >= 65 && code <= 90) {
      return char;
    }
    // Bengali Range 0x0980 to 0x09FF
    if (code >= 0x0980 && code <= 0x09FF) {
      return char;
    }
    return '#';
  }

  void _onDrag(Offset globalPosition) {
    final renderBox = _railKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || _alphabetLetters.isEmpty) return;

    final localOffset = renderBox.globalToLocal(globalPosition);
    final clampedY = localOffset.dy.clamp(0.0, renderBox.size.height);
    final fraction = (clampedY / renderBox.size.height).clamp(0.0, 0.999);
    final letterIndex = (fraction * _alphabetLetters.length).floor();
    final letter = _alphabetLetters[letterIndex];

    if (_activeLetter != letter) {
      _activeLetter = letter;
      HapticFeedback.selectionClick();

      final targetIndex = _sectionOffsets[letter];
      if (targetIndex != null && widget.controller.hasClients) {
        final targetOffset = (targetIndex * widget.itemExtent)
            .clamp(0.0, widget.controller.position.maxScrollExtent);
        widget.controller.jumpTo(targetOffset);
      }
    }

    setState(() {
      _isDragging = true;
      _bubbleY = clampedY;
    });
  }

  void _onDragEnd() {
    setState(() {
      _isDragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_alphabetLetters.length < 3) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,

        // Vertical Alphabet Rail
        Positioned(
          right: 2,
          top: 40,
          bottom: 100,
          width: 24,
          child: GestureDetector(
            key: _railKey,
            behavior: HitTestBehavior.opaque,
            onVerticalDragDown: (d) => _onDrag(d.globalPosition),
            onVerticalDragUpdate: (d) => _onDrag(d.globalPosition),
            onVerticalDragEnd: (_) => _onDragEnd(),
            onVerticalDragCancel: _onDragEnd,
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _alphabetLetters.map((letter) {
                  final isSelected = _activeLetter == letter;
                  return Text(
                    letter,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),

        // Floating Letter Bubble
        if (_isDragging && _activeLetter.isNotEmpty)
          Positioned(
            right: 42,
            top: (40 + _bubbleY - 24).clamp(40.0, MediaQuery.of(context).size.height - 140.0),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(-2, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                _activeLetter,
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
