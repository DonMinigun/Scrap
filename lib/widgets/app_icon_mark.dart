import 'package:material_ui/material_ui.dart';
import 'package:mornye/models/app_icon_variant.dart';

/// The app's icon as a small rounded tile showing Scrap's logo image.
class AppIconMark extends StatelessWidget {
  const AppIconMark({super.key, required this.icon, this.size = 32});

  final AppIconVariant icon;
  final double size;

  /// The tile's corner radius at [size], as the launcher icon has it.
  static double cornerRadius(double size) => size * 20 / 64;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(cornerRadius(size)),
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    ),
  );
}
