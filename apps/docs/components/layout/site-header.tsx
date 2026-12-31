'use client';

import Link from 'next/link';
import { Menu } from 'lucide-react';

import { LUMEN_STYLES } from '@/components/previews/preview-types';
import { useSiteTheme } from '@/lib/site-theme';
import { SiteSearch } from './site-search';
import { Button } from '@/components/ui/button';
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle, SheetTrigger } from '@/components/ui/sheet';

const labels: Record<string, string> = { lumen: 'Lumen', slate: 'Slate', mist: 'Mist', ember: 'Ember', sage: 'Sage', mono: 'Mono', aurora: 'Aurora' };

export function SiteHeader() {
  const { style, brightness, setStyle, toggleBrightness } = useSiteTheme();

  return (
    <header className="site-header">
      <Sheet>
        <SheetTrigger asChild><Button className="mobile-menu" variant="ghost" size="icon" aria-label="Open navigation"><Menu aria-hidden="true" /></Button></SheetTrigger>
        <SheetContent side="left" className="mobile-nav-sheet"><SheetHeader><SheetTitle>Lumen</SheetTitle><SheetDescription>Design system navigation</SheetDescription></SheetHeader><nav aria-label="Main navigation" className="mobile-nav-links"><Link href="/">Home</Link><Link href="/docs/">Docs</Link><Link href="/components/">Components</Link><a href="https://github.com/peshaladilshan/lumen" target="_blank" rel="noreferrer">GitHub</a></nav></SheetContent>
      </Sheet>
      <nav className="top-nav" aria-label="Main navigation">
        <Link className="brand" href="/">Lumen<span aria-hidden="true">✳</span></Link>
        <Link href="/">Home</Link>
        <Link href="/docs/">Docs</Link>
        <Link href="/components/">Components</Link>
        <a href="https://github.com/peshaladilshan/lumen" target="_blank" rel="noreferrer">GitHub</a>
      </nav>
      <div className="header-actions">
        <SiteSearch />
        <span className="header-divider" />
        <select aria-label="Lumen style" value={style} onChange={(event) => setStyle(event.target.value as typeof style)}>
          {LUMEN_STYLES.map((item) => <option key={item} value={item}>{labels[item]}</option>)}
        </select>
        <button className="icon-button" onClick={toggleBrightness} aria-label={`Switch to ${brightness === 'dark' ? 'light' : 'dark'} mode`}>
          {brightness === 'dark' ? '◐' : '☼'}
        </button>
      </div>
    </header>
  );
}
