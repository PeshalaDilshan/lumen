import { notFound } from 'next/navigation';
import { source } from '@/lib/source';

export function generateStaticParams() {
  return source.generateParams();
}

export default async function DocsPage({ params }: { params: Promise<{ slug?: string[] }> }) {
  const { slug = [] } = await params;
  const page = source.getPage(slug);
  if (!page) notFound();
  const MDX = page.data.body;
  return <MDX />;
}
