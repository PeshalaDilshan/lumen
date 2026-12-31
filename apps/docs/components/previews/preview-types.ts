export const LUMEN_STYLES = [
  'lumen',
  'slate',
  'mist',
  'ember',
  'sage',
  'mono',
  'aurora',
] as const;

export type LumenStyle = (typeof LUMEN_STYLES)[number];
export type PreviewBrightness = 'light' | 'dark';

export type PreviewPayload = {
  version: 1;
  instanceId: string;
  previewId: string;
  style: LumenStyle;
  brightness: PreviewBrightness;
  options: Record<string, JsonValue>;
};

export type JsonValue = string | number | boolean | null | JsonValue[] | { [key: string]: JsonValue };

export type FlutterAppHandle = {
  addView(options: { hostElement: HTMLElement; initialData: PreviewPayload }): number;
  removeView(viewId: number): unknown;
};

export function isPreviewPayload(value: unknown): value is PreviewPayload {
  if (!value || typeof value !== 'object') return false;
  const payload = value as Record<string, unknown>;
  return (
    Object.keys(payload).length === 6 &&
    payload.version === 1 &&
    typeof payload.instanceId === 'string' &&
    /^[a-zA-Z0-9_-]{1,100}$/.test(payload.instanceId) &&
    typeof payload.previewId === 'string' &&
    /^[a-z0-9-]{1,80}$/.test(payload.previewId) &&
    LUMEN_STYLES.includes(payload.style as LumenStyle) &&
    (payload.brightness === 'light' || payload.brightness === 'dark') &&
    !!payload.options &&
    typeof payload.options === 'object' &&
    !Array.isArray(payload.options) &&
    isJsonSafe(payload.options)
  );
}

function isJsonSafe(value: unknown, depth = 0): value is JsonValue {
  if (depth > 8) return false;
  if (value === null || typeof value === 'string' || typeof value === 'boolean') return true;
  if (typeof value === 'number') return Number.isFinite(value);
  if (Array.isArray(value)) return value.length <= 100 && value.every((item) => isJsonSafe(item, depth + 1));
  if (typeof value === 'object') {
    const entries = Object.entries(value);
    return entries.length <= 100 && entries.every(([key, item]) => key.length <= 100 && isJsonSafe(item, depth + 1));
  }
  return false;
}
