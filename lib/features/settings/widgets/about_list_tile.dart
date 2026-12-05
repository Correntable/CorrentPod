import 'package:classipod/core/constants/app_palette.dart';
import 'package:classipod/core/extensions/build_context_extensions.dart';
import 'package:classipod/core/theme/ipod_typography.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class AboutListTile extends StatelessWidget {
  final String titleText;
  final String valueText;

  /// Draws the row on the tinted background, so that rows can alternate.
  final bool isShaded;

  const AboutListTile({
    super.key,
    required this.titleText,
    required this.valueText,
    this.isShaded = false,
  });

  static const CupertinoDynamicColor _shadedColor =
      CupertinoDynamicColor.withBrightness(
        color: Color(0xFFEEF3F8),
        darkColor: AppPalette.darkSurface,
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      width: double.infinity,
      child: ColoredBox(
        color: isShaded
            ? _shadedColor.resolveFrom(context)
            : context.appBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  titleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IpodTypography.body.copyWith(
                    color: context.appPrimaryTextColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                valueText,
                maxLines: 1,
                style: IpodTypography.menu.copyWith(
                  color: context.appPrimaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
