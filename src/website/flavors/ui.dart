// osprey: namespace=samples
// osprey: module=Ui
import 'package:flutter/material.dart';
Widget center(Widget child) => Center(child: child);
Widget text(String value) => Text(value);

/// [WEB-FLAVORS] Check the actual tree returned by each syntax flavor.
bool isGreeting(Widget root) => switch (root) {
  Center(child: final child) => switch (child) {
    Some(value: final value) => switch (value) {
      Text(data: final label) => label == "Hello, Osprey!",
      _ => false,
    },
    _ => false,
  },
  _ => false,
};
