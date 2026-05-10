import 'package:flutter/material.dart';

class FlashCardIcon extends StatelessWidget {
  const FlashCardIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        image: DecorationImage(image: AssetImage('assets/appicon.png'))
      ),
     
    );
  }
}
