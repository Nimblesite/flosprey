// osprey: namespace=fixture
// osprey: module=LayersFixture

import 'package:flutter/material.dart';

/// [FLUTTER-RENDERER-FIDELITY] ClipRect, uniform & top-arch ClipRRect, Opacity, Transform
/// (translate, scale/flip, rotate), multi-stop LinearGradient, FractionallySizedBox, and
/// shrink-wrapped aligned Container inside Row inside Column.
Widget _swatch(int argb, double w, double h) => SizedBox(
  width: w,
  height: h,
  child: ColoredBox(color: Color(argb)),
);

Widget _topRow() => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    SizedBox(
      width: 100.0,
      height: 110.0,
      child: ClipRect(
        child: Stack(
          children: [
            _swatch(0xFF2B4C7E, 100.0, 110.0),
            Positioned(left: 40.0, top: 30.0, child: _swatch(0xFFE07A5F, 110.0, 110.0)),
          ],
        ),
      ),
    ),
    SizedBox(
      width: 104.0,
      height: 110.0,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(52.0)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [Color(0xFFF2CC8F), Color(0xFFE07A5F), Color(0xFF3D405B)],
              stops: const [0.0, 0.35, 1.0],
            ),
          ),
        ),
      ),
    ),
    SizedBox(
      width: 100.0,
      height: 110.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.0),
        child: Stack(
          children: [
            _swatch(0xFF3D405B, 100.0, 110.0),
            Positioned(left: 25.0, top: 25.0, child: Opacity(opacity: 0.5, child: _swatch(0xFF81B29A, 60.0, 60.0))),
            Opacity(opacity: 0.0, child: _swatch(0xFFFF0000, 100.0, 110.0)),
          ],
        ),
      ),
    ),
  ],
);

Widget _transformRow() => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    SizedBox(
      width: 100.0,
      height: 100.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Transform.translate(offset: const Offset(18.0, 14.0), child: _swatch(0xFF81B29A, 50.0, 50.0)),
      ),
    ),
    SizedBox(
      width: 100.0,
      height: 100.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Center(
          child: Transform.scale(
            scaleX: -0.8,
            scaleY: 1.2,
            child: Stack(
              children: [
                _swatch(0xFFF2CC8F, 60.0, 50.0),
                Positioned(left: 0.0, top: 0.0, child: _swatch(0xFFE07A5F, 22.0, 50.0)),
              ],
            ),
          ),
        ),
      ),
    ),
    SizedBox(
      width: 100.0,
      height: 100.0,
      child: ColoredBox(
        color: const Color(0xFF2B2A29),
        child: Center(child: Transform.rotate(angle: 0.35, child: _swatch(0xFFE07A5F, 56.0, 56.0))),
      ),
    ),
  ],
);

Widget _fractionBox() => SizedBox(
  width: 328.0,
  height: 110.0,
  child: ColoredBox(
    color: const Color(0xFF2B2A29),
    child: FractionallySizedBox(
      alignment: Alignment.bottomCenter,
      widthFactor: 0.7,
      heightFactor: 0.45,
      child: const ColoredBox(color: Color(0xFF688750)),
    ),
  ),
);

Widget _timelineShrinkRow() => SizedBox(
  width: 328.0,
  child: ColoredBox(
    color: const Color(0xFF272625),
    child: Padding(
      padding: EdgeInsets.all(12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.0,
        children: [
          Container(
            width: 78.0,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(vertical: 6.0),
            child: _swatch(0xFFE4935D, 50.0, 18.0),
          ),
          Expanded(child: _swatch(0xFF81B29A, 180.0, 44.0)),
        ],
      ),
    ),
  ),
);

Widget buildLayers() => ColoredBox(
  color: const Color(0xFF1E1B18),
  child: Padding(
    padding: EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.0,
      children: [
        _topRow(),
        _transformRow(),
        _fractionBox(),
        _timelineShrinkRow(),
        _swatch(0xFF3D405B, 328.0, 36.0),
      ],
    ),
  ),
);
