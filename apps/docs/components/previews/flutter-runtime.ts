import { PreviewManager } from './preview-manager';
import type { FlutterAppHandle } from './preview-types';

declare global {
  interface Window {
    __lumenFlutterApp?: FlutterAppHandle;
  }
}

let manager: PreviewManager | undefined;

async function loadFlutterApp(): Promise<FlutterAppHandle> {
  if (window.__lumenFlutterApp) return window.__lumenFlutterApp;

  await new Promise<void>((resolve, reject) => {
    const existing = document.querySelector<HTMLScriptElement>('script[data-lumen-flutter]');
    const script = existing ?? document.createElement('script');
    let poll = 0;
    let timeout = 0;
    const ready = () => {
      if (!window.__lumenFlutterApp) return;
      cleanup();
      resolve();
    };
    const failed = () => {
      cleanup();
      reject(new Error('Could not load the Flutter preview runtime.'));
    };
    const cleanup = () => {
      window.removeEventListener('lumen-flutter-ready', ready);
      script.removeEventListener('error', failed);
      window.clearInterval(poll);
      window.clearTimeout(timeout);
    };
    window.addEventListener('lumen-flutter-ready', ready, { once: true });
    script.addEventListener('error', failed, { once: true });
    poll = window.setInterval(ready, 50);
    timeout = window.setTimeout(failed, 60_000);
    if (!existing) {
      script.src = '/lumen/flutter/flutter_bootstrap.js';
      script.async = true;
      script.dataset.lumenFlutter = 'true';
      document.head.append(script);
    } else if (existing.dataset.loaded === 'true') {
      ready();
    }
    script.addEventListener('load', () => {
      script.dataset.loaded = 'true';
      ready();
    }, { once: true });
  });

  if (!window.__lumenFlutterApp) throw new Error('Flutter preview runtime is unavailable.');
  return window.__lumenFlutterApp;
}

export function getPreviewManager(): PreviewManager {
  return (manager ??= new PreviewManager(loadFlutterApp));
}
