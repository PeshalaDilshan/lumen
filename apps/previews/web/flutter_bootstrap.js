{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    entrypointBaseUrl: '/lumen/flutter/',
    assetBase: '/lumen/flutter/',
  },
  onEntrypointLoaded: async (engineInitializer) => {
    const engine = await engineInitializer.initializeEngine({
      multiViewEnabled: true,
      assetBase: '/lumen/flutter/',
    });
    const app = await engine.runApp();
    window.__lumenFlutterApp = app;
    window.dispatchEvent(new Event('lumen-flutter-ready'));
  },
});
