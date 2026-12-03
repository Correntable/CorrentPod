import 'package:cupertino_ui/cupertino_ui.dart';

/// Second level of the Settings menu: each group opens its own screen.
enum SettingsGroup {
  general,
  lookAndSound,
  behaviour;

  String title(BuildContext context) => switch (this) {
    general => 'General',
    lookAndSound => 'Look and sound',
    behaviour => 'Behaviour',
  };
}
