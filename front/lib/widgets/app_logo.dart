import 'package:material_ui/material_ui.dart';

class AppLogo extends StatefulWidget {
  final double logoSize;
  final double fontSize;
  final bool vertical;
  final bool showTagline;

  const AppLogo({
    super.key,
    this.logoSize = 42,
    this.fontSize = 26,
    this.vertical = false,
    this.showTagline = false,
  });

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> {
  static const AssetImage logoImage =
      AssetImage('assets/images/app_logo.png');

  static Future<Color>? _cachedColor;

  Color brandColor = const Color(0xFF142D4F);

  @override
  void initState() {
    super.initState();
    loadBrandColor();
  }

  Future<void> loadBrandColor() async {
    try {
      _cachedColor ??= ColorScheme.fromImageProvider(
        provider: logoImage,
        brightness: Brightness.light,
      ).then((scheme) => scheme.primary);

      final color = await _cachedColor!;

      if (!mounted) return;

      setState(() {
        brandColor = color;
      });
    } catch (e) {
      debugPrint('Logo color error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/images/app_logo.png',

      width: widget.logoSize,
      height: widget.logoSize,

      fit: BoxFit.contain,

      filterQuality: FilterQuality.high,

      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.directions_bus_rounded,
          size: widget.logoSize,
          color: brandColor,
        );
      },
    );

    final name = Text(
      'SahaYatri',

      maxLines: 1,

      style: TextStyle(
        fontSize: widget.fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: brandColor,
      ),
    );

    if (widget.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          logo,

          const SizedBox(height: 18),

          name,

          if (widget.showTagline) ...[
            const SizedBox(height: 12),

            const Text(
              'Taking the guesswork out of travel.',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        logo,

        const SizedBox(width: 8),

        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: name,
          ),
        ),
      ],
    );
  }
}