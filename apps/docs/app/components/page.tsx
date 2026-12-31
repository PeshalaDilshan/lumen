import type { Metadata } from 'next';

import { ComponentGrid } from '@/components/component-explorer/component-grid';
import { componentCatalog } from '@/lib/component-catalog';

export const metadata: Metadata = { title: 'Components', description: 'Explore real Lumen Flutter components.' };

export default function ComponentsPage() {
  return <main className="explorer-page"><div className="page-title-row"><div><p className="eyebrow">Lumen library</p><h1>Components</h1><p className="page-lede">Explore the components available in Lumen. Every live example below is rendered by Flutter Web from the package itself.</p></div><span className="component-count">{componentCatalog.length} components</span></div><ComponentGrid /></main>;
}
