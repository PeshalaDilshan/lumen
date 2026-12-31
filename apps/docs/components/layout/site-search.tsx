'use client';

import { useEffect, useMemo, useState } from 'react';
import Link from 'next/link';
import { Search } from 'lucide-react';

import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from '@/components/ui/sheet';

type SearchEntry = { title: string; description: string; href: string; type: 'guide' | 'component' };

export function SiteSearch() {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [entries, setEntries] = useState<SearchEntry[]>([]);
  const [failed, setFailed] = useState(false);
  const results = useMemo(() => entries.filter((entry) => `${entry.title} ${entry.description}`.toLowerCase().includes(query.toLowerCase())), [entries, query]);

  useEffect(() => {
    if (!open || entries.length) return;
    void fetch('/lumen/search-index.json')
      .then((response) => {
        if (!response.ok) throw new Error('Search index is unavailable.');
        return response.json() as Promise<SearchEntry[]>;
      })
      .then(setEntries)
      .catch(() => setFailed(true));
  }, [entries.length, open]);

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault();
        setOpen(true);
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, []);

  return <>
    <Button variant="outline" className="search-trigger" onClick={() => setOpen(true)}><Search aria-hidden="true" /> <span>Search documentation</span><kbd>⌘ K</kbd></Button>
    <Sheet open={open} onOpenChange={setOpen}>
      <SheetContent side="top" className="search-sheet">
        <SheetHeader><SheetTitle>Search documentation</SheetTitle><SheetDescription>Find a guide or component in the Lumen library.</SheetDescription></SheetHeader>
        <div className="search-sheet-body"><Input autoFocus value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search docs and components…" aria-label="Search documentation" /><div className="search-results" role="listbox" aria-label="Search results">{results.slice(0, 8).map((entry) => <Link key={entry.href} href={entry.href} onClick={() => setOpen(false)} role="option"><span>{entry.title}</span><small>{entry.description}</small></Link>)}{!entries.length && !failed && <p>Loading search…</p>}{failed && <p>Search is unavailable.</p>}{entries.length > 0 && results.length === 0 && <p>No matching pages.</p>}</div></div>
      </SheetContent>
    </Sheet>
  </>;
}
