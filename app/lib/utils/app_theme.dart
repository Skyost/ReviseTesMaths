import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:revise_tes_maths/utils/platform.dart';

/// The colors of the logo and of the website, and the way they are combined in each brightness.
class AppPalette {
  /// The ink of the outlines and of the text on a light background.
  static const Color ink = Color(0xFF17191F);

  /// The cream paper behind every light screen.
  static const Color paper = Color(0xFFFFFCF4);

  /// The yellow of the main actions and of the highlights.
  static const Color sun = Color(0xFFFFDA47);

  /// The coral of the logo.
  static const Color coral = Color(0xFFFF5947);

  /// The aqua of the halftone dots.
  static const Color aqua = Color(0xFF62DCD0);

  /// The lilac of the secondary accents.
  static const Color lilac = Color(0xFFC3B4FC);

  /// Whether the palette is used on a dark background.
  final bool dark;

  /// The outlines.
  final Color line;

  /// The offset shadows.
  final Color shade;

  /// A raised surface, such as a key of the math keyboard.
  final Color raised;

  /// The text and icons of a correct answer.
  final Color right;

  /// The background of a correct answer.
  final Color rightBackground;

  /// The text and icons of a wrong answer.
  final Color wrong;

  /// The background of a wrong answer.
  final Color wrongBackground;

  /// The red margin of a school notebook.
  final Color margin;

  /// The lines of squared paper.
  final Color grid;

  /// The light palette.
  static const AppPalette light = AppPalette._(
    dark: false,
    line: ink,
    shade: ink,
    raised: Color(0xFFF6F0DF),
    right: Color(0xFF15563E),
    rightBackground: Color(0xFFC3F5D6),
    wrong: Color(0xFF98211B),
    wrongBackground: Color(0xFFFFD8CF),
    margin: Color(0xFFE8553F),
    grid: Color(0x22215E70),
  );

  /// The dark palette, where the ink becomes chalk.
  static const AppPalette darkPalette = AppPalette._(
    dark: true,
    line: Color(0xFFD8D2C3),
    shade: Color(0x4DD8D2C3),
    raised: Color(0xFF2C3039),
    right: Color(0xFF8EE6B3),
    rightBackground: Color(0xFF173D2C),
    wrong: Color(0xFFFFB4A6),
    wrongBackground: Color(0xFF4A1F19),
    margin: Color(0xFFFF7B66),
    grid: Color(0x12FFFFFF),
  );

  const AppPalette._({
    required this.dark,
    required this.line,
    required this.shade,
    required this.raised,
    required this.right,
    required this.rightBackground,
    required this.wrong,
    required this.wrongBackground,
    required this.margin,
    required this.grid,
  });

  /// Returns the palette matching the current theme.
  static AppPalette of(BuildContext context) => context.theme.colors.brightness == Brightness.dark ? darkPalette : light;

  /// The outline of cards, buttons and fields.
  BorderSide get side => BorderSide(color: line, width: 2);

  /// A hard shadow, offset by [offset] pixels to the bottom right.
  List<BoxShadow> shadow([double offset = 3]) => [BoxShadow(color: shade, offset: Offset(offset, offset))];
}

/// The font used for titles and scores.
const String kDisplayFontFamily = 'LuckiestGuy';

/// The font used for handwritten notes.
const String kHandwritingFontFamily = 'Caveat';

/// The text font. Glyphs missing from its Latin subset come from Inter.
const String kTextFontFamily = 'Nunito';

/// The application themes.
final appThemes = (
  light: buildAppTheme(Brightness.light),
  dark: buildAppTheme(Brightness.dark),
);

/// Builds the theme of a [brightness], for touch screens unless [touch] is `false`.
/// The [fontFamilyFallback] completes the text font.
FThemeData buildAppTheme(Brightness brightness, {bool? touch, List<String> fontFamilyFallback = const []}) {
  touch ??= !currentPlatform.isDesktop;
  bool dark = brightness == Brightness.dark;
  AppPalette palette = dark ? AppPalette.darkPalette : AppPalette.light;
  FColors colors = dark
      ? FColors.neutralDark.copyWith(
          background: const Color(0xFF16181D),
          foreground: AppPalette.paper,
          card: const Color(0xFF22252D),
          primary: AppPalette.paper,
          primaryForeground: AppPalette.ink,
          secondary: palette.raised,
          secondaryForeground: AppPalette.paper,
          muted: palette.raised,
          mutedForeground: const Color(0xFFB9B4A8),
          destructive: palette.wrong,
          destructiveForeground: AppPalette.ink,
          error: palette.wrong,
          errorForeground: AppPalette.ink,
          border: palette.line,
        )
      : FColors.neutralLight.copyWith(
          background: AppPalette.paper,
          foreground: AppPalette.ink,
          card: const Color(0xFFFFFFFF),
          primary: AppPalette.ink,
          primaryForeground: AppPalette.paper,
          secondary: palette.raised,
          secondaryForeground: AppPalette.ink,
          muted: palette.raised,
          mutedForeground: const Color(0xFF55555E),
          destructive: const Color(0xFFB42A1F),
          error: const Color(0xFFB42A1F),
          border: palette.line,
        );
  FTypeface typeface = FTypeface.inherit(
    colors: colors,
    touch: touch,
    fontFamily: kTextFontFamily,
    fontFamilyFallback: [...fontFamilyFallback, FTypeface.defaultFontFamily],
  );
  FTypography typography = FTypography(display: typeface, body: typeface);
  FStyle base = FStyle.inherit(colors: colors, typography: typography, touch: touch);
  FStyle style = FStyle(
    formFieldStyle: FFormFieldStyle.inherit(colors: colors, typography: typography, touch: touch),
    focusedOutlineStyle: FFocusedOutlineStyle(color: AppPalette.sun, borderRadius: base.borderRadius.md, width: 3),
    sizes: base.sizes,
    iconStyle: base.iconStyle,
    tappableStyle: base.tappableStyle,
    borderWidth: 2,
    shadow: palette.shadow(),
    pagePadding: base.pagePadding,
  );
  return FThemeData(
    touch: touch,
    colors: colors,
    typography: typography,
    style: style,
    buttonStyles: _buttonStyles(colors, typography, style, palette, touch),
    headerStyles: _headerStyles(colors, typography, style, touch),
    switchStyle: _switchStyle(colors, style),
  ).copyWith(
    cardStyle: .delta(decoration: .shapeDelta(shadows: palette.shadow())),
    tileGroupStyle: .delta(
      decoration: .shapeDelta(shadows: palette.shadow()),
      dividerColor: .delta([.all(colors.foreground.withValues(alpha: 0.14))]),
      dividerWidth: 1.5,
      // Section titles use the font of the logo, which has a single weight.
      labelTextStyle: .delta([.all(const .delta(fontFamily: kDisplayFontFamily, fontWeight: FontWeight.w400, fontSize: 19, letterSpacing: 0.5, height: 1.3))]),
      labelPadding: const .value(EdgeInsets.only(bottom: 8)),
    ),
  );
}

/// Switches turn yellow when they are on, like the main buttons.
FSwitchStyle _switchStyle(FColors colors, FStyle style) {
  FLabelStyles labels = FLabelStyles.inherit(style: style);
  return FSwitchStyle(
    focusColor: AppPalette.sun,
    // Turned off, the track stays visible on cards in both themes.
    trackColor: FVariants(
      colors.mutedForeground.withValues(alpha: 0.4),
      variants: {
        [.disabled]: colors.disable(colors.mutedForeground.withValues(alpha: 0.4)),
        //
        [.selected]: AppPalette.sun,
        [.selected.and(.disabled)]: colors.disable(AppPalette.sun),
      },
    ),
    thumbColor: FVariants(
      colors.card,
      variants: {
        [.selected]: AppPalette.ink,
      },
    ),
    leadingLabelStyle: labels.horizontalLeadingStyle,
    trailingLabelStyle: labels.horizontalTrailingStyle,
  );
}

/// The root header shows the app name in the font of the logo. Nested headers stay in the text font.
FHeaderStyles _headerStyles(FColors colors, FTypography typography, FStyle style, bool touch) {
  BoxConstraints constraints = BoxConstraints(minHeight: touch ? 62 : 54);
  FHeaderStyle root = FHeaderStyle(
    systemOverlayStyle: colors.systemOverlayStyle,
    titleTextStyle: TextStyle(
      fontFamily: kDisplayFontFamily,
      fontSize: 26,
      height: 1.2,
      letterSpacing: 0.5,
      color: colors.foreground,
    ),
    actionStyle: .inherit(colors: colors, style: style, size: typography.display.xl2.fontSize ?? 30, padding: const .all(7)),
    padding: style.pagePadding.copyWith(bottom: 10),
    constraints: constraints,
  );
  return FHeaderStyles(
    FVariants(
      root,
      variants: {
        [.root]: root,
        [.nested]: FHeaderStyle(
          systemOverlayStyle: colors.systemOverlayStyle,
          titleTextStyle: typography.display.xl.copyWith(color: colors.foreground, fontWeight: .w900, height: 1),
          actionStyle: .inherit(colors: colors, style: style, size: typography.display.xl.fontSize ?? 22, padding: .all(touch ? 11 : 8)),
          padding: style.pagePadding.copyWith(bottom: 10),
          constraints: constraints,
        ),
      },
    ),
  );
}

/// Buttons are outlined in ink and cast a hard shadow, which shrinks when they are pressed.
/// The main action is yellow, like on the website.
FButtonStyles _buttonStyles(FColors colors, FTypography typography, FStyle style, AppPalette palette, bool touch) {
  FButtonSizeStyles variant({
    required Color color,
    required Color foreground,
    Color? selected,
    bool outlined = true,
  }) {
    FVariants<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta> decoration(BorderRadiusGeometry radius) => .from(
      ShapeDecoration(
        shape: RoundedRectangleBorder(side: outlined ? palette.side : BorderSide.none, borderRadius: radius),
        color: color,
        shadows: outlined ? palette.shadow() : null,
      ),
      variants: {
        [.hovered]: .shapeDelta(shadows: outlined ? palette.shadow(4) : null, color: outlined ? null : colors.secondary),
        [.pressed]: .shapeDelta(shadows: outlined ? palette.shadow(1) : null, color: outlined ? null : colors.secondary),
        //
        [.disabled]: .shapeDelta(color: outlined ? colors.muted : null, shadows: const []),
        //
        [.selected]: .shapeDelta(color: selected ?? AppPalette.sun, shadows: outlined ? palette.shadow(1) : null),
        [.selected.and(.disabled)]: .shapeDelta(color: colors.disable(selected ?? AppPalette.sun), shadows: const []),
      },
    );
    FButtonStyle size({
      required BorderRadiusGeometry radius,
      required TextStyle textStyle,
      required double minHeight,
      required EdgeInsetsGeometry padding,
      required double iconSize,
      required EdgeInsetsGeometry iconPadding,
    }) {
      // On the muted fill of disabled buttons, the foreground of the yellow button would be unreadable in the dark theme.
      Color disabled = colors.mutedForeground.withValues(alpha: 0.7);
      return FButtonStyle(
        decoration: decoration(radius),
        focusedOutlineStyle: style.focusedOutlineStyle,
        tappableStyle: style.tappableStyle,
        contentStyle: FButtonContentStyle(
          textStyle: .from(
            textStyle.copyWith(color: foreground, fontWeight: .w800, height: 1),
            variants: {
              [.disabled]: .delta(color: disabled),
              [.selected]: const .delta(color: AppPalette.ink),
            },
          ),
          iconStyle: .from(
            IconThemeData(color: foreground, size: textStyle.fontSize),
            variants: {
              [.disabled]: .delta(color: disabled),
              [.selected]: const .delta(color: AppPalette.ink),
            },
          ),
          circularProgressStyle: .from(
            FCircularProgressStyle(
              iconStyle: IconThemeData(color: foreground, size: textStyle.fontSize),
            ),
            variants: {
              [.disabled]: .delta(iconStyle: .delta(color: disabled)),
            },
          ),
          padding: padding,
          spacing: 8,
          constraints: BoxConstraints(minWidth: minHeight, minHeight: minHeight),
        ),
        iconContentStyle: FButtonIconContentStyle(
          iconStyle: .from(
            IconThemeData(color: foreground, size: iconSize),
            variants: {
              [.disabled]: .delta(color: disabled),
            },
          ),
          padding: iconPadding,
          constraints: BoxConstraints(minWidth: minHeight, minHeight: minHeight),
        ),
      );
    }

    BorderRadiusGeometry radius = BorderRadius.circular(14);
    FButtonStyle md = size(
      radius: radius,
      textStyle: touch ? typography.body.md : typography.body.sm,
      minHeight: touch ? 50 : 42,
      padding: const .symmetric(horizontal: 18, vertical: 14),
      iconSize: typography.body.lg.fontSize ?? 20,
      iconPadding: const .all(12),
    );
    return FButtonSizeStyles(
      FVariants(
        md,
        variants: {
          [.xs]: size(
            radius: BorderRadius.circular(10),
            textStyle: typography.body.xs,
            minHeight: 32,
            padding: const .symmetric(horizontal: 10, vertical: 8),
            iconSize: typography.body.sm.fontSize ?? 16,
            iconPadding: const .all(7),
          ),
          [.sm]: size(
            radius: BorderRadius.circular(12),
            textStyle: typography.body.sm,
            minHeight: 40,
            padding: const .symmetric(horizontal: 14, vertical: 11),
            iconSize: typography.body.md.fontSize ?? 18,
            iconPadding: const .all(10),
          ),
          [.md]: md,
          [.lg]: size(
            radius: radius,
            textStyle: typography.body.lg,
            minHeight: 56,
            padding: const .symmetric(horizontal: 20, vertical: 16),
            iconSize: typography.body.lg.fontSize ?? 20,
            iconPadding: const .all(14),
          ),
        },
      ),
    );
  }

  FButtonSizeStyles primary = variant(color: AppPalette.sun, foreground: AppPalette.ink, selected: const Color(0xFFFFC61A));
  FButtonSizeStyles outline = variant(color: colors.card, foreground: colors.foreground);
  return FButtonStyles(
    FVariants(
      primary,
      variants: {
        [.primary]: primary,
        [.secondary]: outline,
        [.outline]: outline,
        [.destructive]: variant(color: palette.wrongBackground, foreground: palette.wrong),
        [.ghost]: variant(color: const Color(0x00000000), foreground: colors.foreground, outlined: false),
      },
    ),
  );
}

/// Gives access to the palette of the current theme.
extension AppPaletteContext on BuildContext {
  /// The palette matching the current theme.
  AppPalette get palette => AppPalette.of(this);
}
