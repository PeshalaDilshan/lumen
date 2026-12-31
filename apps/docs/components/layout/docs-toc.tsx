export function DocsToc({ items }: { items: string[] }) {
  return (
    <aside className="docs-toc" aria-label="On this page">
      <p>On this page</p>
      {items.map((item) => <a key={item} href={`#${item.toLowerCase().replaceAll(' ', '-')}`}>{item}</a>)}
    </aside>
  );
}
