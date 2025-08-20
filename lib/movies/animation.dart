import 'package:flutter/material.dart';

class AnimatedPopularityIndicator extends StatefulWidget {
  final double popularity;

  const AnimatedPopularityIndicator({required this.popularity});

  @override
  _AnimatedPopularityIndicatorState createState() => _AnimatedPopularityIndicatorState();
}

class _AnimatedPopularityIndicatorState extends State<AnimatedPopularityIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1), // Animation duration
    );

    _animation = Tween<double>(begin: 0, end: widget.popularity).animate(_controller)
      ..addListener(() {
        setState(() {});
      });

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedPopularityIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.popularity != widget.popularity) {
      _animation = Tween<double>(begin: 0, end: widget.popularity).animate(_controller);
      _controller.forward(from: 0.0); // Restart animation
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50, // Size of the circle
      width: 50, // Size of the circle
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
          CircularProgressIndicator(
            value: _animation.value,
            backgroundColor: Colors.white,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            strokeWidth: 4.0,
          ),
          Text(
            '${(_animation.value * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
