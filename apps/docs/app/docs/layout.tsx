import type { ReactNode } from 'react';
import Link from 'next/link';

export default function DocsLayout({ children }: { children: ReactNode }) {
  return (
    <div className="mx-auto min-h-screen max-w-6xl px-6 py-8">
      <header className="mb-12 flex items-center justify-between border-b border-zinc-800 pb-5">
        <Link href="/" className="font-semibold tracking-wide">LUMEN</Link>
        <Link href="/docs/" className="text-sm text-zinc-400">Documentation</Link>
      </header>
      <div className="grid gap-12 md:grid-cols-[200px_1fr]">
        <nav aria-label="Documentation" className="text-sm text-zinc-400">
          <Link href="/docs/" className="hover:text-white">Introduction</Link>
        </nav>
        <article className="prose prose-invert max-w-3xl">{children}</article>
      </div>
    </div>
  );
}
