import { describe, expect, it } from 'vitest';

import { componentCatalog, validateComponentCatalog, type ComponentEntry } from './component-catalog';

describe('component catalog', () => {
  it('keeps stable slugs and registered Flutter previews for every entry', () => {
    expect(validateComponentCatalog()).toEqual([]);
    expect(new Set(componentCatalog.map((item) => item.slug)).size).toBe(componentCatalog.length);
  });

  it('reports duplicate slugs, missing Dart examples, and unknown preview IDs', () => {
    const fixture: ComponentEntry[] = [
      { ...componentCatalog[0], previewId: 'missing', dart: '' },
      { ...componentCatalog[1], slug: componentCatalog[0].slug },
    ];
    const errors = validateComponentCatalog(fixture);
    expect(errors).toContain('Duplicate component slug: button');
    expect(errors).toContain('Incomplete component catalog entry: button');
    expect(errors).toContain('Unknown preview ID for button: missing');
  });
});
