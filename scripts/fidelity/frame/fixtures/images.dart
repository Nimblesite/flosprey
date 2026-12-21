// osprey: namespace=fixture
// osprey: module=ImagesFixture

import 'package:flutter/material.dart';

/// [FLUTTER-RENDERER-FIDELITY] Asset PNG/JPG decoding, BoxFit.cover/contain, top-arch ClipRRect
/// over a portrait photo, BlendMode.srcIn and BlendMode.modulate tinting, opacity, and ImageRepeat.
Widget _portraitAndMoon() => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    SizedBox(
      width: 156.0,
      height: 190.0,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(78.0)),
        child: Image.asset(
          'assets/images/taj_mahal/2.0x/photo-1.jpg',
          width: 156.0,
          height: 190.0,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
      ),
    ),
    SizedBox(
      width: 156.0,
      height: 190.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Image.asset(
          'assets/images/pyramids/3.0x/moon.png',
          width: 156.0,
          height: 190.0,
          fit: BoxFit.contain,
          opacity: AlwaysStoppedAnimation<double>(0.5),
        ),
      ),
    ),
  ],
);

Widget _tintedRow() => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    SizedBox(
      width: 156.0,
      height: 100.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Image.asset(
          'assets/images/_common/2.0x/cloud-white.png',
          width: 156.0,
          height: 100.0,
          color: const Color(0xFF688750),
          colorBlendMode: BlendMode.srcIn,
          fit: BoxFit.contain,
        ),
      ),
    ),
    SizedBox(
      width: 156.0,
      height: 100.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Image.asset(
          'assets/images/pyramids/3.0x/moon.png',
          width: 156.0,
          height: 100.0,
          color: const Color(0xFFE08040),
          colorBlendMode: BlendMode.modulate,
          fit: BoxFit.contain,
        ),
      ),
    ),
  ],
);

Widget _tiledClouds() => SizedBox(
  width: 328.0,
  height: 120.0,
  child: ColoredBox(
    color: const Color(0xFF16184D),
    child: Image.asset(
      'assets/images/_common/2.0x/cloud-white.png',
      width: 328.0,
      height: 120.0,
      fit: BoxFit.contain,
      repeat: ImageRepeat.repeat,
      alignment: Alignment.topCenter,
    ),
  ),
);

Widget _flippedAndOvalRow() => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    SizedBox(
      width: 156.0,
      height: 110.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Transform.flip(
          flipX: true,
          flipY: true,
          child: Image.asset(
            'assets/images/pyramids/3.0x/moon.png',
            width: 156.0,
            height: 110.0,
            fit: BoxFit.contain,
          ),
        ),
      ),
    ),
    SizedBox(
      width: 156.0,
      height: 110.0,
      child: ClipOval(
        child: Image.asset(
          'assets/images/taj_mahal/2.0x/photo-1.jpg',
          width: 156.0,
          height: 110.0,
          fit: BoxFit.cover,
        ),
      ),
    ),
  ],
);

Widget buildImages() => ColoredBox(
  color: const Color(0xFF1E1B18),
  child: Padding(
    padding: EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.0,
      children: [
        _portraitAndMoon(),
        _tintedRow(),
        _tiledClouds(),
        _flippedAndOvalRow(),
      ],
    ),
  ),
);
