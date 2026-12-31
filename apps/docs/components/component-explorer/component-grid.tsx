'use client';

import { useMemo, useState } from 'react';

import { componentCatalog } from '@/lib/component-catalog';
import { useSiteTheme } from '@/lib/site-theme';
import { Input } from '@/components/ui/input';
import { Button } from '@/components/ui/button';
import { ComponentCard } from './component-card';

export function ComponentGrid() {
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState('All');
  const { style, brightness } = useSiteTheme();
  const categories = ['All', ...new Set(componentCatalog.map((component) => component.category))];
  const filtered = useMemo(() => componentCatalog.filter((item) =>
    (category === 'All' || item.category === category) &&
    `${item.name} ${item.description}`.toLowerCase().includes(query.toLowerCase())), [category, query]);

  return (
    <>
      <div className="explorer-controls">
        <label className="component-search"><span aria-hidden="true">⌕</span><Input className="search-input" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search components…" aria-label="Search components" /></label>
        <div className="category-tabs" aria-label="Filter component category">
          {categories.map((item) => <Button key={item} type="button" variant={category === item ? 'secondary' : 'ghost'} size="sm" className="filter-button" onClick={() => setCategory(item)}>{item}</Button>)}
        </div>
      </div>
      <div className="component-grid">
        {filtered.map((component) => <ComponentCard key={component.slug} component={component} style={style} brightness={brightness} />)}
      </div>
      {filtered.length === 0 && <p className="empty-state">No components match “{query}”.</p>}
    </>
  );
}
