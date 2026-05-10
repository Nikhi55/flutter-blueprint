// DEBUG_FILE
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:{{project_name.snakeCase()}}/core/debug/debug_panel.dart';

class DebugOverlay extends StatefulWidget {
  const DebugOverlay({required this.child, super.key});

  final Widget child;

  @override
  State<DebugOverlay> createState() => _DebugOverlayState();
}

class _DebugOverlayState extends State<DebugOverlay> {
  bool _isOpen = false;
  Offset _fabOffset = const Offset(16, 120);

  void _toggle() => setState(() => _isOpen = !_isOpen);

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return widget.child;

    final size = MediaQuery.sizeOf(context);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          widget.child,
          if (_isOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: _toggle,
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.3),
                ),
              ),
            ),
          if (_isOpen)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: size.width > 600 ? 500 : size.width * 0.9,
              child: DebugPanel(onClose: _toggle),
            ),
          Positioned(
            left: _fabOffset.dx.clamp(0.0, size.width - 56),
            top: _fabOffset.dy.clamp(0.0, size.height - 56),
            child: Draggable(
              feedback: _fab(context),
              childWhenDragging: const SizedBox.shrink(),
              onDragEnd: (details) {
                setState(() => _fabOffset = details.offset);
              },
              child: _fab(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fab(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _toggle,
        customBorder: const CircleBorder(),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.deepPurple.withValues(alpha: 0.85),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.bug_report,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}
