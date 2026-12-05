import 'package:classipod/core/constants/assets.dart';
import 'package:classipod/core/extensions/build_context_extensions.dart';
import 'package:classipod/core/extensions/go_router_extensions.dart';
import 'package:classipod/core/navigation/routes.dart';
import 'package:classipod/core/providers/filtered_audio_files_provider.dart';
import 'package:classipod/core/theme/ipod_typography.dart';
import 'package:classipod/features/device/models/device_action.dart';
import 'package:classipod/features/device/services/device_buttons_service_provider.dart';
import 'package:classipod/features/music/album/providers/album_details_provider.dart';
import 'package:classipod/features/music/artists/providers/artist_names_provider.dart';
import 'package:classipod/features/settings/widgets/about_list_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(deviceButtonsServiceProvider, (prevState, newState) {
      if (newState == null ||
          context.router.locationNamed != Routes.about.name) {
        return;
      } else if (newState == DeviceAction.menu) {
        context.pop();
      }
    });

    final rows = <(String, String)>[
      (
        context.localization.songsScreenTitle,
        "${ref.read(filteredAudioFilesProvider).requireValue.length}",
      ),
      (
        context.localization.artistsScreenTitle,
        "${ref.read(artistNamesProvider).length}",
      ),
      (
        context.localization.albumsScreenTitle,
        "${ref.read(albumDetailsProvider).length}",
      ),
      ("Based on Classipod", "2.1.0"),
      (context.localization.madeWithLoveTitle, "Aditya"),
      ("Fork by", "Correntable"),
    ];

    return CupertinoPageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Image.asset(Assets.appIcon, width: 48, height: 48),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CorrentPod',
                      style: IpodTypography.title.copyWith(
                        fontSize: 20,
                        color: context.appPrimaryTextColor,
                      ),
                    ),
                    Text(
                      'Version 0.0.2',
                      style: IpodTypography.description.copyWith(
                        color: context.appSecondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1,
            child: ColoredBox(color: context.appOutlineColor),
          ),
          for (var i = 0; i < rows.length; i++)
            AboutListTile(
              titleText: rows[i].$1,
              valueText: rows[i].$2,
              isShaded: i.isOdd,
            ),
        ],
      ),
    );
  }
}
