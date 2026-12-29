// osprey: namespace=list_probe
// osprey: module=Rows

import 'package:flutter/material.dart';

/// Alternating 30 and 110 pixel rows cover the 150 pixel viewport and 250 pixel cache in six rows.
int builtRows(int count) {
  return withEstimatedText(() {
    final list = ListView.builder(itemCount: count, itemBuilder: (context, index) =>
        SizedBox(height: index % 2 == 0 ? 30.0 : 110.0));
    return listLength(layoutRoot(list, const Size(300.0, 150.0)).children);
  });
}
