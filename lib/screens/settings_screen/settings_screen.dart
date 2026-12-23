import 'package:material_ui/material_ui.dart';
import 'package:ultimate_tic_tac_toe/controllers/ad_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/audio_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/consent_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onChangeThemeMode,
    required this.themeMode,
  });

  final Function(ThemeMode) onChangeThemeMode;
  final ThemeMode themeMode;

  @override
  State<StatefulWidget> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeMode themeMode;

  final audioController = AudioController();
  late bool soundSetting;

  final adController = AdController();

  void getSoundSetting() {
    soundSetting = audioController.soundSetting;
  }

  void saveSoundSettings() {
    audioController.toggleSound();
  }

  @override
  void initState() {
    super.initState();
    themeMode = widget.themeMode;
    soundSetting = audioController.soundSetting;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 24),
          children: [
            Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            RadioGroup<ThemeMode>(
              groupValue: themeMode,
              onChanged: (ThemeMode? value) {
                widget.onChangeThemeMode(value!);
                setState(() {
                  themeMode = value;
                });
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: const Text('Light theme'),
                    value: ThemeMode.light,
                  ),
                  RadioListTile<ThemeMode>(
                    title: const Text('Dark theme'),
                    value: ThemeMode.dark,
                  ),
                  RadioListTile<ThemeMode>(
                    title: const Text('Use device theme'),
                    value: ThemeMode.system,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Sound', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            RadioGroup<bool>(
              groupValue: soundSetting,
              onChanged: (bool? value) {
                setState(() {
                  soundSetting = value!;
                  saveSoundSettings();
                });
              },
              child: Column(
                children: [
                  RadioListTile<bool>(title: const Text('On'), value: true),
                  RadioListTile<bool>(title: const Text('Off'), value: false),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Ads', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Please consider leaving ads on to support the app. We will never show ads that interrupt gameplay.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<bool>(
              valueListenable: adController.adSettingNotifier,
              builder: (context, adSettingValue, child) {
                return RadioGroup<bool>(
                  groupValue: adSettingValue,
                  onChanged: (bool? value) {
                    adController.setAdSetting(value!);
                  },
                  child: Column(
                    children: [
                      RadioListTile<bool>(title: const Text('On'), value: true),
                      RadioListTile<bool>(
                        title: const Text('Off'),
                        value: false,
                      ),
                    ],
                  ),
                );
              },
            ),
            const _PrivacyOptionsButton(),
          ],
        ),
      ),
    );
  }
}

/// Lets users change their ad consent where the law requires it.
///
/// Google's consent service decides whether the button is needed, for example
/// for users in the European Economic Area and the UK.
class _PrivacyOptionsButton extends StatelessWidget {
  const _PrivacyOptionsButton();

  @override
  Widget build(BuildContext context) {
    final consentController = ConsentController.instance;
    return ValueListenableBuilder<bool>(
      valueListenable: consentController.privacyOptionsRequired,
      builder: (context, required, child) {
        if (!required) return const SizedBox.shrink();
        return ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Privacy options'),
          subtitle: const Text('Change how ads use your data'),
          onTap: consentController.showPrivacyOptions,
        );
      },
    );
  }
}
