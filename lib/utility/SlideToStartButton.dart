import 'package:flutter/material.dart';

class SlideToStartButton extends StatefulWidget {
  final String text;
  final VoidCallback onComplete;

  const SlideToStartButton({
    super.key,
    required this.text,
    required this.onComplete,
  });

  @override
  State<SlideToStartButton> createState() => _SlideToStartButtonState();
}

class _SlideToStartButtonState extends State<SlideToStartButton> {
  double position = 0;
  bool isCompleted = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final buttonSize = 60.0;
        final maxDrag = maxWidth - buttonSize;

        return Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              /// Progress fill
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: position + buttonSize,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),

              /// Text
              Center(
                child: Text(
                  isCompleted ? "Started" : widget.text,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                ),
              ),

              /// Slider
              Positioned(
                left: position,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      position += details.delta.dx;

                      if (position < 0) position = 0;
                      if (position > maxDrag) position = maxDrag;
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (position >= maxDrag * 0.9) {
                      setState(() {
                        position = maxDrag;
                        isCompleted = true;
                      });

                      widget.onComplete();
                    } else {
                      setState(() {
                        position = 0;
                      });
                    }
                  },
                  child: Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 6,
                          color: Colors.black26,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.arrow_forward),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}