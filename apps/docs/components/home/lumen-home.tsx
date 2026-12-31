'use client';

import Link from 'next/link';

import { FlutterPreview } from '@/components/previews/flutter-preview';
import { componentCatalog } from '@/lib/component-catalog';
import { Button } from '@/components/ui/button';
import { Card, CardHeader, CardTitle } from '@/components/ui/card';
import { InstallCommand } from './install-command';
import { useSiteTheme } from '@/lib/site-theme';

export function LumenHome() {
  const { style, brightness, setStyle } = useSiteTheme();
  return (
    <main>
      <section className="home-hero">
        <Link href="/docs/getting-started/" className="announcement-pill">Flutter-native design system <span aria-hidden="true">→</span></Link>
        <h1>The foundation for<br className="desktop-break" /> your design system.</h1>
        <p>Composable, accessible Flutter components with thoughtful defaults. Build your own component library with code you can customize, extend, and make your own.</p>
        <div className="hero-actions"><Button asChild className="button button-primary"><Link href="/docs/getting-started/">Get started <span aria-hidden="true">↗</span></Link></Button><Button asChild variant="secondary" className="button button-secondary"><Link href="/components/">View components</Link></Button></div>
        <InstallCommand />
      </section>

      <section className="home-showcase" aria-labelledby="showcase-title">
        <div className="section-heading"><div><p className="eyebrow">Real Flutter widgets</p><h2 id="showcase-title">Built for the details.</h2></div><Link className="text-link" href="/components/">Explore all components <span aria-hidden="true">→</span></Link></div>
        <div className="showcase-grid">
          {componentCatalog.map((component) => (
            <Card className="showcase-card" key={component.slug}>
              <FlutterPreview instanceId={`home-${component.slug}`} previewId={component.previewId} style={style} brightness={brightness} label={component.previewLabel} className="showcase-preview" />
              <CardHeader className="showcase-card-footer"><div className="showcase-card-text"><CardTitle>{component.name}</CardTitle><p>{component.description}</p></div><Link href={`/components/${component.slug}/`} aria-label={`Read about ${component.name}`}>↗</Link></CardHeader>
            </Card>
          ))}
        </div>
      </section>

      <section className="theme-showcase">
        <div><p className="eyebrow">One system, seven styles</p><h2>Make it feel like yours.</h2><p>Choose a visual direction and let Lumen carry it through every component. Switch between light and dark while you explore.</p></div>
        <div className="style-swatches" aria-label="Choose Lumen style">{(['lumen', 'slate', 'mist', 'ember', 'sage', 'mono', 'aurora'] as const).map((item) => <button key={item} className={`style-swatch swatch-${item} ${style === item ? 'selected' : ''}`} onClick={() => setStyle(item)} aria-pressed={style === item}><span />{item}</button>)}</div>
      </section>
      <footer className="site-footer"><Link className="brand" href="/">Lumen<span aria-hidden="true">✳</span></Link><p>Built with Flutter. Designed for your next idea.</p><Link href="/docs/">Documentation</Link></footer>
    </main>
  );
}
