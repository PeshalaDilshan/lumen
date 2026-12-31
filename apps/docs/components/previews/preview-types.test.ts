import { describe, expect, it } from 'vitest';

import { isPreviewPayload } from './preview-types';

describe('preview payload validation', () => {
  const valid = {
    version: 1,
    instanceId: 'one',
    previewId: 'button',
    style: 'lumen',
    brightness: 'dark',
    options: {},
  };

  it('accepts the versioned JSON-safe contract', () => {
    expect(isPreviewPayload(valid)).toBe(true);
  });

  it('rejects unexpected fields and non-finite option values', () => {
    expect(isPreviewPayload({ ...valid, callback: 'source is not allowed' })).toBe(false);
    expect(isPreviewPayload({ ...valid, options: { opacity: Number.NaN } })).toBe(false);
  });
});
