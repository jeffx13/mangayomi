import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_install.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/widgets/android_proxy_group.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/widgets/extension_server_actions_group.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/widgets/extension_server_status_group.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/m_extension_server.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

class ExtensionServerScreen extends ConsumerStatefulWidget {
  const ExtensionServerScreen({super.key});

  @override
  ConsumerState<ExtensionServerScreen> createState() =>
      _ExtensionServerScreenState();
}

class _ExtensionServerScreenState extends ConsumerState<ExtensionServerScreen> {
  // Not this page's ref: a server started after it was left is still taken up.
  late final _install = ExtensionServerInstall(
    MExtensionServerPlatform(ProviderScope.containerOf(context, listen: false)),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _install.refresh(context.l10n),
    );
  }

  @override
  void dispose() {
    _install.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.android_proxy_server_mihon)),
      body: ListView(
        padding: EdgeInsets.only(bottom: ShioriSpace.s24)
            .add(pageInsets(context)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              ShioriSpace.s16,
              ShioriSpace.s16,
              0,
            ),
            child: Text(
              l10n.extension_server_intro_with_jre,
              style: context.shiori.caption,
            ),
          ),
          ListenableBuilder(
            listenable: _install,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExtensionServerActionsGroup(_install),
                ExtensionServerStatusGroup(_install),
              ],
            ),
          ),
          const AndroidProxyGroup(),
        ],
      ),
    );
  }
}
