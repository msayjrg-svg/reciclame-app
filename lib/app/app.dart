import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/assistant/presentation/vananga_fab.dart';
import 'router.dart';
import 'theme.dart';

class ReciclameApp extends ConsumerWidget {
  const ReciclameApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Recíclame',
      debugShowCheckedModeBanner: false,
      theme: buildReciclameTheme(),
      routerConfig: router,
      builder: (context, child) => Stack(
        children: [
          child ?? const SizedBox.shrink(),
          VanangaFab(router: router),
        ],
      ),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
