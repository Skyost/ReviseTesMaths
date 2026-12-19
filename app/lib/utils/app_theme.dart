import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show ThemeExtension;
import 'package:revise_tes_maths/constants.dart';
import 'package:revise_tes_maths/model/settings/settings.dart';
import 'package:revise_tes_maths/utils/platform.dart';

/// Colors and surfaces shared by the interface styles.
class AppPalette extends ThemeExtension<AppPalette> {
  /// The ink of the outlines and of the text on a light background.
  static const Color ink = Color(0xFF17191F);

  /// The cream paper behind every light screen.
  static const Color paper = Color(0xFFFFFCF4);

  /// The yellow of the main actions and of the highlights.
  static const Color sun = Color(0xFFFFDA47);

  /// The aqua of the halftone dots.
  static const Color aqua = Color(0xFF62DCD0);

  /// The interface style.
  final InterfaceStyle style;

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

  /// The grade's original ink, shared with the grade picker. Only used by the modern style.
  final Color? gradeColor;

  /// Whether the surfaces are colored by the current grade.
  bool get modern => style == .modern;

  /// Whether the screens are decorated like a comic, with thick outlines and solid shadows.
  bool get neoBrutalism => style == .neoBrutalism;

  /// Whether the standard Forui widgets are used.
  bool get original => style == .original;

  /// The compiled illustration for the current interface style.
  String illustration(String name) => 'assets/images/${neoBrutalism ? 'neo-brutalism' : style.name}/$name.svg';

  /// Large fills stay close to the artwork. Small text uses FColors.primary.
  final Color action;

  /// The text and icon color used on an [action] background.
  final Color onAction;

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

  /// The light palette of the original style.
  static const AppPalette originalLight = AppPalette._(
    style: .original,
    dark: false,
    action: Color(0xFF18181B),
    onAction: Color(0xFFFAFAFA),
    line: Color(0xFFE4E4E7),
    shade: Color(0x00000000),
    raised: Color(0xFFF4F4F5),
    right: Color(0xFF00796B),
    rightBackground: Color(0xFFE6F4F1),
    wrong: Color(0xFFC81E1E),
    wrongBackground: Color(0xFFFDE8E8),
    margin: Color(0xFFC81E1E),
    grid: Color(0x00000000),
  );

  /// The dark palette of the original style.
  static const AppPalette originalDark = AppPalette._(
    style: .original,
    dark: true,
    action: Color(0xFFFAFAFA),
    onAction: Color(0xFF18181B),
    line: Color(0xFF27272A),
    shade: Color(0x00000000),
    raised: Color(0xFF27272A),
    right: Color(0xFF4DB6AC),
    rightBackground: Color(0xFF12302D),
    wrong: Color(0xFFF98080),
    wrongBackground: Color(0xFF451A1A),
    margin: Color(0xFFF98080),
    grid: Color(0x00000000),
  );

  const AppPalette._({
    this.style = .neoBrutalism,
    this.gradeColor,
    this.action = sun,
    this.onAction = ink,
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

  /// Returns the palette of a [style]. The [gradeColor] is the accent of the modern style.
  factory AppPalette.of(InterfaceStyle style, Brightness brightness, {Color gradeColor = sun}) {
    final dark = brightness == Brightness.dark;
    final AppPalette base = dark ? darkPalette : light;
    return switch (style) {
      .neoBrutalism => base,
      .modern => base.forGrade(gradeColor),
      .original => dark ? originalDark : originalLight,
    };
  }

  @override
  AppPalette copyWith() => this;

  /// Builds the palette of the modern style, accented with [color].
  AppPalette forGrade(Color color) {
    final bool lightText = color.computeLuminance() < 0.25;
    final Color foreground = lightText ? const Color(0xFFFFFFFF) : ink;
    return AppPalette._(
      style: .modern,
      dark: dark,
      gradeColor: color,
      action: contrastingInk(color, foreground),
      onAction: foreground,
      line: dark ? const Color(0xFF303C53) : const Color(0xFFDFE5EF),
      shade: dark ? const Color(0x26000000) : const Color(0x0D162039),
      raised: dark ? const Color(0xFF232F45) : const Color(0xFFEDF1F8),
      right: dark ? const Color(0xFF65DEC1) : const Color(0xFF00725B),
      rightBackground: dark ? const Color(0xFF133C39) : const Color(0xFFE5F3EF),
      wrong: dark ? const Color(0xFFFFA1AE) : const Color(0xFFB91C38),
      wrongBackground: dark ? const Color(0xFF462532) : const Color(0xFFFAE9EC),
      margin: margin,
      grid: grid,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) => t < 0.5 || other == null ? this : other;

  /// The app surfaces, text and semantic actions in Forui's color system.
  FColors get colors {
    final FColors neutral = dark ? FColors.neutralDark : FColors.neutralLight;
    final Color error = dark ? wrong : const Color(0xFFB42A1F);
    final FColors base = neutral.copyWith(
      muted: raised,
      border: line,
      destructive: error,
      destructiveForeground: dark ? ink : neutral.destructiveForeground,
      error: error,
      errorForeground: dark ? ink : neutral.errorForeground,
    );
    if (original) {
      return base.copyWith(
        background: dark ? const Color(0xFF09090B) : const Color(0xFFFFFFFF),
        foreground: dark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B),
        card: dark ? const Color(0xFF09090B) : const Color(0xFFFFFFFF),
        primary: action,
        primaryForeground: onAction,
        secondary: raised,
        secondaryForeground: action,
        mutedForeground: dark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A),
      );
    }
    if (neoBrutalism) {
      final Color foreground = dark ? paper : ink;
      return base.copyWith(
        background: dark ? const Color(0xFF16181D) : paper,
        foreground: foreground,
        card: dark ? const Color(0xFF22252D) : const Color(0xFFFFFFFF),
        primary: foreground,
        primaryForeground: dark ? ink : paper,
        secondary: raised,
        secondaryForeground: foreground,
        mutedForeground: dark ? const Color(0xFFB9B4A8) : const Color(0xFF55555E),
      );
    }
    final background = dark ? const Color(0xFF101521) : const Color(0xFFF6F8FC);
    final Color color = gradeColor!;
    final Color tint = Color.lerp(background, color, dark ? 0.16 : 0.11)!;
    final Color accent = contrastingInk(color, tint);
    return base.copyWith(
      background: background,
      foreground: dark ? const Color(0xFFF0F4FF) : const Color(0xFF162039),
      card: dark ? const Color(0xFF1A2233) : const Color(0xFFFFFFFF),
      primary: accent,
      primaryForeground: background,
      secondary: tint,
      secondaryForeground: accent,
      mutedForeground: dark ? const Color(0xFFABB9D1) : const Color(0xFF576581),
    );
  }

  /// The text and icons of a chapter to revise. Only the modern style has a color of its own for it.
  Color get due => switch ((modern, dark)) {
    (false, _) => wrong,
    (true, false) => const Color(0xFF904300),
    (true, true) => const Color(0xFFFFC67C),
  };

  /// The background of a chapter to revise.
  Color get dueBackground => switch ((modern, dark)) {
    (false, _) => wrongBackground,
    (true, false) => const Color(0xFFFFF1DF),
    (true, true) => const Color(0xFF422F20),
  };

  /// The weight of names and scores.
  FontWeight get strong => original ? FontWeight.w600 : FontWeight.w900;

  /// The outline shared by cards, tiles and badges.
  BorderSide get side => BorderSide(color: line, width: neoBrutalism ? 2 : 1);

  /// The shadow cast by a raised surface, with [offset] in logical pixels.
  List<BoxShadow> shadow([double offset = 3]) => [
    BoxShadow(color: shade, offset: Offset(neoBrutalism ? offset : 0, offset), blurRadius: neoBrutalism ? 0 : offset * 2),
  ];
}

/// Shift only as far as necessary for a contrast ratio of at least 4.5:1.
Color contrastingInk(Color color, Color surface) {
  final double background = surface.computeLuminance() + 0.05;
  final target = background < 0.23 ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  for (int step = 0; step < 20; step++) {
    final Color candidate = Color.lerp(color, target, step / 20)!;
    final double luminance = candidate.computeLuminance() + 0.05;
    if (luminance / background >= 4.5 || background / luminance >= 4.5) {
      return candidate;
    }
  }
  return target;
}

/// The font used for titles and scores.
const String kDisplayFontFamily = 'LuckiestGuy';

/// The font used for handwritten notes.
const String kHandwritingFontFamily = 'Caveat';

/// The text font. Glyphs missing from its Latin subset come from Inter.
const String kTextFontFamily = 'Nunito';

/// The themes of the neo-brutalism style.
final ({FThemeData dark, FThemeData light}) appThemes = (
  light: buildAppTheme(Brightness.light),
  dark: buildAppTheme(Brightness.dark),
);

/// Builds the theme of a [style], for touch screens unless [touch] is `false`.
/// The [gradeColor] is the accent of the modern style. The [fontFamilyFallback] completes the text font.
FThemeData buildAppTheme(
  Brightness brightness, {
  InterfaceStyle style = .neoBrutalism,
  Color gradeColor = AppPalette.sun,
  bool? touch,
  List<String> fontFamilyFallback = const [],
}) {
  touch ??= !currentPlatform.isDesktop;
  final palette = AppPalette.of(style, brightness, gradeColor: gradeColor);
  final FColors colors = palette.colors;
  final FTypeface typeface = FTypeface.inherit(
    colors: colors,
    touch: touch,
    fontFamily: palette.neoBrutalism ? kTextFontFamily : FTypeface.defaultFontFamily,
    fontFamilyFallback: [...fontFamilyFallback, if (palette.neoBrutalism) FTypeface.defaultFontFamily],
  );
  final FTypography typography = FTypography(display: typeface, body: typeface);
  final FThemeData theme = palette.original ? FThemeData(extensions: [palette], touch: touch, colors: colors, typography: typography) : _customTheme(palette, colors, typography, touch);
  return theme.copyWith(
    tileGroupStyle: .delta(
      // Subtitles may take several lines.
      tileStyles: .delta([
        .all(.delta(contentStyle: .delta(subtitleTextStyle: .delta([.all(const .delta(height: 1.3))])))),
      ]),
    ),
  );
}

/// The theme of the styles with their own buttons, headers and surfaces.
FThemeData _customTheme(AppPalette palette, FColors colors, FTypography typography, bool touch) {
  final FStyle base = FStyle.inherit(colors: colors, typography: typography, touch: touch);
  final FStyle style = FStyle(
    formFieldStyle: FFormFieldStyle.inherit(colors: colors, typography: typography, touch: touch),
    focusedOutlineStyle: FFocusedOutlineStyle(color: palette.modern ? colors.primary : AppPalette.sun, borderRadius: base.borderRadius.md, width: 3),
    sizes: base.sizes,
    iconStyle: base.iconStyle,
    tappableStyle: base.tappableStyle,
    borderWidth: palette.side.width,
    shadow: palette.shadow(),
    pagePadding: base.pagePadding,
  );
  return FThemeData(
    extensions: [palette],
    touch: touch,
    colors: colors,
    typography: typography,
    style: style,
    buttonStyles: _buttonStyles(colors, typography, style, palette, touch),
    headerStyles: _headerStyles(colors, typography, style, palette, touch),
    switchStyle: _switchStyle(colors, style, palette),
  ).copyWith(
    cardStyle: .delta(decoration: .shapeDelta(shadows: palette.shadow())),
    tileGroupStyle: .delta(
      decoration: .shapeDelta(shadows: palette.shadow()),
      dividerColor: .delta([.all(colors.foreground.withValues(alpha: 0.14))]),
      dividerWidth: palette.modern ? 1 : 1.5,
      // The neo-brutalism title font has a single weight.
      labelTextStyle: .delta([
        .all(
          .delta(
            fontFamily: palette.modern ? FTypeface.defaultFontFamily : kDisplayFontFamily,
            fontWeight: palette.modern ? FontWeight.w800 : FontWeight.w400,
            fontSize: kSectionTitleFontSize,
            letterSpacing: palette.modern ? -0.5 : 0.5,
            height: 1.3,
          ),
        ),
      ]),
      labelPadding: const .value(EdgeInsets.only(bottom: kLabelSpacing)),
    ),
  );
}

FSwitchStyle _switchStyle(FColors colors, FStyle style, AppPalette palette) {
  final Color active = palette.modern ? colors.primary : AppPalette.sun;
  final FLabelStyles labels = FLabelStyles.inherit(style: style);
  return FSwitchStyle(
    focusColor: active,
    // Turned off, the track stays visible on cards in both themes.
    trackColor: FVariants(
      colors.mutedForeground.withValues(alpha: 0.4),
      variants: {
        [.disabled]: colors.disable(colors.mutedForeground.withValues(alpha: 0.4)),
        //
        [.selected]: active,
        [.selected.and(.disabled)]: colors.disable(active),
      },
    ),
    thumbColor: FVariants(
      colors.card,
      variants: {
        [.selected]: palette.modern ? colors.primaryForeground : AppPalette.ink,
      },
    ),
    leadingLabelStyle: labels.horizontalLeadingStyle,
    trailingLabelStyle: labels.horizontalTrailingStyle,
  );
}

/// The root header shows the app name in the font of the logo. Nested headers stay in the text font.
FHeaderStyles _headerStyles(FColors colors, FTypography typography, FStyle style, AppPalette palette, bool touch) {
  final BoxConstraints constraints = BoxConstraints(minHeight: touch ? 62 : 54);
  final FHeaderStyle root = FHeaderStyle(
    systemOverlayStyle: colors.systemOverlayStyle,
    titleTextStyle: palette.modern
        ? typography.display.xl.copyWith(fontSize: 22, fontWeight: .w800, letterSpacing: -0.9)
        : TextStyle(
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

/// Shared button sizes and states for the neo-brutalism and modern styles.
FButtonStyles _buttonStyles(FColors colors, FTypography typography, FStyle style, AppPalette palette, bool touch) {
  FButtonSizeStyles variant({
    required Color color,
    required Color foreground,
    Color? selected,
    bool outlined = true,
  }) {
    // A selected button is filled with the accent, so that it stands out without relying on a subtle tint.
    final Color selectedFill = selected ?? (palette.modern ? palette.action : AppPalette.sun);
    final Color selectedText = palette.modern ? palette.onAction : AppPalette.ink;
    FVariants<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta> decoration(BorderRadiusGeometry radius) => .from(
      ShapeDecoration(
        shape: RoundedRectangleBorder(side: outlined ? palette.side : BorderSide.none, borderRadius: radius),
        color: color,
        shadows: outlined ? palette.shadow() : null,
      ),
      variants: {
        [.hovered]: .shapeDelta(shadows: outlined ? palette.shadow(4) : null, color: outlined ? color : colors.secondary),
        [.pressed]: .shapeDelta(shadows: outlined ? palette.shadow(1) : null, color: outlined ? color : colors.secondary),
        //
        [.disabled]: .shapeDelta(color: outlined ? colors.muted : null, shadows: const []),
        //
        [.selected]: .shapeDelta(color: selectedFill, shadows: outlined ? palette.shadow(1) : null),
        [.selected.and(.disabled)]: .shapeDelta(color: colors.disable(selectedFill), shadows: const []),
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
      final Color disabled = colors.mutedForeground.withValues(alpha: 0.7);
      return FButtonStyle(
        decoration: decoration(radius),
        focusedOutlineStyle: style.focusedOutlineStyle,
        tappableStyle: style.tappableStyle,
        contentStyle: FButtonContentStyle(
          textStyle: .from(
            textStyle.copyWith(color: foreground, fontWeight: .w800, height: 1),
            variants: {
              [.disabled]: .delta(color: disabled),
              [.selected]: .delta(color: selectedText),
            },
          ),
          iconStyle: .from(
            IconThemeData(color: foreground, size: textStyle.fontSize),
            variants: {
              [.disabled]: .delta(color: disabled),
              [.selected]: .delta(color: selectedText),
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

    final BorderRadiusGeometry radius = BorderRadius.circular(kRadius);
    final FButtonStyle md = size(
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
            radius: BorderRadius.circular(kSmallRadius),
            textStyle: typography.body.xs,
            minHeight: 32,
            padding: const .symmetric(horizontal: 10, vertical: 8),
            iconSize: typography.body.sm.fontSize ?? 16,
            iconPadding: const .all(7),
          ),
          [.sm]: size(
            radius: BorderRadius.circular(kRadius - 2),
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

  final FButtonSizeStyles primary = variant(
    color: palette.action,
    foreground: palette.onAction,
    selected: palette.modern ? Color.lerp(palette.action, palette.onAction, 0.2) : const Color(0xFFFFC61A),
  );
  final FButtonSizeStyles outline = variant(color: colors.card, foreground: colors.foreground);
  return FButtonStyles(
    FVariants(
      primary,
      variants: {
        [.primary]: primary,
        [.secondary]: palette.modern ? variant(color: colors.secondary, foreground: colors.secondaryForeground) : outline,
        [.outline]: outline,
        [.destructive]: variant(color: palette.wrongBackground, foreground: palette.wrong),
        [.ghost]: variant(color: const Color(0x00000000), foreground: colors.foreground, outlined: false),
      },
    ),
  );
}

/// Gives access to the palette of the current theme.
extension AppPaletteContext on BuildContext {
  /// Text in a selected button, including math rendered outside DefaultTextStyle.
  Color get selectedButtonText => switch (palette.style) {
    .neoBrutalism => AppPalette.ink,
    .modern => palette.onAction,
    .original => theme.colors.secondaryForeground,
  };

  /// The palette matching the current theme.
  AppPalette get palette => theme.extension<AppPalette>();
}
