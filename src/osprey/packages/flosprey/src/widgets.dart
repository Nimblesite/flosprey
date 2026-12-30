// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=Widgets

import 'package:material_color_utilities/dynamic_scheme_lib.dart';
import 'package:material_color_utilities/hct_lib.dart';
import 'package:material_color_utilities/material_dynamic_colors_lib.dart';
import 'package:material_color_utilities/scheme_tonal_spot_lib.dart';

import 'foundation.dart';
import 'painting.dart';
import 'theme_text.dart';

export 'foundation.dart';
export 'painting.dart';

/// Verbatim Flutter widget tree, theme context, and Material 3 widgets
/// ([FLAVOR-DART-FLUTTER-WIDGETS]).

/// Material 3 color palette for a theme, matching Flutter's `ColorScheme`.
class ColorScheme {
  final int primary;
  final int onPrimary;
  final int primaryContainer;
  final int onPrimaryContainer;
  final int secondaryContainer;
  final int onSecondaryContainer;
  final int surface;
  final int onSurface;
  final int onSurfaceVariant;
  final int surfaceContainerLow;
  final int surfaceContainerHighest;
  final int shadow;
  final int outline;
  final int outlineVariant;
  final int inversePrimary;
  final bool isDark;
  const ColorScheme({
    this.primary = 0xFF6750A4,
    this.onPrimary = 0xFFFFFFFF,
    this.primaryContainer = 0xFFEADDFF,
    this.onPrimaryContainer = 0xFF4F378B,
    this.secondaryContainer = 0xFFE8DEF8,
    this.onSecondaryContainer = 0xFF4A4458,
    this.surface = 0xFFFEF7FF,
    this.onSurface = 0xFF1D1B20,
    this.onSurfaceVariant = 0xFF49454F,
    this.surfaceContainerLow = 0xFFF7F2FA,
    this.surfaceContainerHighest = 0xFFE6E0E9,
    this.shadow = 0xFF000000,
    this.outline = 0xFF79747E,
    this.outlineVariant = 0xFFCAC4D0,
    this.inversePrimary = 0xFFD0BCFF,
    this.isDark = false,
  });
  /// Generate a [ColorScheme] derived from the given `seedColor`: the tonal-spot
  /// dynamic scheme of `material_color_utilities`, as Flutter's default
  /// `DynamicSchemeVariant.tonalSpot` builds it.
  factory ColorScheme.fromSeed({
    required int seedColor,
    Brightness brightness = Brightness.light,
    double contrastLevel = 0.0,
  }) => _seededOrBaseline(attempt(() => _colorSchemeOf(SchemeTonalSpot(
    sourceColorHct: Hct.fromInt(seedColor),
    isDark: brightness == Brightness.dark,
    contrastLevel: contrastLevel,
  ))));
  /// Creates the default Material 3 light color scheme.
  factory ColorScheme.light() => const ColorScheme();
  /// Creates the default Material 3 dark color scheme.
  factory ColorScheme.dark() => ColorScheme(
    primary: 0xFFD0BCFF,
    onPrimary: 0xFF381E72,
    primaryContainer: 0xFF4F378B,
    onPrimaryContainer: 0xFFEADDFF,
    secondaryContainer: 0xFF4A4458,
    onSecondaryContainer: 0xFFE8DEF8,
    surface: 0xFF141218,
    onSurface: 0xFFE6E0E9,
    onSurfaceVariant: 0xFFCAC4D0,
    surfaceContainerLow: 0xFF1D1B20,
    surfaceContainerHighest: 0xFF36343B,
    shadow: 0xFF000000,
    outline: 0xFF938F99,
    outlineVariant: 0xFF49454F,
    inversePrimary: 0xFF6750A4,
    isDark: true,
  );
}

/// The seeded scheme; the color math's arithmetic is checked in Osprey
/// ([FLAVOR-DART-ARITH]) where Dart's never fails, so a fault falls back to the
/// Material 3 baseline. Its list indexing performs `DartThrow`, which each host
/// handles (osprey#747: a Dart `catch` does not discharge it).
ColorScheme _seededOrBaseline(Result<ColorScheme, ArithFault> seeded) => switch (seeded) {
  Success(value: final scheme) => scheme,
  _ => const ColorScheme(),
};

/// The [ColorScheme] roles of a dynamic `scheme`.
ColorScheme _colorSchemeOf(DynamicScheme scheme) => ColorScheme(
  primary: MaterialDynamicColors.primary.getArgb(scheme),
  onPrimary: MaterialDynamicColors.onPrimary.getArgb(scheme),
  primaryContainer: MaterialDynamicColors.primaryContainer.getArgb(scheme),
  onPrimaryContainer: MaterialDynamicColors.onPrimaryContainer.getArgb(scheme),
  secondaryContainer: MaterialDynamicColors.secondaryContainer.getArgb(scheme),
  onSecondaryContainer: MaterialDynamicColors.onSecondaryContainer.getArgb(scheme),
  surface: MaterialDynamicColors.surface.getArgb(scheme),
  onSurface: MaterialDynamicColors.onSurface.getArgb(scheme),
  onSurfaceVariant: MaterialDynamicColors.onSurfaceVariant.getArgb(scheme),
  surfaceContainerLow: MaterialDynamicColors.surfaceContainerLow.getArgb(scheme),
  surfaceContainerHighest: MaterialDynamicColors.surfaceContainerHighest.getArgb(scheme),
  shadow: MaterialDynamicColors.shadow.getArgb(scheme),
  outline: MaterialDynamicColors.outline.getArgb(scheme),
  outlineVariant: MaterialDynamicColors.outlineVariant.getArgb(scheme),
  inversePrimary: MaterialDynamicColors.inversePrimary.getArgb(scheme),
  isDark: scheme.isDark,
);

/// Material typography scale, ported from
/// `packages/flutter/lib/src/material/text_theme.dart`.
class TextTheme {
  final TextStyle headlineMedium;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  const TextTheme({
    this.headlineMedium = const TextStyle(fontSize: 28.0, weight: 400, fontFamily: 'Roboto', letterSpacing: 0.0, height: 1.29, leadingDistribution: TextLeadingDistribution.even),
    this.titleLarge = const TextStyle(fontSize: 22.0, weight: 400, fontFamily: 'Roboto', letterSpacing: 0.0, height: 1.27, leadingDistribution: TextLeadingDistribution.even),
    this.titleMedium = const TextStyle(fontSize: 16.0, weight: 500, fontFamily: 'Roboto', letterSpacing: 0.15, height: 1.5, leadingDistribution: TextLeadingDistribution.even),
    this.bodyLarge = const TextStyle(fontSize: 16.0, weight: 400, fontFamily: 'Roboto', letterSpacing: 0.5, height: 1.5, leadingDistribution: TextLeadingDistribution.even),
    this.bodyMedium = const TextStyle(fontSize: 14.0, weight: 400, fontFamily: 'Roboto', letterSpacing: 0.25, height: 1.43, leadingDistribution: TextLeadingDistribution.even),
    this.bodySmall = const TextStyle(fontSize: 12.0, weight: 400, fontFamily: 'Roboto', letterSpacing: 0.4, height: 1.33, leadingDistribution: TextLeadingDistribution.even),
    this.labelLarge = const TextStyle(fontSize: 14.0, weight: 500, fontFamily: 'Roboto', letterSpacing: 0.1, height: 1.43, leadingDistribution: TextLeadingDistribution.even),
  });
}

/// Visual theme propagated through `BuildContext`, matching Flutter's `ThemeData`.
class ThemeData {
  final ColorScheme colorScheme;
  final Color? colorSchemeSeed;
  final TextTheme textTheme;
  final bool useMaterial3;
  final double defaultFontSize;
  /// The icon theme a `Theme` of this data hands down; null takes the scheme's default (`themeIcons`).
  final IconThemeData? iconTheme;
  const ThemeData({
    this.colorScheme = const ColorScheme(),
    this.colorSchemeSeed,
    this.textTheme = const TextTheme(),
    this.useMaterial3 = true,
    this.defaultFontSize = 14.0,
    this.iconTheme,
  });
  /// Creates the default light Material 3 `ThemeData`.
  factory ThemeData.light() => ThemeData(colorScheme: ColorScheme.light());
  /// Creates the default dark Material 3 `ThemeData`.
  factory ThemeData.dark() => ThemeData(colorScheme: ColorScheme.dark());
  /// Creates a `ThemeData` configured with `colorScheme`.
  factory ThemeData.from({required ColorScheme colorScheme}) => ThemeData(colorScheme: colorScheme);
}

/// A widget that declares a preferred size, ported from
/// `packages/flutter/lib/src/widgets/preferred_size.dart`.
typedef PreferredSizeWidget = Widget;

/// Imperative route stack widget and helpers, ported from
/// `packages/flutter/lib/src/widgets/navigator.dart`.
class Navigator extends Widget {
  final Key? key;
  final bool requestFocus;
  final String? restorationScopeId;
  final List<Page<Object?>> pages;
  final List<Object> observers;
  final bool Function(Route<Object?>, Object?)? onPopPage;

  /// Returns the nearest enclosing `NavigatorState` for `context`.
  static NavigatorState of(BuildContext context) => NavigatorState(context);

  /// Returns the nearest enclosing `NavigatorState`, or `null` if absent.
  static NavigatorState? maybeOf(BuildContext context) => NavigatorState(context);

  /// Pops the top-most route off the navigator enclosing `context`.
  static void pop(BuildContext context) {
    final _ = context;
  }

  const Navigator({
    this.key,
    this.requestFocus = true,
    this.restorationScopeId,
    this.pages = const <Page<Object?>>[],
    this.observers = const <Object>[],
    this.onPopPage,
  });
}

/// Data that might be useful in constructing a `Route`, ported from
/// `packages/flutter/lib/src/widgets/navigator.dart`.
class RouteSettings {
  final String? name;
  final Object? arguments;
  const RouteSettings({this.name, this.arguments});
}

/// Abstract route in a `Navigator`, ported from
/// `packages/flutter/lib/src/widgets/navigator.dart`.
abstract class Route<T> {
  final RouteSettings settings;
  const Route({this.settings = const RouteSettings()});
  /// Whether this route handles pop requests internally.
  bool get willHandlePopInternally => false;
  /// Whether this route is the top-most route on the navigator.
  bool get isCurrent => true;
  /// Result value when the route completes, if any.
  T? get completed => null;
  /// Called when the route has been popped from the navigator.
  bool didPop(Object? result) {
    final _ = result != null;
    return true;
  }
}

/// Controller for hero animations between routes, ported from
/// `packages/flutter/lib/src/widgets/heroes.dart`.
class HeroController {
  const HeroController();
}

/// Imperative navigator state handle, ported from
/// `packages/flutter/lib/src/widgets/navigator.dart`.
class NavigatorState {
  final BuildContext context;
  const NavigatorState(this.context);
  /// Pushes `route` onto the navigator stack.
  void push<T>(Route<T> route) {
    final _ = route;
  }
  /// Whether the navigator can pop the current route.
  bool canPop() => false;
  /// Pops the top-most route off the navigator.
  void pop([Object? result]) {
    final _ = result != null;
  }
  /// Pops the top-most route if it agrees to be popped.
  bool maybePop([Object? result]) {
    final _ = result != null;
    return false;
  }
}

/// Material adaptive page that builds a `MaterialPageRoute`, ported from
/// `packages/flutter/lib/src/material/page.dart`.
class MaterialPage<T> extends Page<T> {
  final Widget child;
  final bool maintainState;
  final bool fullscreenDialog;
  final bool allowSnapshotting;
  const MaterialPage({
    required this.child,
    this.maintainState = true,
    this.fullscreenDialog = false,
    this.allowSnapshotting = true,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });
  /// Creates the `MaterialPageRoute` represented by this page.
  @override
  Route<T> createRoute(BuildContext _context) => MaterialPageRoute<T>(
    builder: (_ctx) => child,
    settings: this,
  );
}

/// Modal route that replaces the entire screen, ported from
/// `packages/flutter/lib/src/widgets/pages.dart`.
abstract class PageRoute<T> extends Route<T> {
  const PageRoute({super.settings});
}

/// Modal route that blocks interaction with previous routes, ported from
/// `packages/flutter/lib/src/widgets/routes.dart`.
abstract class ModalRoute<T> extends PageRoute<T> {
  const ModalRoute({super.settings});
  /// Returns the modal route most tightly enclosing `context`, if any.
  static ModalRoute<T>? of<T>(BuildContext context) {
    final _ = context;
    return null;
  }
}

/// Material adaptive page route, ported from
/// `packages/flutter/lib/src/material/page.dart`.
class MaterialPageRoute<T> extends PageRoute<T> {
  final Widget Function(BuildContext) builder;
  const MaterialPageRoute({required this.builder, super.settings});
}

/// Describes the configuration of a `Route`, ported from
/// `packages/flutter/lib/src/widgets/navigator.dart`.
abstract class Page<T> extends RouteSettings {
  final Key? key;
  final String? restorationId;
  const Page({this.key, super.name, super.arguments, this.restorationId});
  Route<T> createRoute(BuildContext context);
}

/// Ambient media query data lookup, ported from
/// `packages/flutter/lib/src/widgets/media_query.dart`.
class MediaQuery {
  /// Returns the viewport `Size` of the enclosing media query.
  static Size sizeOf(BuildContext context) => context.viewportSize;
  /// The media the app is drawn on: its size, with nothing of the system over it.
  static MediaQueryData of(BuildContext context) => MediaQueryData(size: context.viewportSize);
}

/// Information about a piece of media, ported from `packages/flutter/lib/src/widgets/media_query.dart`.
class MediaQueryData {
  final Size size;
  final EdgeInsets padding;
  final EdgeInsets viewInsets;
  final EdgeInsets viewPadding;
  const MediaQueryData({
    this.size = const Size(0.0, 0.0),
    this.padding = EdgeInsets.zero,
    this.viewInsets = EdgeInsets.zero,
    this.viewPadding = EdgeInsets.zero,
  });
}

/// Easing curve descriptor, ported from
/// `packages/flutter/lib/src/animation/curves.dart`.
class Curve {
  final String name;
  const Curve(this.name);
}

/// Common Material easing curves, ported from
/// `packages/flutter/lib/src/animation/curves.dart`.
class Curves {
  /// A cubic animation curve that starts slowly and ends quickly.
  static const Curve easeIn = Curve('easeIn');
  /// A cubic animation curve that starts quickly and ends slowly.
  static const Curve easeOut = Curve('easeOut');
  /// A cubic animation curve that starts and ends slowly.
  static const Curve easeInOut = Curve('easeInOut');
  /// A linear animation curve.
  static const Curve linear = Curve('linear');
}

/// Transforms a double animation with a `Curve`, ported from
/// `packages/flutter/lib/src/animation/tween.dart`.
class CurveTween {
  final Curve curve;
  const CurveTween({required this.curve});
}

/// Minimal animation handle, ported from
/// `packages/flutter/lib/src/animation/animation.dart`.
class Animation<T> {
  final T value;
  const Animation(this.value);
  /// Chains a `CurveTween` onto this animation.
  Animation<double> drive(CurveTween tween) {
    final _ = tween;
    return const Animation<double>(1.0);
  }
}

/// An animation that is always stopped at a given `value`, ported from
/// `packages/flutter/lib/src/animation/animations.dart`.
Animation<T> AlwaysStoppedAnimation<T>(T value) => Animation<T>(value);

/// Animates the opacity of a widget, ported from
/// `packages/flutter/lib/src/widgets/transitions.dart`.
class FadeTransition extends Widget {
  final Animation<double> opacity;
  final Widget? child;
  const FadeTransition({required this.opacity, this.child});
}

/// A piece of routing information, ported from
/// `packages/flutter/lib/src/widgets/router.dart`.
class RouteInformation {
  final Uri uri;
  final Object? state;
  const RouteInformation({required this.uri, this.state});
}

/// Parses `RouteInformation` into a configuration of type `T`, ported from
/// `packages/flutter/lib/src/widgets/router.dart`.
abstract class RouteInformationParser<T> {
  const RouteInformationParser();
  T parseRouteInformation(RouteInformation routeInformation);
  RouteInformation? restoreRouteInformation(T configuration) => null;
}

/// Provides `RouteInformation` updates to a `Router`, ported from
/// `packages/flutter/lib/src/widgets/router.dart`.
abstract class RouteInformationProvider extends ChangeNotifier {
  final RouteInformation value;
  RouteInformationProvider({required this.value});
  /// Reports updated route information from the router back to the platform.
  void routerReportsNewRouteInformation(RouteInformation routeInformation) {
    final _ = routeInformation;
  }
}

/// Dispatches system back button events, ported from
/// `packages/flutter/lib/src/widgets/router.dart`.
abstract class BackButtonDispatcher {
  const BackButtonDispatcher();
  /// Invokes the active back-button handler, returning whether it was handled.
  bool invokeCallback() => false;
}

/// Delegate that builds the widget tree for a `Router`, ported from
/// `packages/flutter/lib/src/widgets/router.dart`.
abstract class RouterDelegate<T> extends Listenable {
  const RouterDelegate();
  Widget build(BuildContext context);
  bool popRoute();
  void setNewRoutePath(T configuration);
  /// Returns the current router configuration, if available.
  T? get currentConfiguration => null;
}

/// Root back button dispatcher, ported from
/// `packages/flutter/lib/src/widgets/router.dart`.
class RootBackButtonDispatcher extends BackButtonDispatcher {
  const RootBackButtonDispatcher();
}

/// Root of the render tree bound to a `FlutterView`, ported from
/// `packages/flutter/lib/src/rendering/view.dart`.
class RenderView {
  final FlutterView? flutterView;
  bool automaticSystemUiAdjustment;
  RenderView({this.flutterView, this.automaticSystemUiAdjustment = true});
}

/// Platform dispatcher metadata, ported from `dart:ui`.
class PlatformDispatcher {
  final FlutterView? implicitView;
  const PlatformDispatcher({this.implicitView});
  /// Initial route name reported by the host platform.
  String get defaultRouteName => '/';
}

/// Framework binding initializer stub.
class WidgetsFlutterBinding {
  /// Ensures the singleton `WidgetsBinding` instance is initialized.
  static WidgetsBinding ensureInitialized() => WidgetsBinding.instance;
}

/// Widgets framework binding singleton, ported from
/// `packages/flutter/lib/src/widgets/binding.dart`.
class WidgetsBinding {
  const WidgetsBinding();
  /// The global `WidgetsBinding` singleton instance.
  static final WidgetsBinding instance = WidgetsBinding();
  /// The platform dispatcher associated with this binding.
  PlatformDispatcher get platformDispatcher => const PlatformDispatcher();
  /// The active render views attached to this binding.
  List<RenderView> get renderViews => const <RenderView>[];
  /// Schedules `callback` to run after the current frame.
  void addPostFrameCallback(void Function(Duration) callback) {
    final _ = callback;
  }
  /// Requests a new frame from the engine.
  void scheduleFrame() {}
  /// Registers a lifecycle `observer` with the binding.
  void addObserver(Object observer) {
    final _ = observer;
  }
  /// Unregisters a lifecycle `observer` from the binding.
  void removeObserver(Object observer) {
    final _ = observer;
  }
}

/// Configuration bundle passed to `Router.withConfig` / `MaterialApp.router`,
/// ported from `packages/flutter/lib/src/widgets/router.dart`.
class RouterConfig<T> {
  final RouteInformationProvider? routeInformationProvider;
  final RouteInformationParser<T>? routeInformationParser;
  final RouterDelegate<T> routerDelegate;
  final BackButtonDispatcher? backButtonDispatcher;
  const RouterConfig({
    this.routeInformationProvider,
    this.routeInformationParser,
    required this.routerDelegate,
    this.backButtonDispatcher,
  });
}

/// Display a Material dialog above the current contents of the app, ported from
/// `packages/flutter/lib/src/material/dialog.dart`.
T? showDialog<T>({
  required BuildContext context,
  required Widget Function(BuildContext) builder,
}) {
  final _ = builder(context);
  return null;
}

bool _isScope(Widget widget, String typeName) => switch (widget) {
  InheritedScope(typeName: final name, data: _, child: _) => name == typeName,
  _ => false,
};

/// Inherited build context passed to widget `build` methods, ported from
/// `packages/flutter/lib/src/widgets/framework.dart`.
abstract class BuildContext {
  final ThemeData theme;
  final Size viewportSize;
  final bool mounted;
  final Widget? widget;
  /// The host's text engine; without one, text is estimated ([FLUTTER-RENDERER-TEXT]).
  final TextMeasurer? measure;
  /// The style of text that names none, as `DefaultTextStyle.of(context)` gives it.
  final TextStyle? textStyle;
  /// The colour of icons that name none, as `IconTheme.of(context).color` gives it.
  final int? iconColor;
  /// The direction of text and of rows, as `Directionality.maybeOf(context)` gives it.
  final TextDirection? textDirection;
  /// The size of icons that name none, as `IconTheme.of(context).size` gives it.
  final double? iconSize;
  /// The inherited widgets around this context, the nearest last.
  final List<Widget> scopes;
  const BuildContext(this.theme, this.viewportSize, {this.mounted = true, this.widget, this.measure, this.textStyle, this.iconColor, this.textDirection, this.iconSize, this.scopes = const []});
  /// Obtains the nearest ancestor inherited widget matching `typeName`.
  Widget? dependOnInheritedWidgetOfExactType(String typeName) {
    final named = foldList(scopes, <Widget>[], (found, scope) => _isScope(scope, typeName) ? [scope] : found);
    return listLength(named) > 0 ? named.first : null;
  }
  /// Obtains the element of the nearest inherited widget matching `typeName`.
  Element? getElementForInheritedWidgetOfExactType(String typeName) {
    final _ = typeName;
    return null;
  }
  /// Finds the nearest ancestor widget matching `typeName`.
  Widget? findAncestorWidgetOfExactType(String typeName) {
    final _ = typeName;
    return null;
  }
  /// Finds the nearest ancestor state matching `typeName`.
  Object? findAncestorStateOfType(String typeName) {
    final _ = typeName;
    return null;
  }
}

/// Default `BuildContext` for `State.context` outside `build`.
BuildContext stateDefaultContext() => Element(fallbackTheme(), const Size(390.0, 844.0));

/// Instantiation of a `Widget` at a location in the tree, ported from
/// `packages/flutter/lib/src/widgets/framework.dart`.
class Element extends BuildContext {
  const Element(super.theme, super.viewportSize, {super.mounted = true, super.widget, super.measure, super.textStyle, super.iconColor, super.textDirection, super.iconSize, super.scopes});
}

/// Registers a restorable property with `RestorationMixin` (no-op shim).
void registerForRestoration(Object property, String restorationId) {
  final _ = property;
  final _ = restorationId;
}

/// Base class for restorable state properties, ported from
/// `packages/flutter/lib/src/widgets/restoration_properties.dart`.
abstract class RestorableProperty<T> {
  const RestorableProperty();
  T get value => createDefaultValue();
  set value(T newValue) {
    final _ = newValue;
  }
  T createDefaultValue();
  T fromPrimitives(Object? data);
  void initWithValue(T value);
  Object? toPrimitives();
  void addListener(void Function() listener) {
    final _ = listener;
  }
  void removeListener(void Function() listener) {
    final _ = listener;
  }
  void notifyListeners() {}
  void dispose() {}
}

/// Applies a theme to the widgets under it, ported from `packages/flutter/lib/src/material/theme.dart`. Icons under it take
/// the theme's `iconTheme`, or the scheme's default icon colour where it names none (`themeIcons`).
class Theme extends Widget {
  final ThemeData data;
  final Widget child;
  const Theme({required this.data, required this.child});
  /// Returns the `ThemeData` from the closest enclosing `Theme` context.
  static ThemeData of(BuildContext context) => context.theme;
}

/// The colour and size of icons, ported from `packages/flutter/lib/src/widgets/icon_theme_data.dart`.
class IconThemeData {
  final int? color;
  final double? size;
  const IconThemeData({this.color, this.size});
}

/// The colour and size of the icons under it that name none, ported from
/// `packages/flutter/lib/src/widgets/icon_theme.dart`.
class IconTheme extends Widget {
  final IconThemeData data;
  final Widget child;
  const IconTheme({required this.data, required this.child});
  /// The icon theme around `context`, with `IconThemeData.fallback`'s black and 24.0 for what it leaves out.
  static IconThemeData of(BuildContext context) => IconThemeData(color: context.iconColor ?? 0xFF000000, size: context.iconSize ?? 24.0);
}

/// Semantic icon descriptor matching Flutter's `IconData`.
class IconData {
  final String name;
  final int codePoint;
  const IconData(this.name, this.codePoint);
}

/// Built-in Material icon constants matching Flutter's `Icons`.
class Icons {
  /// Material `add` icon.
  static const IconData add = IconData('add', 0xe047);
  /// Material `remove` icon.
  static const IconData remove = IconData('remove', 0xe516);
  /// Material `refresh` icon.
  static const IconData refresh = IconData('refresh', 0xe514);
  /// Material `home` icon.
  static const IconData home = IconData('home', 0xe318);
  /// Material `settings` icon.
  static const IconData settings = IconData('settings', 0xe57f);
  /// Material `check` icon.
  static const IconData check = IconData('check', 0xe156);
  /// Material `close` icon.
  static const IconData close = IconData('close', 0xe16a);
  /// Material `book` icon.
  static const IconData book = IconData('book', 0xe0ef);
  /// Material `person` icon.
  static const IconData person = IconData('person', 0xe491);
  /// Material `arrow_back` icon.
  static const IconData arrow_back = IconData('arrow_back', 0xe092);
  /// Material `menu` icon.
  static const IconData menu = IconData('menu', 0xe3dc);
  /// Material `search` icon.
  static const IconData search = IconData('search', 0xe567);
  /// Material `delete` icon.
  static const IconData delete = IconData('delete', 0xe1b9);
  /// Material `edit` icon.
  static const IconData edit = IconData('edit', 0xe21a);
  /// Material `favorite` icon.
  static const IconData favorite = IconData('favorite', 0xe25b);
  /// Material `info` icon.
  static const IconData info = IconData('info', 0xe33c);
  /// Material `warning` icon.
  static const IconData warning = IconData('warning', 0xe6cb);
  /// Material `people` icon.
  static const IconData people = IconData('people', 0xe486);
  /// Material `new_releases` icon.
  static const IconData new_releases = IconData('new_releases', 0xe41d);
  /// Material `list` icon.
  static const IconData list = IconData('list', 0xe384);
  /// Material `chevron_left` icon.
  static const IconData chevron_left = IconData('chevron_left', 0xe15e);
  /// Material `chevron_right` icon.
  static const IconData chevron_right = IconData('chevron_right', 0xe15f);
  /// Material `arrow_forward` icon.
  static const IconData arrow_forward = IconData('arrow_forward', 0xe09b);
  /// Material `explore` icon.
  static const IconData explore = IconData('explore', 0xe248);
  /// Material `auto_stories` icon.
  static const IconData auto_stories = IconData('auto_stories', 0xe0bf);
  /// Material `museum` icon.
  static const IconData museum = IconData('museum', 0xe414);
  /// Material `timeline` icon.
  static const IconData timeline = IconData('timeline', 0xe661);
  /// Material `collections_bookmark` icon.
  static const IconData collections_bookmark = IconData('collections_bookmark', 0xe17b);
  /// Material `star` icon.
  static const IconData star = IconData('star', 0xe5f9);
  /// Material `star_border` icon.
  static const IconData star_border = IconData('star_border', 0xe5fa);
  /// Material `location_on` icon.
  static const IconData location_on = IconData('location_on', 0xe3ab);
  /// Material `public` icon.
  static const IconData public = IconData('public', 0xe4f0);
  /// Material `check_circle` icon.
  static const IconData check_circle = IconData('check_circle', 0xe159);
  /// Material `radio_button_unchecked` icon.
  static const IconData radio_button_unchecked = IconData('radio_button_unchecked', 0xe504);
  /// Material `history_edu` icon.
  static const IconData history_edu = IconData('history_edu', 0xe315);
  /// Material `auto_awesome` icon.
  static const IconData auto_awesome = IconData('auto_awesome', 0xe0b7);
}

/// Signature for a function that creates a widget, ported from
/// `packages/flutter/lib/src/widgets/framework.dart`.
typedef WidgetBuilder = Widget Function(BuildContext context);

/// Input field value matching `packages/flutter/lib/src/services/text_input.dart`.
class TextEditingValue {
  final String text;
  /// Empty text editing value.
  static const TextEditingValue empty = TextEditingValue();
  const TextEditingValue({this.text = ''});
}

/// Controller for an editable text field, ported from
/// `packages/flutter/lib/src/widgets/editable_text.dart`.
class TextEditingController {
  final TextEditingValue value;
  const TextEditingController({this.value = const TextEditingValue()});
}

/// Input field decoration matching Flutter's `InputDecoration`.
class InputDecoration {
  final String? labelText;
  final String? hintText;
  const InputDecoration({this.labelText, this.hintText});
}

/// Destination item for `BottomNavigationBar`.
class BottomNavigationBarItem {
  final Widget icon;
  final String label;
  const BottomNavigationBarItem({required this.icon, required this.label});
}

/// Immutable Flutter widget tree (verbatim non-generic `Widget`).
sealed class Widget {}

/// Lowered target for any `class Foo extends StatelessWidget`.
class Stateless extends Widget {
  final String typeName;
  final Widget Function(BuildContext) build;
  const Stateless(this.typeName, this.build);
}

/// Lowered target for any `class Foo extends InheritedWidget` / `InheritedNotifier`.
class InheritedScope extends Widget {
  final String typeName;
  final Object? data;
  final Widget child;
  const InheritedScope(this.typeName, this.data, this.child);
}

/// Abstract base class for user-defined stateless widgets.
abstract class StatelessWidget extends Widget {
  final Key? key;
  const StatelessWidget({this.key});
  Widget build(BuildContext context);
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    final _ = properties;
  }
}

/// Abstract base class for user-defined stateful widgets.
abstract class StatefulWidget extends Widget {
  final Key? key;
  const StatefulWidget({this.key});
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    final _ = properties;
  }
}

/// Abstract base class for widgets that propagate information down the tree.
abstract class InheritedWidget extends Widget {
  final Key? key;
  final Widget child;
  const InheritedWidget({this.key, required this.child});
  bool updateShouldNotify(InheritedWidget oldWidget);
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    final _ = properties;
  }
}

/// An inherited widget for a `Listenable` notifier, ported from
/// `packages/flutter/lib/src/widgets/inherited_notifier.dart`.
abstract class InheritedNotifier<T> extends InheritedWidget {
  final T? notifier;
  const InheritedNotifier({super.key, this.notifier, required super.child});
  /// Whether dependents should be notified when `oldWidget` is replaced.
  @override
  bool updateShouldNotify(InheritedNotifier<T> _oldWidget) => false;
}

/// A widget that delegates its build to a callback, ported from
/// `packages/flutter/lib/src/widgets/basic.dart` (`Builder`).
class Builder extends Widget {
  final Widget Function(BuildContext) builder;
  const Builder({required this.builder});
}

/// A run of text with a single style, matching Flutter's `Text`.
class Text extends Widget {
  final String data;
  final TextStyle? style;
  final TextDirection? textDirection;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;
  final int? maxLines;
  const Text(this.data, {this.style, this.textDirection, this.overflow, this.textAlign, this.softWrap, this.maxLines});
}

/// A run of selectable text, ported from `packages/flutter/lib/src/material/selectable_text.dart`.
class SelectableText extends Widget {
  final String data;
  final TextStyle? style;
  const SelectableText(this.data, {this.style});
}

/// Displays a tree of styled `TextSpan`s, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class RichText extends Widget {
  final TextSpan text;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final bool softWrap;
  final TextOverflow overflow;
  const RichText({
    required this.text,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.softWrap = true,
    this.overflow = TextOverflow.clip,
  });
}

/// A graphical icon widget, matching Flutter's `Icon`.
class Icon extends Widget {
  final IconData icon;
  final double? size;
  final int? color;
  const Icon(this.icon, {this.size, this.color});
}

/// A widget that displays an image, ported from `packages/flutter/lib/src/widgets/image.dart`.
class Image extends Widget {
  final String asset;
  final double? width;
  final double? height;
  final Animation<double>? opacity;
  final Color? color;
  final BlendMode? colorBlendMode;
  final BoxFit? fit;
  final ImageRepeat repeat;
  final Alignment alignment;
  const Image({
    required this.asset,
    this.width,
    this.height,
    this.opacity,
    this.color,
    this.colorBlendMode,
    this.fit,
    this.repeat = ImageRepeat.noRepeat,
    this.alignment = Alignment.center,
  });

  /// Creates a widget that displays an image obtained from an asset bundle.
  factory Image.asset(
    String name, {
    double? width,
    double? height,
    Animation<double>? opacity,
    Color? color,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Alignment alignment = Alignment.center,
  }) => Image(
    asset: name,
    width: width,
    height: height,
    opacity: opacity,
    color: color,
    colorBlendMode: colorBlendMode,
    fit: fit,
    repeat: repeat,
    alignment: alignment,
  );
}

/// Makes its child partially transparent, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class Opacity extends Widget {
  final double opacity;
  final Widget? child;
  const Opacity({required this.opacity, this.child});
}

/// Clips its child using a rectangle, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class ClipRect extends Widget {
  final Clip clipBehavior;
  final Widget? child;
  const ClipRect({this.clipBehavior = Clip.hardEdge, this.child});
}

/// Clips its child using a rounded rectangle, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class ClipRRect extends Widget {
  final BorderRadius borderRadius;
  final Clip clipBehavior;
  final Widget? child;
  const ClipRRect({this.borderRadius = BorderRadius.zero, this.clipBehavior = Clip.antiAlias, this.child});
}

/// Clips its child using an oval, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class ClipOval extends Widget {
  final Clip clipBehavior;
  final Widget? child;
  const ClipOval({this.clipBehavior = Clip.antiAlias, this.child});
}

/// Applies an affine 2D transform before painting its child, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class Transform extends Widget {
  final double scaleX;
  final double scaleY;
  final double offsetX;
  final double offsetY;
  final double angle;
  final Alignment alignment;
  final Widget? child;
  const Transform({
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.angle = 0.0,
    this.alignment = Alignment.center,
    this.child,
  });

  /// Creates a widget that translates its child by `offset`.
  factory Transform.translate({required Offset offset, Widget? child}) =>
      Transform(offsetX: offset.dx, offsetY: offset.dy, child: child);

  /// Creates a widget that scales its child uniformly or per axis around `alignment`.
  factory Transform.scale({
    double? scale,
    double? scaleX,
    double? scaleY,
    Alignment alignment = Alignment.center,
    Widget? child,
  }) => Transform(
    scaleX: scaleX ?? scale ?? 1.0,
    scaleY: scaleY ?? scale ?? 1.0,
    alignment: alignment,
    child: child,
  );

  /// Creates a widget that rotates its child clockwise by `angle` radians around `alignment`.
  factory Transform.rotate({
    required double angle,
    Alignment alignment = Alignment.center,
    Widget? child,
  }) => Transform(angle: angle, alignment: alignment, child: child);

  /// Creates a widget that mirrors its child horizontally (`flipX`) and/or vertically (`flipY`) around its centre.
  factory Transform.flip({
    bool flipX = false,
    bool flipY = false,
    Widget? child,
  }) => Transform(scaleX: flipX ? -1.0 : 1.0, scaleY: flipY ? -1.0 : 1.0, child: child);
}

/// Sizes its child to a fraction of the total available space, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class FractionallySizedBox extends Widget {
  final Alignment alignment;
  final double? widthFactor;
  final double? heightFactor;
  final Widget? child;
  const FractionallySizedBox({
    this.alignment = Alignment.center,
    this.widthFactor,
    this.heightFactor,
    this.child,
  });
}

/// Centers its child within itself, matching Flutter's `Center`.
class Center extends Widget {
  final double? widthFactor;
  final double? heightFactor;
  final Widget? child;
  const Center({this.widthFactor, this.heightFactor, this.child});
}

/// Aligns its child within itself, matching Flutter's `Align`.
class Align extends Widget {
  final Alignment alignment;
  final double? widthFactor;
  final double? heightFactor;
  final Widget? child;
  const Align({this.alignment = const Alignment(0.0, 0.0), this.widthFactor, this.heightFactor, this.child});
}

/// Insets its child by `padding`, matching Flutter's `Padding`.
class Padding extends Widget {
  final EdgeInsets padding;
  final Widget? child;
  const Padding({required this.padding, this.child});
}

/// A box with a specified size, matching Flutter's `SizedBox`.
class SizedBox extends Widget {
  final Key? key;
  final double? width;
  final double? height;
  final Widget? child;
  const SizedBox({this.key, this.width, this.height, this.child});
  /// Creates a box that becomes as large as its parent allows.
  factory SizedBox.expand({Key? key, Widget? child}) =>
      SizedBox(key: key, width: 1000000.0, height: 1000000.0, child: child);
  /// Creates a box that becomes as small as its parent allows.
  factory SizedBox.shrink({Key? key, Widget? child}) =>
      SizedBox(key: key, width: 0.0, height: 0.0, child: child);
  /// Creates a box with the specified `size`.
  factory SizedBox.fromSize({Key? key, Size? size, Widget? child}) =>
      SizedBox(key: key, width: size?.width, height: size?.height, child: child);
  /// Creates a box whose width and height are both equal to `dimension`.
  factory SizedBox.square({Key? key, double? dimension, Widget? child}) =>
      SizedBox(key: key, width: dimension, height: dimension, child: child);
}

/// A widget that draws a box representing where other widgets will one day be added.
class Placeholder extends Widget {
  final int color;
  final double strokeWidth;
  final double fallbackWidth;
  final double fallbackHeight;
  final Widget? child;
  const Placeholder({
    this.color = 0xFF455A64,
    this.strokeWidth = 2.0,
    this.fallbackWidth = 400.0,
    this.fallbackHeight = 400.0,
    this.child,
  });
}

/// Imposes additional `BoxConstraints` on its child.
class ConstrainedBox extends Widget {
  final BoxConstraints constraints;
  final Widget? child;
  const ConstrainedBox({required this.constraints, this.child});
}

/// Expands a child of a `Row` or `Column`, matching Flutter's `Expanded`.
class Expanded extends Widget {
  final int flex;
  final Widget child;
  const Expanded({this.flex = 1, required this.child});
}

/// Convenience widget combining painting, positioning, and sizing.
class Container extends Widget {
  final int? color;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final BoxDecoration? decoration;
  final Alignment? alignment;
  final BoxConstraints? constraints;
  final Widget? child;
  const Container({
    this.color,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.decoration,
    this.alignment,
    this.constraints,
    this.child,
  });
}

/// Paints a `BoxDecoration` around its child.
class DecoratedBox extends Widget {
  final BoxDecoration decoration;
  final Widget? child;
  const DecoratedBox({required this.decoration, this.child});
}

/// Determines the ambient `TextDirection`, matching Flutter's `Directionality`.
class Directionality extends Widget {
  final TextDirection textDirection;
  final Widget child;
  const Directionality({required this.textDirection, required this.child});
  /// The direction of text around `context`. Throws where no `Directionality` or `MaterialApp` gives one, as the Flutter SDK's does.
  static TextDirection of(BuildContext context) => context.textDirection ?? (throw FlutterError('No Directionality widget found.'));
  /// The direction of text around `context`, if anything gives one.
  static TextDirection? maybeOf(BuildContext context) => context.textDirection;
}

/// Insets its child to avoid operating system intrusions.
class SafeArea extends Widget {
  final Widget child;
  const SafeArea({required this.child});
}

/// Initial scroll position in logical pixels for a newly built viewport.
class ScrollController {
  final double initialScrollOffset;
  /// Told where the view stands each time it is laid out.
  final void Function(ScrollPosition)? onAttach;
  const ScrollController({this.initialScrollOffset = 0.0, this.onAttach});
}

/// Where a scroll view stands: `pixels` from its start, at most `maxScrollExtent`.
class ScrollPosition {
  final double pixels;
  final double maxScrollExtent;
  const ScrollPosition({required this.pixels, required this.maxScrollExtent});
}

/// A box in which a single widget can be scrolled.
class SingleChildScrollView extends Widget {
  final Widget? child;
  final ScrollController? controller;
  const SingleChildScrollView({this.child, this.controller});
}

/// Displays its children in a vertical array, matching Flutter's `Column`.
class Column extends Widget {
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection? textDirection;
  final double spacing;
  final List<Widget> children;
  const Column({
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.textDirection,
    this.spacing = 0.0,
    this.children = const [],
  });
}

/// Displays its children in a horizontal array, matching Flutter's `Row`.
class Row extends Widget {
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection? textDirection;
  final double spacing;
  final List<Widget> children;
  const Row({
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.textDirection,
    this.spacing = 0.0,
    this.children = const [],
  });
}

/// Displays its children in a one-dimensional array, ported from
/// `packages/flutter/lib/src/widgets/basic.dart` (`Flex`).
class Flex extends Widget {
  final Axis direction;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection? textDirection;
  final Clip clipBehavior;
  final double spacing;
  final List<Widget> children;
  const Flex({
    required this.direction,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.textDirection,
    this.clipBehavior = Clip.none,
    this.spacing = 0.0,
    this.children = const [],
  });
}

/// Controls how a child of a `Row`, `Column`, or `Flex` flexes, ported from
/// `packages/flutter/lib/src/widgets/basic.dart` (`Flexible`).
class Flexible extends Widget {
  final int flex;
  final FlexFit fit;
  final Widget child;
  const Flexible({this.flex = 1, this.fit = FlexFit.loose, required this.child});
}

/// Positions its children relative to the edges of its box, ported from
/// `packages/flutter/lib/src/widgets/basic.dart` (`Stack`).
class Stack extends Widget {
  final Alignment alignment;
  final TextDirection? textDirection;
  final StackFit fit;
  final Clip clipBehavior;
  final List<Widget> children;
  const Stack({
    this.alignment = const Alignment(-1.0, -1.0),
    this.textDirection,
    this.fit = StackFit.loose,
    this.clipBehavior = Clip.hardEdge,
    this.children = const [],
  });
}

/// Controls where a child of a `Stack` is positioned, ported from
/// `packages/flutter/lib/src/widgets/basic.dart` (`Positioned`).
class Positioned extends Widget {
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
  final double? width;
  final double? height;
  final Widget child;
  const Positioned({
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.width,
    this.height,
    required this.child,
  });
  /// Creates a positioned child that fills the stack, each edge `0.0` from it unless given.
  factory Positioned.fill({double? left = 0.0, double? top = 0.0, double? right = 0.0, double? bottom = 0.0, required Widget child}) =>
      Positioned(left: left, top: top, right: right, bottom: bottom, child: child);
}

/// Paints its area with a specified `Color`, ported from
/// `packages/flutter/lib/src/widgets/basic.dart` (`ColoredBox`).
class ColoredBox extends Widget {
  final Color color;
  final Widget? child;
  const ColoredBox({required this.color, this.child});
}

/// Detects gestures on its child, ported from
/// `packages/flutter/lib/src/widgets/gesture_detector.dart`.
class GestureDetector extends Widget {
  final VoidCallback? onTap;
  final Widget? child;
  const GestureDetector({this.onTap, this.child});
}

/// A scrollable list of widgets arranged linearly, matching Flutter's `ListView`.
class ListView extends Widget {
  final List<Widget> children;
  /// Whether the list is only as tall as its children, where it would otherwise fill the height it is given.
  final bool shrinkWrap;
  /// How many items `ListView.builder` has, and the builder that layout calls for every one of them with the list's own
  /// context. The Flutter SDK builds only the items near the viewport.
  final int itemCount;
  final Widget Function(BuildContext, int)? itemBuilder;
  /// `itemCount` and `itemBuilder` are for `ListView.builder` alone. They are here because the older compiler that the
  /// playground runs in the browser lets a factory store a function it was handed only through this constructor.
  const ListView({this.children = const [], this.shrinkWrap = false, this.itemCount = 0, this.itemBuilder});
  /// Creates a scrollable linear array of `itemCount` widgets, all of them built when the list is laid out.
  factory ListView.builder({required int itemCount, required Widget Function(BuildContext, int) itemBuilder, bool shrinkWrap = false}) =>
      ListView(shrinkWrap: shrinkWrap, itemCount: itemCount, itemBuilder: itemBuilder);
}

/// A flexible space that can be used to adjust spacing in a `Row` or `Column`,
/// ported from `packages/flutter/lib/src/widgets/spacer.dart`.
class Spacer extends Widget {
  final int flex;
  const Spacer({this.flex = 1});
}

/// A Material Design panel that slides in horizontally from the edge of a
/// `Scaffold`, ported from `packages/flutter/lib/src/material/drawer.dart`.
class Drawer extends Widget {
  final Widget? child;
  const Drawer({this.child});
}

/// Destination item inside a `NavigationRail`, ported from
/// `packages/flutter/lib/src/material/navigation_rail.dart`.
class NavigationRailDestination {
  final Widget icon;
  final Widget? selectedIcon;
  final Widget label;
  const NavigationRailDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}

/// A Material Design navigation rail, ported from
/// `packages/flutter/lib/src/material/navigation_rail.dart`.
class NavigationRail extends Widget {
  final List<NavigationRailDestination> destinations;
  final int? selectedIndex;
  final void Function(int)? onDestinationSelected;
  final Widget? leading;
  final Widget? trailing;
  final bool extended;
  const NavigationRail({
    required this.destinations,
    this.selectedIndex,
    this.onDestinationSelected,
    this.leading,
    this.trailing,
    this.extended = false,
  });
}

/// Defines how a `BottomNavigationBar` lays out its items, ported from
/// `packages/flutter/lib/src/material/bottom_navigation_bar.dart`.
enum BottomNavigationBarType {
  fixed,
  shifting,
}

/// The various kinds of material in Material Design, ported from
/// `packages/flutter/lib/src/material/material.dart`.
enum MaterialType {
  canvas,
  card,
  circle,
  button,
  transparency,
}

/// A piece of Material surface, ported from `packages/flutter/lib/src/material/material.dart`.
class Material extends Widget {
  final MaterialType type;
  final int? color;
  final int? shadowColor;
  final int? surfaceTintColor;
  final double elevation;
  final TextStyle? textStyle;
  final BorderRadius? borderRadius;
  final ShapeBorder? shape;
  final bool borderOnForeground;
  final Clip clipBehavior;
  final Duration animationDuration;
  final Widget? child;
  const Material({
    this.type = MaterialType.canvas,
    this.color,
    this.shadowColor,
    this.surfaceTintColor,
    this.elevation = 0.0,
    this.textStyle,
    this.borderRadius,
    this.shape,
    this.borderOnForeground = true,
    this.clipBehavior = Clip.none,
    this.animationDuration = const Duration(milliseconds: 200),
    this.child,
  });
}

/// A Material Design card, matching Flutter's `Card` (elevated, filled, outlined).
class Card extends Widget {
  final int? color;
  final int? shadowColor;
  final int? surfaceTintColor;
  final double? elevation;
  final ShapeBorder? shape;
  final EdgeInsets? margin;
  final Clip? clipBehavior;

  /// Flutter's private `_variant`: 'elevated', 'filled' or 'outlined'. Public so rendering
  /// can lay each variant out.
  final String variant;
  final Widget? child;

  /// Creates a Material Design card.
  ///
  /// The unnamed constructor keeps [variant] as a parameter: an initializer list on a
  /// sealed subclass in a library still leaves `variant` empty on Osprey 0.51.2 (osprey#858).
  const Card({
    this.color,
    this.shadowColor,
    this.surfaceTintColor,
    this.elevation,
    this.shape,
    this.margin,
    this.clipBehavior,
    this.child,
    this.variant = 'elevated',
  });

  /// Create a filled variant of Card.
  const Card.filled({
    this.color,
    this.shadowColor,
    this.surfaceTintColor,
    this.elevation,
    this.shape,
    this.margin,
    this.clipBehavior,
    this.child,
  }) : variant = 'filled';

  /// Create an outlined variant of Card.
  const Card.outlined({
    this.color,
    this.shadowColor,
    this.surfaceTintColor,
    this.elevation,
    this.shape,
    this.margin,
    this.clipBehavior,
    this.child,
  }) : variant = 'outlined';
}

/// A thin horizontal line with padding, matching Flutter's `Divider`.
class Divider extends Widget {
  final double? height;
  final double? thickness;
  final double? indent;
  final double? endIndent;
  final int? color;
  final BorderRadius? radius;
  const Divider({
    this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.radius,
  });

  /// Creates a `BorderSide` for a divider, matching Flutter's `Divider.createBorderSide`.
  static BorderSide createBorderSide(BuildContext? context, {int? color, double? width}) {
    final fallbackColor = switch (context) {
      Some(value: final c) => c.theme.colorScheme.outlineVariant,
      null => Colors.black,
    };
    final effectiveColor = color ?? fallbackColor;
    final effectiveWidth = width ??
        switch (context) {
          Some(value: final c) => c.theme.useMaterial3 ? 1.0 : 0.0,
          null => 0.0,
        };
    return BorderSide(color: effectiveColor, width: effectiveWidth);
  }
}

/// A thin vertical line with padding on either side, matching Flutter's `VerticalDivider`.
class VerticalDivider extends Widget {
  final double? width;
  final double? thickness;
  final double? indent;
  final double? endIndent;
  final int? color;
  final BorderRadius? radius;
  const VerticalDivider({
    this.width,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.radius,
  });
}

/// A Material Design elevated button, matching Flutter's `ElevatedButton`.
class ElevatedButton extends Widget {
  final VoidCallback? onPressed;
  final Widget? child;
  const ElevatedButton({required this.onPressed, required this.child});
}

/// A Material Design text button, matching Flutter's `TextButton`.
class TextButton extends Widget {
  final VoidCallback? onPressed;
  final Widget child;
  const TextButton({required this.onPressed, required this.child});
}

/// An iOS-style button, matching Flutter's `CupertinoButton`
/// (`packages/flutter/lib/src/cupertino/button.dart`). It is laid out and
/// tapped as the leaf button it is, like `TextButton`.
class CupertinoButton extends Widget {
  final Widget child;
  final VoidCallback? onPressed;
  const CupertinoButton({required this.child, this.onPressed});
}

/// A Material 3 filled button, matching Flutter's `FilledButton`.
class FilledButton extends Widget {
  final VoidCallback? onPressed;
  final Widget? child;

  /// Flutter's private `_variant`: `true` when constructed with `FilledButton.tonal`.
  final bool tonal;

  /// Create a FilledButton.
  const FilledButton({required this.onPressed, required this.child, this.tonal = false});

  /// Create a tonal variant of FilledButton.
  factory FilledButton.tonal({required VoidCallback? onPressed, required Widget? child}) =>
      FilledButton(onPressed: onPressed, child: child, tonal: true);
}

/// A Material Design outlined button, matching Flutter's `OutlinedButton`.
class OutlinedButton extends Widget {
  final VoidCallback? onPressed;
  final Widget child;
  const OutlinedButton({required this.onPressed, required this.child});
}

/// A Material Design icon button, matching Flutter's `IconButton`.
class IconButton extends Widget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double? iconSize;
  const IconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.iconSize,
  });
}

/// A Material Design floating action button.
class FloatingActionButton extends Widget {
  final VoidCallback? onPressed;
  final String? tooltip;
  final Widget? child;
  const FloatingActionButton({required this.onPressed, this.tooltip, this.child});
}

/// A Material Design checkbox, matching Flutter's `Checkbox`.
class Checkbox extends Widget {
  final bool value;
  final void Function(bool?)? onChanged;
  final int? activeColor;
  const Checkbox({required this.value, required this.onChanged, this.activeColor});
}

/// A Material Design switch, matching Flutter's `Switch`.
class Switch extends Widget {
  final bool value;
  final void Function(bool)? onChanged;
  final int? activeColor;
  const Switch({required this.value, required this.onChanged, this.activeColor});
}

/// A Material Design chip, matching Flutter's `Chip`.
class Chip extends Widget {
  final Widget label;
  final int? backgroundColor;
  final VoidCallback? onDeleted;
  const Chip({required this.label, this.backgroundColor, this.onDeleted});
}

/// A single fixed-height row, matching Flutter's `ListTile`.
class ListTile extends Widget {
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final bool selected;
  final bool enabled;
  final bool dense;
  final VoidCallback? onTap;
  const ListTile({
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.enabled = true,
    this.dense = false,
    this.onTap,
  });
}

/// A Material Design linear progress indicator.
class LinearProgressIndicator extends Widget {
  final double? value;
  final int? color;
  final int? backgroundColor;
  final double? minHeight;
  const LinearProgressIndicator({
    this.value,
    this.color,
    this.backgroundColor,
    this.minHeight,
  });
}

/// A Material Design circular progress indicator.
class CircularProgressIndicator extends Widget {
  final double? value;
  final int? color;
  final int? backgroundColor;
  const CircularProgressIndicator({this.value, this.color, this.backgroundColor});
}

/// A Material Design text field, matching Flutter's `TextField`.
class TextField extends Widget {
  final TextEditingController? controller;
  final InputDecoration? decoration;
  final bool obscureText;
  final void Function(String)? onChanged;
  const TextField({this.controller, this.decoration, this.obscureText = false, this.onChanged});
}

/// A Material Design dialog, ported from `packages/flutter/lib/src/material/dialog.dart`.
class Dialog extends Widget {
  final int? backgroundColor;
  final double? elevation;
  final int? shadowColor;
  final int? surfaceTintColor;
  final EdgeInsets? insetPadding;
  final Clip? clipBehavior;
  final ShapeBorder? shape;
  final Alignment? alignment;
  final Widget? child;
  const Dialog({
    this.backgroundColor,
    this.elevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.insetPadding,
    this.clipBehavior,
    this.shape,
    this.alignment,
    this.child,
  });
}

/// A lightweight message with an optional action, matching Flutter's `SnackBar`.
class SnackBar extends Widget {
  final Widget content;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SnackBar({required this.content, this.actionLabel, this.onAction});
}

/// A Material Design alert dialog, matching Flutter's `AlertDialog`.
class AlertDialog extends Widget {
  final Widget? title;
  final Widget? content;
  final List<Widget> actions;
  const AlertDialog({this.title, this.content, this.actions = const []});
}

/// A Material Design bottom navigation bar.
class BottomNavigationBar extends Widget {
  final List<BottomNavigationBarItem> items;
  final int currentIndex;
  final void Function(int)? onTap;
  final BottomNavigationBarType? type;
  final int? backgroundColor;
  final int? selectedItemColor;
  final int? unselectedItemColor;
  const BottomNavigationBar({
    required this.items,
    this.currentIndex = 0,
    this.onTap,
    this.type,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
  });
}

/// A Material Design tab, matching Flutter's `Tab`.
class Tab extends Widget {
  final String? text;
  final Widget? icon;
  const Tab({this.text, this.icon});
}

/// A Material Design tab bar, matching Flutter's `TabBar`.
class TabBar extends Widget {
  final List<Widget> tabs;
  final int currentIndex;
  final void Function(int)? onTap;
  final TabController? controller;
  const TabBar({required this.tabs, this.currentIndex = 0, this.onTap, this.controller});
}

/// A Material Design app bar, matching Flutter's `AppBar`.
class AppBar extends Widget {
  final Key? key;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? title;
  final List<Widget> actions;
  final Widget? flexibleSpace;
  final Widget? bottom;
  final double? elevation;
  final Color? shadowColor;
  final ShapeBorder? shape;
  final int? backgroundColor;
  final Object? iconTheme;
  final Object? actionsIconTheme;
  final bool primary;
  final bool? centerTitle;
  final bool excludeHeaderSemantics;
  final double? titleSpacing;
  final double toolbarOpacity;
  final double bottomOpacity;
  final double? toolbarHeight;
  final double? leadingWidth;
  final TextStyle? toolbarTextStyle;
  final TextStyle? titleTextStyle;
  final Object? systemOverlayStyle;
  const AppBar({
    this.key,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.title,
    this.actions = const [],
    this.flexibleSpace,
    this.bottom,
    this.elevation,
    this.shadowColor,
    this.shape,
    this.backgroundColor,
    this.iconTheme,
    this.actionsIconTheme,
    this.primary = true,
    this.centerTitle,
    this.excludeHeaderSemantics = false,
    this.titleSpacing,
    this.toolbarOpacity = 1.0,
    this.bottomOpacity = 1.0,
    this.toolbarHeight,
    this.leadingWidth,
    this.toolbarTextStyle,
    this.titleTextStyle,
    this.systemOverlayStyle,
  });
}

/// Implements the basic Material Design visual layout structure.
class Scaffold extends Widget {
  final Key? key;
  final Widget? appBar;
  final Widget? body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final Widget? bottomSheet;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;
  final bool primary;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  final Color? drawerScrimColor;
  final double? drawerEdgeDragWidth;
  final bool drawerEnableOpenDragGesture;
  final bool endDrawerEnableOpenDragGesture;
  final List<Widget>? persistentFooterButtons;
  final Object? floatingActionButtonLocation;
  final Object? floatingActionButtonAnimator;
  final Object? drawerDragStartBehavior;
  const Scaffold({
    this.key,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.bottomSheet,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.primary = true,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
    this.drawerScrimColor,
    this.drawerEdgeDragWidth,
    this.drawerEnableOpenDragGesture = true,
    this.endDrawerEnableOpenDragGesture = true,
    this.persistentFooterButtons,
    this.floatingActionButtonLocation,
    this.floatingActionButtonAnimator,
    this.drawerDragStartBehavior,
  });
}

/// Top-level Material Design application widget.
class MaterialApp extends Widget {
  final String title;
  final ThemeData? theme;
  final Widget? home;
  final Object? routerConfig;
  final bool debugShowCheckedModeBanner;
  const MaterialApp({this.title = '', this.theme, this.home, this.routerConfig, this.debugShowCheckedModeBanner = true});
  /// Creates a `HeroController` configured for Material page transitions.
  static HeroController createMaterialHeroController() => const HeroController();
  /// Creates a `MaterialApp` that uses a `Router` via `routerConfig`.
  factory MaterialApp.router({
    String title = '',
    ThemeData? theme,
    Object? routerConfig,
    Widget Function(BuildContext, Widget?)? builder,
  }) {
    final _ = builder != null;
    return MaterialApp(title: title, theme: theme, routerConfig: routerConfig);
  }
}

/// Supplies a `HeroController` to descendant `Navigator`s.
class HeroControllerScope extends Widget {
  final HeroController? controller;
  final Widget child;
  const HeroControllerScope({this.controller, required this.child});
  /// Creates a scope that disables hero animations for its subtree.
  factory HeroControllerScope.none({required Widget child}) =>
      HeroControllerScope(controller: null, child: child);
}

/// Manages back navigation gestures, ported from `widgets/pop_scope.dart`.
class PopScope extends Widget {
  final bool canPop;
  final Widget child;
  const PopScope({this.canPop = true, required this.child});
}

/// Annotates the widget tree with accessibility semantics.
class Semantics extends Widget {
  final bool container;
  final bool explicitChildNodes;
  final bool scopesRoute;
  final bool? link;
  final Widget? child;
  const Semantics({
    this.container = false,
    this.explicitChildNodes = false,
    this.scopesRoute = false,
    this.link,
    this.child,
  });
}

/// Enables or disables tickers for a subtree.
class TickerMode extends Widget {
  final bool enabled;
  final Widget child;
  const TickerMode({required this.enabled, required this.child});
}

/// A rectangular area that responds to touch, ported from `packages/flutter/lib/src/material/ink_well.dart`. No
/// splash is drawn.
class InkWell extends Widget {
  final void Function()? onTap;
  final BorderRadius? borderRadius;
  final Widget? child;
  const InkWell({this.onTap, this.borderRadius, this.child});
}

/// Builds its child from the constraints it is given, ported from `packages/flutter/lib/src/widgets/layout_builder.dart`.
class LayoutBuilder extends Widget {
  final Widget Function(BuildContext, BoxConstraints) builder;
  const LayoutBuilder({required this.builder});
}

/// The text style of the `Text` under it that names none, ported from `packages/flutter/lib/src/widgets/text.dart`.
class DefaultTextStyle extends Widget {
  final TextStyle style;
  final Widget child;
  const DefaultTextStyle({required this.style, required this.child});
}

/// Shows a message when long pressed or hovered, ported from `packages/flutter/lib/src/material/tooltip.dart`. The
/// message is never shown: nothing here presses long or hovers.
class Tooltip extends Widget {
  final String? message;
  final Widget? child;
  const Tooltip({this.message, this.child});
}

/// An `Opacity` that animates when its `opacity` changes, ported from
/// `packages/flutter/lib/src/widgets/implicit_animations.dart`. It is drawn at `opacity` at once.
class AnimatedOpacity extends Widget {
  final double opacity;
  final Duration duration;
  final Widget? child;
  const AnimatedOpacity({required this.opacity, required this.duration, this.child});
}

/// Scales and places its child within itself by `fit`, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class FittedBox extends Widget {
  final BoxFit fit;
  final Alignment alignment;
  final Widget? child;
  const FittedBox({this.fit = BoxFit.contain, this.alignment = Alignment.center, this.child});
}

/// Lets its child be the size it wants, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class UnconstrainedBox extends Widget {
  final Alignment alignment;
  final Widget? child;
  const UnconstrainedBox({this.alignment = Alignment.center, this.child});
}

/// A grid of tiles, ported from `packages/flutter/lib/src/widgets/scroll_view.dart`. Only `GridView.count` is here.
class GridView extends Widget {
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final List<Widget> children;
  final bool shrinkWrap;
  const GridView._({required this.crossAxisCount, this.mainAxisSpacing = 0.0, this.crossAxisSpacing = 0.0, this.childAspectRatio = 1.0, this.children = const [], this.shrinkWrap = false});
  /// Creates a grid with `crossAxisCount` tiles across it; `shrinkWrap` makes it only as tall as its tiles.
  factory GridView.count({required int crossAxisCount, double mainAxisSpacing = 0.0, double crossAxisSpacing = 0.0, double childAspectRatio = 1.0, List<Widget> children = const [], bool shrinkWrap = false}) =>
      GridView._(crossAxisCount: crossAxisCount, mainAxisSpacing: mainAxisSpacing, crossAxisSpacing: crossAxisSpacing, childAspectRatio: childAspectRatio, children: children, shrinkWrap: shrinkWrap);
}

/// Is invisible during hit testing, ported from `packages/flutter/lib/src/widgets/basic.dart`: while `ignoring`, a
/// pointer passes through it and its child to whatever lies behind.
class IgnorePointer extends Widget {
  final bool ignoring;
  final Widget? child;
  const IgnorePointer({this.ignoring = true, this.child});
}

/// Absorbs pointers during hit testing, ported from `packages/flutter/lib/src/widgets/basic.dart`: while `absorbing`,
/// it takes the pointer itself, so neither its child nor anything behind it is tapped.
class AbsorbPointer extends Widget {
  final bool absorbing;
  final Widget? child;
  const AbsorbPointer({this.absorbing = true, this.child});
}

/// Whether to show or hide a child, ported from `packages/flutter/lib/src/widgets/visibility.dart`: when not `visible`,
/// `replacement` is laid out in the child's place.
class Visibility extends Widget {
  final Widget child;
  final Widget replacement;
  final bool visible;
  const Visibility({required this.child, this.replacement = const SizedBox(width: 0.0, height: 0.0), this.visible = true});
}

/// Sizes its child to a ratio of width to height, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class AspectRatio extends Widget {
  final double aspectRatio;
  final Widget? child;
  const AspectRatio({required this.aspectRatio, this.child});
}

/// Limits its size only where it is unconstrained, ported from `packages/flutter/lib/src/widgets/basic.dart`.
class LimitedBox extends Widget {
  final double maxWidth;
  final double maxHeight;
  final Widget? child;
  const LimitedBox({this.maxWidth = double.infinity, this.maxHeight = double.infinity, this.child});
}

/// How `Wrap` places the children of a run, and its runs, along their axis.
enum WrapAlignment {
  start,
  end,
  center,
  spaceBetween,
  spaceAround,
  spaceEvenly,
}

/// How `Wrap` places the children of a run across it.
enum WrapCrossAlignment {
  start,
  end,
  center,
}

/// Displays its children in runs, starting a new one when a child does not fit, ported from
/// `packages/flutter/lib/src/widgets/basic.dart`.
class Wrap extends Widget {
  final Axis direction;
  final WrapAlignment alignment;
  final double spacing;
  final WrapAlignment runAlignment;
  final double runSpacing;
  final WrapCrossAlignment crossAxisAlignment;
  final TextDirection? textDirection;
  final List<Widget> children;
  const Wrap({
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.start,
    this.spacing = 0.0,
    this.runAlignment = WrapAlignment.start,
    this.runSpacing = 0.0,
    this.crossAxisAlignment = WrapCrossAlignment.start,
    this.textDirection,
    this.children = const [],
  });
}

/// Lays out a child as if visible while hiding it when `offstage` is true.
class Offstage extends Widget {
  final bool offstage;
  final Widget? child;
  const Offstage({this.offstage = true, this.child});
}

/// Displays a single child from a list of children by `index`.
class IndexedStack extends Widget {
  final int? index;
  final List<Widget> children;
  const IndexedStack({this.index = 0, this.children = const <Widget>[]});
}

/// Construct a `Material` widget from `rendering.dart` without colliding with
/// the `flutter::Material` module name inside `namespace=flutter`.
Widget makeMaterial(
  int? color,
  int? shadowColor,
  int? surfaceTintColor,
  double elevation,
  ShapeBorder? shape,
  Clip clipBehavior,
  Widget? child,
) {
  return Material(
    color: color,
    shadowColor: shadowColor,
    surfaceTintColor: surfaceTintColor,
    elevation: elevation,
    shape: shape,
    clipBehavior: clipBehavior,
    child: child,
  );
}

/// Extracted fields of a `Material` widget for `rendering.dart` (avoids
/// `flutter::Material` module name collision inside `namespace=flutter`).
class MaterialProps {
  final int? color;
  final double elevation;
  final Widget? child;
  const MaterialProps(this.color, this.elevation, this.child);
}

/// Unwrap a `Material` widget variant into `MaterialProps`.
MaterialProps? unwrapMaterial(Widget widget) {
  return switch (widget) {
    Material(
      type: _,
      color: final c,
      shadowColor: _,
      surfaceTintColor: _,
      elevation: final e,
      textStyle: _,
      borderRadius: _,
      shape: _,
      borderOnForeground: _,
      clipBehavior: _,
      animationDuration: _,
      child: final ch,
    ) =>
      MaterialProps(color: c, elevation: e, child: ch),
    _ => null,
  };
}

/// Mixin providing a single Ticker for `State`, ported from
/// `packages/flutter/lib/src/widgets/ticker_provider.dart`.
abstract class SingleTickerProviderStateMixin {
  const SingleTickerProviderStateMixin();
}

/// Coordinates tab selection between a `TabBar` and a `TabBarView`, ported from
/// `packages/flutter/lib/src/material/tab_controller.dart`.
class TabController extends ChangeNotifier {
  final int length;
  int _index;
  int _previousIndex;

  /// The ticker provider that drives tab animations.
  final Object vsync;

  TabController({int initialIndex = 0, required this.length, required this.vsync})
    : _index = initialIndex,
      _previousIndex = initialIndex;

  /// The index of the currently selected tab.
  int get index => _index;
  set index(int value) {
    _changeIndex(value);
  }

  /// The index of the previously selected tab.
  int get previousIndex => _previousIndex;

  void _changeIndex(int value) {
    assert(value >= 0 && (value < length || length == 0));
    if (value == _index || length < 2) {
      return;
    }
    _previousIndex = index;
    _index = value;
    notifyListeners();
  }
}
