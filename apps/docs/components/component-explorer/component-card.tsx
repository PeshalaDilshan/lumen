import Link from 'next/link';

import { FlutterPreview } from '@/components/previews/flutter-preview';
import type { ComponentEntry } from '@/lib/component-catalog';
import type { LumenStyle, PreviewBrightness } from '@/components/previews/preview-types';
import { Card } from '@/components/ui/card';

export function ComponentCard({ component, style, brightness }: { component: ComponentEntry; style: LumenStyle; brightness: PreviewBrightness }) {
  return (
    <Card className="component-card">
      <Link className="card-preview-link" href={`/components/${component.slug}/`} aria-label={`Open ${component.name} documentation`}>
        <FlutterPreview instanceId={`catalog-${component.slug}`} previewId={component.previewId} style={style} brightness={brightness} label={component.previewLabel} className="card-preview" />
      </Link>
      <div className="component-card-copy">
        <div><Link href={`/components/${component.slug}/`} className="component-card-title">{component.name}<span aria-hidden="true">↗</span></Link><p>{component.description}</p></div>
        <span className="category-pill">{component.category}</span>
      </div>
    </Card>
  );
}
