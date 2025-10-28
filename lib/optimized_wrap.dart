import 'package:flutter/material.dart';

class OptimizedWrap extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  const OptimizedWrap({
    super.key,
    required this.children,
    this.spacing = 0,
    this.runSpacing = 0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // First pass: measure all child widgets
        final childSizes = <_SizedWidget>[];

        for (int i = 0; i < children.length; i++) {
          // Create a key to find this child later
          final childKey = GlobalKey();
          childSizes.add(
            _SizedWidget(
              key: childKey,
              originalIndex: i,
              child: KeyedSubtree(
                key: childKey,
                child: children[i],
              ),
            ),
          );
        }

        return _OptimizedWrapRender(
          children: childSizes,
          spacing: spacing,
          runSpacing: runSpacing,
          maxWidth: constraints.maxWidth,
        );
      },
    );
  }
}

class _SizedWidget {
  final GlobalKey key;
  final int originalIndex;
  final Widget child;
  double? width;

  _SizedWidget({
    required this.key,
    required this.originalIndex,
    required this.child,
  });
}

class _OptimizedWrapRender extends StatefulWidget {
  final List<_SizedWidget> children;
  final double spacing;
  final double runSpacing;
  final double maxWidth;

  const _OptimizedWrapRender({
    required this.children,
    required this.spacing,
    required this.runSpacing,
    required this.maxWidth,
  });

  @override
  State<_OptimizedWrapRender> createState() => _OptimizedWrapRenderState();
}

class _OptimizedWrapRenderState extends State<_OptimizedWrapRender> {
  List<List<_SizedWidget>> _rows = [];
  bool _measured = false;
  late List<_SizedWidget> _lastProcessedChildren;

  @override
  void initState() {
    super.initState();
    _lastProcessedChildren = List.from(widget.children);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureAndOptimize();
    });
  }

  @override
  void didUpdateWidget(_OptimizedWrapRender oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if children changed (number, identity or order)
    bool childrenChanged = widget.children.length != _lastProcessedChildren.length;
    if (!childrenChanged) {
      for (int i = 0; i < widget.children.length; i++) {
        if (widget.children[i].originalIndex != _lastProcessedChildren[i].originalIndex) {
          childrenChanged = true;
          break;
        }
      }
    }

    // Reset and re-measure if children or constraints changed
    if (childrenChanged || widget.maxWidth != oldWidget.maxWidth) {
      _lastProcessedChildren = List.from(widget.children);
      setState(() {
        _measured = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _measureAndOptimize();
      });
    }
  }

  void _measureAndOptimize() {
    // Measure each child widget
    for (var sizedWidget in widget.children) {
      final RenderBox? renderBox = sizedWidget.key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        sizedWidget.width = renderBox.size.width;
      }
    }

    // Sort widgets by width (wider first)
    final sortedWidgets = [...widget.children];
    sortedWidgets.sort((a, b) => (b.width ?? 0).compareTo(a.width ?? 0));

    // Apply greedy bin packing algorithm
    _rows = [];
    double availableWidth = widget.maxWidth;

    for (var item in sortedWidgets) {
      bool placed = false;

      // Try to place in existing rows
      for (var row in _rows) {
        double rowWidth = row.fold(0.0, (sum, widget) => sum + (widget.width ?? 0)) +
            (row.length * widget.spacing);
        double remainingWidth = availableWidth - rowWidth - widget.spacing;

        if ((item.width ?? 0) <= remainingWidth) {
          row.add(item);
          placed = true;
          break;
        }
      }

      // If can't place in existing rows, create new row
      if (!placed) {
        _rows.add([item]);
      }
    }

    // Trigger rebuild with optimized layout
    if (mounted) {
      setState(() {
        _measured = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_measured) {
      // First render to measure sizes
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: widget.children.map((w) => w.child).toList(),
      );
    }

    // Second render with optimized layout
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _rows.map((row) {
        return Padding(
          padding: EdgeInsets.only(bottom: row == _rows.last ? 0 : widget.runSpacing),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: row.asMap().entries.map((entry) {
              return Padding(
                padding: EdgeInsets.only(
                  right: entry.key == row.length - 1 ? 0 : widget.spacing,
                ),
                child: entry.value.child,
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
