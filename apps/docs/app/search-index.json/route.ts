import { componentCatalog } from '@/lib/component-catalog';
import { source } from '@/lib/source';

export const dynamic = 'force-static';

export function GET() {
  const docs = source.getPages().map((page) => ({
    title: page.data.title,
    description: page.data.description ?? '',
    href: page.url,
    type: 'guide',
  }));
  const components = componentCatalog.map((component) => ({
    title: component.name,
    description: component.description,
    href: `/components/${component.slug}/`,
    type: 'component',
  }));
  return Response.json([...docs, ...components]);
}
