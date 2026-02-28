import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../utils/theme.dart';

// Full-width arrow selector — no labels, just big icons, tight padding

class ArrowSelector extends StatelessWidget {
  final Direction selected;
  final WorldColors wc;
  final void Function(Direction) onSelect;

  const ArrowSelector({
    super.key,
    required this.selected,
    required this.wc,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _ArrowBtn(dir: Direction.left,  selected: selected, wc: wc, onTap: onSelect),
          const SizedBox(width: 6),
          _ArrowBtn(dir: Direction.up,    selected: selected, wc: wc, onTap: onSelect),
          const SizedBox(width: 6),
          _ArrowBtn(dir: Direction.down,  selected: selected, wc: wc, onTap: onSelect),
          const SizedBox(width: 6),
          _ArrowBtn(dir: Direction.right, selected: selected, wc: wc, onTap: onSelect),
        ],
      ),
    );
  }
}

class _ArrowBtn extends StatelessWidget {
  final Direction dir;
  final Direction selected;
  final WorldColors wc;
  final void Function(Direction) onTap;

  const _ArrowBtn({
    required this.dir,
    required this.selected,
    required this.wc,
    required this.onTap,
  });

  bool get _isSelected => selected == dir;

  IconData get _icon {
    switch (dir) {
      case Direction.up:    return Icons.keyboard_arrow_up_rounded;
      case Direction.down:  return Icons.keyboard_arrow_down_rounded;
      case Direction.left:  return Icons.keyboard_arrow_left_rounded;
      case Direction.right: return Icons.keyboard_arrow_right_rounded;
      default:              return Icons.remove;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(dir);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _isSelected
                ? wc.primary.withOpacity(0.22)
                : Colors.white.withOpacity(0.06),
            border: Border.all(
              color: _isSelected ? wc.primary : Colors.white.withOpacity(0.1),
              width: _isSelected ? 2 : 1,
            ),
            boxShadow: _isSelected
                ? [BoxShadow(
                    color: wc.primary.withOpacity(0.4),
                    blurRadius: 12, spreadRadius: 0,
                  )]
                : null,
          ),
          child: Icon(
            _icon,
            color: _isSelected ? wc.primary : Colors.white54,
            size: 32,
          ),
        ),
      ),
    );
  }
}
