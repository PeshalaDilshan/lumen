'use client';

import { useState } from 'react';
import { Button } from '@/components/ui/button';

export function DartCodePanel({ code }: { code: string }) {
  const [copied, setCopied] = useState(false);
  const copy = async () => {
    await navigator.clipboard.writeText(code);
    setCopied(true);
    window.setTimeout(() => setCopied(false), 1600);
  };
  return (
    <section className="code-panel" aria-label="Dart example">
      <div className="code-panel-head"><span>Dart</span><Button variant="ghost" size="sm" onClick={copy} aria-label="Copy Dart example">{copied ? 'Copied' : 'Copy'}</Button></div>
      <pre><code>{code}</code></pre>
    </section>
  );
}
