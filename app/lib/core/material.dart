// Cross-version Material import.
//
// Flutter 3.47+ deprecates `package:flutter/material.dart` in favour of the
// standalone `material_ui` package, while older SDKs (including the 3.44.x
// used to validate the first release) only ship the former. Importing this
// file keeps the app buildable on both lines until the minimum SDK is raised.
// ignore: deprecated_member_use
export 'package:flutter/material.dart';
