import { describe, expect, it, vi } from 'vitest';

import { PreviewManager, createPreviewPayload } from './preview-manager';
import type { FlutterAppHandle } from './preview-types';

function host() {
  return {
    style: { position: '', overflow: '' },
    dataset: {} as Record<string, string>,
    getBoundingClientRect: () => ({ width: 320, height: 220 }),
  } as unknown as HTMLElement;
}

function deferred<T>() {
  let resolve!: (value: T) => void;
  const promise = new Promise<T>((done) => (resolve = done));
  return { promise, resolve };
}

describe('PreviewManager', () => {
  it('loads one Flutter app for two preview views and removes each view', async () => {
    const removeView = vi.fn();
    const app = { addView: vi.fn().mockReturnValueOnce(11).mockReturnValueOnce(12), removeView };
    const loadApp = vi.fn(async () => app as unknown as FlutterAppHandle);
    const manager = new PreviewManager(loadApp);

    await expect(manager.mount(host(), createPreviewPayload('one', 'button', 'lumen', 'dark'))).resolves.toBe(11);
    await expect(manager.mount(host(), createPreviewPayload('two', 'card', 'sage', 'light'))).resolves.toBe(12);

    expect(loadApp).toHaveBeenCalledTimes(1);
    expect(app.addView).toHaveBeenCalledTimes(2);
    manager.unmount('one');
    expect(removeView).toHaveBeenCalledWith(11);
    expect(manager.mountedCount).toBe(1);
  });

  it('does not add a view after its host was unmounted during bootstrap', async () => {
    const ready = deferred<FlutterAppHandle>();
    const app = { addView: vi.fn().mockReturnValue(1), removeView: vi.fn() };
    const manager = new PreviewManager(() => ready.promise);
    const mounting = manager.mount(host(), createPreviewPayload('pending', 'button', 'lumen', 'dark'));
    manager.unmount('pending');
    ready.resolve(app);

    await mounting;
    expect(app.addView).not.toHaveBeenCalled();
    expect(manager.mountedCount).toBe(0);
  });

  it('uses the latest theme if it changes while Flutter is starting', async () => {
    vi.stubGlobal('window', { dispatchEvent: vi.fn() });
    const ready = deferred<FlutterAppHandle>();
    const app = { addView: vi.fn().mockReturnValue(6), removeView: vi.fn() };
    const manager = new PreviewManager(() => ready.promise);
    const mounting = manager.mount(host(), createPreviewPayload('changing', 'button', 'lumen', 'dark'));
    manager.updateTheme('sage', 'light');
    ready.resolve(app);
    await mounting;

    expect(app.addView.mock.calls[0][0].initialData).toMatchObject({ style: 'sage', brightness: 'light' });
  });

  it('rejects duplicate instance IDs and invalid configuration', async () => {
    const app = { addView: vi.fn().mockReturnValue(4), removeView: vi.fn() };
    const manager = new PreviewManager(async () => app);
    const payload = createPreviewPayload('same', 'button', 'lumen', 'dark');
    await manager.mount(host(), payload);
    await expect(manager.mount(host(), payload)).rejects.toThrow('already mounted');
    await expect(manager.mount(host(), { ...payload, style: 'broken' as never })).rejects.toThrow('Invalid');
  });

  it('marks a host unavailable when bootstrap fails', async () => {
    const element = host();
    const manager = new PreviewManager(async () => {
      throw new Error('bootstrap failed');
    });
    await expect(manager.mount(element, createPreviewPayload('failed', 'button', 'lumen', 'dark'))).rejects.toThrow('bootstrap failed');
    expect(element.dataset.previewState).toBe('unavailable');
    expect(manager.mountedCount).toBe(0);
  });
});
