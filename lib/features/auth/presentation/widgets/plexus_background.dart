import 'dart:math' as math;
import 'package:flutter/material.dart';

class PlexusBackgroundWidget extends StatefulWidget {
  final Color color;
  const PlexusBackgroundWidget({
    super.key,
    this.color = const Color(0xFF00ADEF),
  });

  @override
  State<PlexusBackgroundWidget> createState() => _PlexusBackgroundWidgetState();
}

class _PlexusBackgroundWidgetState extends State<PlexusBackgroundWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<PlexusNode> _nodes = [];
  final int _numberOfNodes = 35; // Ideal node count for stunning visuals and perfect 60fps/120fps
  final double _maxDistance = 110.0; // Connection distance threshold
  final math.Random _random = math.Random();
  Size? _lastSize;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    
    _controller.addListener(() {
      if (mounted && _lastSize != null) {
        setState(() {
          _updateNodes(_lastSize!);
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Initialize nodes when size is first known
  void _initializeNodes(Size size) {
    _nodes.clear();
    for (int i = 0; i < _numberOfNodes; i++) {
      _nodes.add(
        PlexusNode(
          position: Offset(
            _random.nextDouble() * size.width,
            _random.nextDouble() * size.height,
          ),
          velocity: Offset(
            (_random.nextDouble() * 0.24 - 0.12),
            (_random.nextDouble() * 0.24 - 0.12),
          ),
          radius: _random.nextDouble() * 1.2 + 0.8,
        ),
      );
    }
  }

  // Update node positions and bounce on boundaries
  void _updateNodes(Size size) {
    for (var node in _nodes) {
      node.position += node.velocity;

      // Bounce horizontally
      if (node.position.dx < 0) {
        node.position = Offset(0, node.position.dy);
        node.velocity = Offset(-node.velocity.dx, node.velocity.dy);
      } else if (node.position.dx > size.width) {
        node.position = Offset(size.width, node.position.dy);
        node.velocity = Offset(-node.velocity.dx, node.velocity.dy);
      }

      // Bounce vertically
      if (node.position.dy < 0) {
        node.position = Offset(node.position.dx, 0);
        node.velocity = Offset(node.velocity.dx, -node.velocity.dy);
      } else if (node.position.dy > size.height) {
        node.position = Offset(node.position.dx, size.height);
        node.velocity = Offset(node.velocity.dx, -node.velocity.dy);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        
        // Initialize once we know the actual widget size
        if (_lastSize == null || _lastSize != size) {
          _lastSize = size;
          _initializeNodes(size);
        }

        return CustomPaint(
          size: size,
          painter: PlexusPainter(
            nodes: _nodes,
            maxDistance: _maxDistance,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class PlexusNode {
  Offset position;
  Offset velocity;
  final double radius;

  PlexusNode({
    required this.position,
    required this.velocity,
    required this.radius,
  });
}

class PlexusPainter extends CustomPainter {
  final List<PlexusNode> nodes;
  final double maxDistance;
  final Color color;

  PlexusPainter({
    required this.nodes,
    required this.maxDistance,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = color.withOpacity(0.38)
      ..style = PaintingStyle.fill;

    final nodeGlowPaint = Paint()
      ..color = color.withOpacity(0.06)
      ..style = PaintingStyle.fill;

    // Draw connection lines first so nodes sit beautifully on top
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final double distance = (nodes[i].position - nodes[j].position).distance;
        
        if (distance < maxDistance) {
          // Closer nodes get a stronger connection line, simulating digital shine
          final double opacity = (1.0 - (distance / maxDistance)) * 0.12;
          
          linePaint.color = color.withOpacity(opacity);
          canvas.drawLine(nodes[i].position, nodes[j].position, linePaint);
        }
      }
    }

    // Draw nodes with ambient glow shadows
    for (var node in nodes) {
      // Background glow
      canvas.drawCircle(node.position, node.radius * 2.8, nodeGlowPaint);
      // Hard inner core
      canvas.drawCircle(node.position, node.radius, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant PlexusPainter oldDelegate) => true;
}
