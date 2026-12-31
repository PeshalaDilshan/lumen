import type { Metadata } from 'next';
import Link from 'next/link';
import { notFound } from 'next/navigation';

import { DartCodePanel } from '@/components/code/dart-code-panel';
import { ThemedFlutterPreview } from '@/components/previews/themed-flutter-preview';
import { DocsSidebar } from '@/components/layout/docs-sidebar';
import { DocsToc } from '@/components/layout/docs-toc';
import { SidebarProvider, SidebarTrigger } from '@/components/ui/sidebar';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { componentCatalog, componentBySlug } from '@/lib/component-catalog';

export function generateStaticParams() {
  return componentCatalog.map(({ slug }) => ({ slug }));
}

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  return { title: componentBySlug.get(slug)?.name ?? 'Component' };
}

export default async function ComponentPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const component = componentBySlug.get(slug);
  if (!component) notFound();
  return <SidebarProvider className="docs-layout component-detail-layout"><DocsSidebar activeSlug={slug} /><main className="docs-content"><div className="mobile-sidebar-trigger"><SidebarTrigger aria-label="Open component navigation" /></div><div className="breadcrumb"><Link href="/components/">Components</Link><span>/</span>{component.name}</div><div className="detail-heading"><div><h1>{component.name}</h1><p>{component.description}</p></div><button className="quiet-button" type="button">Copy page⌄</button></div><Tabs defaultValue="preview" className="component-detail-tabs"><TabsList variant="line"><TabsTrigger value="preview">Preview</TabsTrigger><TabsTrigger value="usage">Usage</TabsTrigger><TabsTrigger value="api">API</TabsTrigger></TabsList><TabsContent value="preview"><div id="preview" className="detail-preview"><ThemedFlutterPreview instanceId={`detail-${component.slug}`} previewId={component.previewId} label={component.previewLabel} className="detail-preview-view" /></div></TabsContent><TabsContent value="usage"><section id="usage" className="detail-section"><h2>Usage</h2><p>Import Lumen from its public package barrel and compose this widget into your application.</p><DartCodePanel code={component.dart} /></section></TabsContent><TabsContent value="api"><section id="api" className="detail-section"><h2>Composition</h2><p>Use the widget with Lumen’s semantic theme and pass state and callbacks from the part of your application that owns them.</p><Link href="/docs/theming/" className="text-link">Learn about theming →</Link></section></TabsContent></Tabs></main><DocsToc items={['Preview', 'Usage', 'Composition']} /></SidebarProvider>;
}
