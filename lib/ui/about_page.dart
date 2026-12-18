import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'design.dart';
import 'workspace_theme.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static final _projectUri = Uri.https(
    'github.com',
    '/BSdeployment/FlutterApps/tree/main/timemanager',
  );
  late final _packageInfo = PackageInfo.fromPlatform();

  Future<void> _openProject() async {
    try {
      if (await launchUrl(_projectUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } on PlatformException {
      // A platform without a browser may report failure through the channel.
    } on MissingPluginException {
      // The running app may predate the addition of the native plugin.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.aboutProjectUnavailable)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(strings.aboutTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WorkspaceStyle.padding),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            WorkspaceStyle.controlRadius,
                          ),
                          child: Image.asset(
                            'assets/about-app-icon.webp',
                            width: 72,
                            height: 72,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: WorkspaceStyle.gap),
                      Text(
                        strings.aboutAppName,
                        style: text.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: WorkspaceStyle.small),
                      FutureBuilder<PackageInfo>(
                        future: _packageInfo,
                        builder: (context, snapshot) {
                          final version = snapshot.data?.version;
                          final label = switch (snapshot.connectionState) {
                            ConnectionState.done
                                when version != null && version.isNotEmpty =>
                              strings.aboutVersion(version),
                            ConnectionState.done =>
                              strings.aboutVersionUnavailable,
                            _ => strings.aboutVersionLoading,
                          };
                          return Text(
                            label,
                            style: text.labelLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          );
                        },
                      ),
                      const SizedBox(height: WorkspaceStyle.gap),
                      Text(
                        strings.aboutDeveloper,
                        style: text.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: WorkspaceStyle.small),
                      Text(
                        strings.aboutDescription,
                        style: text.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: WorkspaceStyle.padding),
                      OutlinedButton.icon(
                        onPressed: _openProject,
                        icon: ImageIcon(
                          const AssetImage('assets/github-mark.png'),
                          size: 20,
                          color: context.colors.brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black,
                        ),
                        label: Text(
                          strings.aboutProject,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
