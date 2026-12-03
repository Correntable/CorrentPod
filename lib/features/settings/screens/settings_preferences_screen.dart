import 'package:classipod/core/constants/constants.dart';
import 'package:classipod/core/extensions/build_context_extensions.dart';
import 'package:classipod/core/extensions/go_router_extensions.dart';
import 'package:classipod/core/navigation/routes.dart';
import 'package:classipod/features/custom_screen_elements/custom_screen.dart';
import 'package:classipod/features/menu/controller/split_screen_controller.dart';
import 'package:classipod/features/menu/models/split_screen_type.dart';
import 'package:classipod/features/settings/models/settings_group.dart';
import 'package:classipod/features/settings/widgets/settings_list_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// First level of the Settings menu.
enum _SettingsDisplayItems {
  general,
  lookAndSound,
  behaviour,
  donate,
  about;

  String title(BuildContext context) => switch (this) {
    general => SettingsGroup.general.title(context),
    lookAndSound => SettingsGroup.lookAndSound.title(context),
    behaviour => SettingsGroup.behaviour.title(context),
    donate => context.localization.donateSettingTitle,
    about => context.localization.aboutScreenTitle,
  };

  SplitScreenType get preview => switch (this) {
    donate => SplitScreenType.donate,
    general || lookAndSound || behaviour || about => SplitScreenType.settings,
  };
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with CustomScreen {
  @override
  String get routeName => Routes.settings.name;

  @override
  List<_SettingsDisplayItems> get displayItems => _SettingsDisplayItems.values;

  @override
  Future<void> onSelectPressed() =>
      _settingAction(displayItems[selectedDisplayItem]);

  Future<void> _settingAction(_SettingsDisplayItems settingItem) async {
    setState(() => selectedDisplayItem = displayItems.indexOf(settingItem));
    switch (settingItem) {
      case _SettingsDisplayItems.general:
        context.goNamed(Routes.settingsGeneral.name);
      case _SettingsDisplayItems.lookAndSound:
        context.goNamed(Routes.settingsLookAndSound.name);
      case _SettingsDisplayItems.behaviour:
        context.goNamed(Routes.settingsBehaviour.name);
      case _SettingsDisplayItems.donate:
        await launchUrl(
          Uri.parse(Constants.donationLinkUrl),
          mode: LaunchMode.externalApplication,
        );
      case _SettingsDisplayItems.about:
        context.goNamed(Routes.about.name);
    }
  }

  void _changeSplitScreenType() {
    if (!mounted || context.router.locationNamed != routeName) return;
    ref.read(splitScreenControllerProvider.notifier).changeSplitScreenType =
        displayItems[selectedDisplayItem].preview;
  }

  @override
  Widget build(BuildContext context) {
    _changeSplitScreenType();

    return CupertinoPageScaffold(
      child: Column(
        children: [
          Flexible(
            child: CupertinoScrollbar(
              controller: scrollController,
              child: ListView.builder(
                controller: scrollController,
                itemCount: displayItems.length,
                prototypeItem: SettingsListTile(
                  text: '',
                  isSelected: false,
                  onTap: () {},
                ),
                itemBuilder: (context, index) => SettingsListTile(
                  text: displayItems[index].title(context),
                  isSelected: selectedDisplayItem == index,
                  onTap: () async => _settingAction(displayItems[index]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
