import 'package:classipod/core/extensions/build_context_extensions.dart';
import 'package:classipod/core/extensions/go_router_extensions.dart';
import 'package:classipod/core/navigation/routes.dart';
import 'package:classipod/features/custom_screen_elements/custom_screen.dart';
import 'package:classipod/features/menu/controller/split_screen_controller.dart';
import 'package:classipod/features/menu/models/split_screen_type.dart';
import 'package:classipod/features/settings/controller/settings_preferences_controller.dart';
import 'package:classipod/features/settings/controller/shuffle_algorithm_controller.dart';
import 'package:classipod/features/settings/models/settings_group.dart';
import 'package:classipod/features/settings/models/settings_preferences_model.dart';
import 'package:classipod/features/settings/widgets/settings_list_tile.dart';
import 'package:classipod/features/shake_shuffle/shake_shuffle.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _SettingsItem {
  info,
  librarySettings,
  showAppTutorial,
  language,
  resetSettings,
  appTheme,
  coverFlowAppearance,
  deviceColor,
  clickWheelSize,
  clickWheelSensitivity,
  clickWheelSound,
  volumeMode,
  vibrate,
  shuffle,
  shuffleAlgorithm,
  shakeToShuffle,
  splitScreenEnabled,
  immersiveMode,
  repeat,
  isTouchScreenEnabled;

  String title(BuildContext context) => switch (this) {
    info => 'Info',
    librarySettings => context.localization.librarySettingsScreenTitle,
    showAppTutorial => context.localization.showAppTutorialSettingTitle,
    language => context.localization.languageScreenTitle,
    resetSettings => context.localization.resetSettingsTitle,
    appTheme => context.localization.themeSettingTitle,
    coverFlowAppearance => context.localization.coverFlowAppearanceSettingTitle,
    deviceColor => context.localization.deviceColorSettingTitle,
    clickWheelSize => context.localization.clickWheelSizeSettingTitle,
    clickWheelSensitivity =>
      context.localization.clickWheelSensitivitySettingTitle,
    clickWheelSound => context.localization.clickWheelSettingTitle,
    volumeMode => context.localization.volumeModeSettingTitle,
    vibrate => context.localization.vibrateSettingTitle,
    shuffle => context.localization.shuffleSettingTitle,
    shuffleAlgorithm => 'Shuffle Type',
    shakeToShuffle => 'Shake to Shuffle',
    splitScreenEnabled => context.localization.splitScreenSettingTitle,
    immersiveMode => context.localization.immersiveModeSettingTitle,
    repeat => context.localization.repeatModeSettingTitle,
    isTouchScreenEnabled => context.localization.touchScreenSettingTitle,
  };

  SplitScreenType get preview => switch (this) {
    language => SplitScreenType.language,
    appTheme => SplitScreenType.appTheme,
    deviceColor => SplitScreenType.deviceColor,
    clickWheelSize => SplitScreenType.clickWheelSize,
    clickWheelSensitivity => SplitScreenType.clickWheelSensitivity,
    clickWheelSound => SplitScreenType.clickWheelSound,
    volumeMode => SplitScreenType.volumeMode,
    vibrate => SplitScreenType.vibrate,
    shuffle => SplitScreenType.shuffle,
    shuffleAlgorithm => SplitScreenType.shuffleAlgorithm,
    splitScreenEnabled => SplitScreenType.splitScreenMode,
    immersiveMode => SplitScreenType.immersiveMode,
    repeat => SplitScreenType.repeat,
    isTouchScreenEnabled => SplitScreenType.touchScreen,
    showAppTutorial => SplitScreenType.showTutorialScreen,
    librarySettings => SplitScreenType.librarySettings,
    resetSettings => SplitScreenType.resetSettings,
    info || coverFlowAppearance || shakeToShuffle => SplitScreenType.settings,
  };
}

/// Items of each group, in the order they are displayed.
List<_SettingsItem> _itemsOf(SettingsGroup group) => switch (group) {
  SettingsGroup.general => const [
    _SettingsItem.info,
    _SettingsItem.librarySettings,
    _SettingsItem.showAppTutorial,
    _SettingsItem.language,
    _SettingsItem.resetSettings,
  ],
  SettingsGroup.lookAndSound => const [
    _SettingsItem.appTheme,
    _SettingsItem.coverFlowAppearance,
    _SettingsItem.deviceColor,
    _SettingsItem.clickWheelSize,
    _SettingsItem.clickWheelSensitivity,
    _SettingsItem.clickWheelSound,
    _SettingsItem.volumeMode,
    _SettingsItem.vibrate,
  ],
  SettingsGroup.behaviour => const [
    _SettingsItem.shuffle,
    _SettingsItem.shuffleAlgorithm,
    _SettingsItem.shakeToShuffle,
    _SettingsItem.splitScreenEnabled,
    _SettingsItem.immersiveMode,
    _SettingsItem.repeat,
    _SettingsItem.isTouchScreenEnabled,
  ],
};

class SettingsGroupScreen extends ConsumerStatefulWidget {
  const SettingsGroupScreen({super.key, required this.group});

  final SettingsGroup group;

  @override
  ConsumerState createState() => _SettingsGroupScreenState();
}

class _SettingsGroupScreenState extends ConsumerState<SettingsGroupScreen>
    with CustomScreen {
  @override
  String get routeName => switch (widget.group) {
    SettingsGroup.general => Routes.settingsGeneral.name,
    SettingsGroup.lookAndSound => Routes.settingsLookAndSound.name,
    SettingsGroup.behaviour => Routes.settingsBehaviour.name,
  };

  @override
  List<_SettingsItem> get displayItems => _itemsOf(widget.group);

  @override
  Future<void> onSelectPressed() =>
      _settingAction(displayItems[selectedDisplayItem]);

  Future<void> _settingAction(_SettingsItem settingItem) async {
    setState(() => selectedDisplayItem = displayItems.indexOf(settingItem));
    final settings = ref.read(settingsPreferencesControllerProvider.notifier);
    switch (settingItem) {
      case _SettingsItem.info:
        context.goNamed(Routes.info.name);
      case _SettingsItem.librarySettings:
        context.goNamed(Routes.librarySettings.name);
      case _SettingsItem.showAppTutorial:
        await settings.showAppTutorial();
      case _SettingsItem.language:
        context.goNamed(Routes.language.name);
      case _SettingsItem.resetSettings:
        await settings.resetSettings();
      case _SettingsItem.appTheme:
        await settings.toggleAppTheme();
      case _SettingsItem.coverFlowAppearance:
        await settings.toggleCoverFlowAppearance();
      case _SettingsItem.deviceColor:
        context.goNamed(Routes.deviceColor.name);
      case _SettingsItem.clickWheelSize:
        await settings.toggleClickWheelSize();
      case _SettingsItem.clickWheelSensitivity:
        await settings.toggleClickWheelSensitivity();
      case _SettingsItem.clickWheelSound:
        await settings.toggleClickWheelSound();
      case _SettingsItem.volumeMode:
        await settings.toggleVolumeMode();
      case _SettingsItem.vibrate:
        await settings.toggleVibrate();
      case _SettingsItem.shuffle:
        await settings.toggleShuffleMode();
      case _SettingsItem.shuffleAlgorithm:
        await ref.read(shuffleAlgorithmProvider.notifier).toggle();
      case _SettingsItem.shakeToShuffle:
        await ref.read(shakeToShuffleProvider.notifier).toggle();
      case _SettingsItem.splitScreenEnabled:
        await settings.toggleSplitScreen();
      case _SettingsItem.immersiveMode:
        await settings.toggleImmersiveMode();
      case _SettingsItem.repeat:
        await settings.toggleRepeatMode();
      case _SettingsItem.isTouchScreenEnabled:
        await settings.toggleTouchScreen();
    }
  }

  String _onOff(bool enabled) => enabled
      ? context.localization.tileValueOn
      : context.localization.tileValueOff;

  String? _getValue(
    SettingsPreferencesModel settingsState,
    _SettingsItem settingItem, {
    required String shuffleAlgorithmTitle,
    required bool shakeToShuffleEnabled,
  }) => switch (settingItem) {
    _SettingsItem.shuffle => settingsState.shuffleMode.title(context),
    _SettingsItem.shuffleAlgorithm => shuffleAlgorithmTitle,
    _SettingsItem.shakeToShuffle => _onOff(shakeToShuffleEnabled),
    _SettingsItem.deviceColor => settingsState.deviceColor.title(context),
    _SettingsItem.clickWheelSize => settingsState.clickWheelSize.title(context),
    _SettingsItem.clickWheelSensitivity =>
      settingsState.clickWheelSensitivity.title(context),
    _SettingsItem.coverFlowAppearance =>
      settingsState.coverFlowAppearance.title(context),
    _SettingsItem.appTheme => settingsState.appTheme.title(context),
    _SettingsItem.repeat => settingsState.repeatMode.title(context),
    _SettingsItem.volumeMode => settingsState.volumeMode.title(context),
    _SettingsItem.isTouchScreenEnabled => _onOff(
      settingsState.isTouchScreenEnabled,
    ),
    _SettingsItem.vibrate => _onOff(settingsState.vibrate),
    _SettingsItem.clickWheelSound => _onOff(settingsState.clickWheelSound),
    _SettingsItem.splitScreenEnabled => _onOff(
      settingsState.splitScreenEnabled,
    ),
    _SettingsItem.immersiveMode => _onOff(settingsState.immersiveMode),
    _SettingsItem.info ||
    _SettingsItem.librarySettings ||
    _SettingsItem.showAppTutorial ||
    _SettingsItem.language ||
    _SettingsItem.resetSettings => null,
  };

  void _changeSplitScreenType() {
    if (!mounted || context.router.locationNamed != routeName) return;
    ref.read(splitScreenControllerProvider.notifier).changeSplitScreenType =
        displayItems[selectedDisplayItem].preview;
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(settingsPreferencesControllerProvider);
    final shuffleAlgorithmTitle = ref.watch(
      shuffleAlgorithmProvider.select((algorithm) => algorithm.title),
    );
    final shakeToShuffleEnabled = ref.watch(shakeToShuffleProvider);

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
                  value: _getValue(
                    settingsState,
                    displayItems[index],
                    shuffleAlgorithmTitle: shuffleAlgorithmTitle,
                    shakeToShuffleEnabled: shakeToShuffleEnabled,
                  ),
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
