import { isPreviewPayload, type FlutterAppHandle, type PreviewBrightness, type PreviewPayload, type LumenStyle } from './preview-types';

type HostRegistration = { token: symbol; host: HTMLElement; viewId?: number };
type AppLoader = () => Promise<FlutterAppHandle>;

export class PreviewManager {
  private appPromise: Promise<FlutterAppHandle> | undefined;
  private appHandle: FlutterAppHandle | undefined;
  private theme: Pick<PreviewPayload, 'style' | 'brightness'> | undefined;
  private readonly registrations = new Map<string, HostRegistration>();

  constructor(private readonly loadApp: AppLoader) {}

  async mount(host: HTMLElement, payload: PreviewPayload): Promise<number | null> {
    if (!isPreviewPayload(payload)) throw new Error('Invalid Flutter preview configuration.');
    if (this.registrations.has(payload.instanceId)) {
      throw new Error(`Preview instance already mounted: ${payload.instanceId}`);
    }
    host.style.position = 'relative';
    host.style.overflow = 'hidden';
    if (host.getBoundingClientRect().width <= 0 || host.getBoundingClientRect().height <= 0) {
      throw new Error('Flutter preview hosts need non-zero width and height.');
    }

    const registration: HostRegistration = { token: Symbol(payload.instanceId), host };
    this.registrations.set(payload.instanceId, registration);
    try {
      const appPromise = (this.appPromise ??= this.loadApp());
      const app = await appPromise;
      this.appHandle = app;
      if (this.registrations.get(payload.instanceId)?.token !== registration.token) return null;
      const viewId = app.addView({
        hostElement: host,
        initialData: this.theme ? { ...payload, ...this.theme } : payload,
      });
      registration.viewId = viewId;
      return viewId;
    } catch (error) {
      if (this.registrations.get(payload.instanceId)?.token === registration.token) {
        this.registrations.delete(payload.instanceId);
      }
      if (this.appPromise) this.appPromise = undefined;
      host.dataset.previewState = 'unavailable';
      throw error;
    }
  }

  unmount(instanceId: string): void {
    const registration = this.registrations.get(instanceId);
    if (!registration) return;
    this.registrations.delete(instanceId);
    if (registration.viewId !== undefined) this.appHandle?.removeView(registration.viewId);
    delete registration.host.dataset.previewState;
  }

  updateTheme(style: LumenStyle, brightness: PreviewBrightness): void {
    this.theme = { style, brightness };
    if (!this.registrations.size) return;
    window.dispatchEvent(new CustomEvent('lumen-preview-theme', { detail: { style, brightness } }));
  }

  dispose(): void {
    for (const instanceId of [...this.registrations.keys()]) this.unmount(instanceId);
  }

  get mountedCount(): number {
    return this.registrations.size;
  }
}

export function createPreviewPayload(
  instanceId: string,
  previewId: string,
  style: LumenStyle,
  brightness: PreviewBrightness,
  options: PreviewPayload['options'] = {},
): PreviewPayload {
  return { version: 1, instanceId, previewId, style, brightness, options };
}
