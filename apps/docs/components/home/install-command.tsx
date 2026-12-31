'use client';

import { useState } from 'react';
import { Check, Copy } from 'lucide-react';

import { Button } from '@/components/ui/button';

const COMMAND = 'flutter pub add lumen_flutter';

export function InstallCommand() {
  const [copied, setCopied] = useState(false);
  const copy = async () => {
    await navigator.clipboard.writeText(COMMAND);
    setCopied(true);
    window.setTimeout(() => setCopied(false), 1600);
  };
  return <div className="install-command"><span className="terminal-mark">›_</span><code>{COMMAND}</code><span className="install-hint">Flutter 3.47+</span><Button variant="ghost" size="icon-xs" aria-label="Copy install command" onClick={copy}>{copied ? <Check aria-hidden="true" /> : <Copy aria-hidden="true" />}</Button></div>;
}
