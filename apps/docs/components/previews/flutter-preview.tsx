'use client';

import { useEffect, useRef, useState } from 'react';

import { getPreviewManager } from './flutter-runtime';
import type { PreviewBrightness, LumenStyle } from './preview-types';

export type FlutterPreviewProps = {
  instanceId: string;
  previewId: string;
  style: LumenStyle;
  brightness: PreviewBrightness;
  options?: Record<string, string | number | boolean | null>;
  label: string;
  className?: string;
  testId?: string;
};

export function FlutterPreview({
  instanceId,
  previewId,
  style,
  brightness,
  options = {},
  label,
  className,
  testId,
}: FlutterPreviewProps) {
  const hostRef = useRef<HTMLDivElement>(null);
  const [state, setState] = useState<'waiting' | 'loading' | 'ready' | 'unavailable'>('waiting');
  const optionsJson = JSON.stringify(options);
  const themeRef = useRef({ style, brightness });

  useEffect(() => {
    themeRef.current = { style, brightness };
  }, [brightness, style]);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;
    const manager = getPreviewManager();
    let active = false;
    let mounted = false;
    const mount = async () => {
      if (active) return;
      active = true;
      setState('loading');
      try {
        const viewId = await manager.mount(host, {
          version: 1,
          instanceId,
          previewId,
          style: themeRef.current.style,
          brightness: themeRef.current.brightness,
          options: JSON.parse(optionsJson) as Record<string, string | number | boolean | null>,
        });
        if (!active) {
          manager.unmount(instanceId);
          return;
        }
        mounted = viewId !== null;
        setState(mounted ? 'ready' : 'waiting');
      } catch {
        if (active) setState('unavailable');
      }
    };
    const unmount = () => {
      if (mounted) manager.unmount(instanceId);
      mounted = false;
      active = false;
      setState('waiting');
    };
    const observer = new IntersectionObserver(([entry]) => {
      if (entry.isIntersecting) void mount();
      else unmount();
    }, { rootMargin: '240px 0px' });
    observer.observe(host);
    return () => {
      observer.disconnect();
      unmount();
    };
  }, [instanceId, optionsJson, previewId]);

  return (
    <div className={className}>
      <div
        ref={hostRef}
        className="flutter-preview-host"
        data-testid={testId}
        role="group"
        aria-label={label}
        data-preview-state={state}
      >
        {state !== 'ready' && (
          <div className="preview-placeholder" aria-hidden="true">
            {state === 'unavailable' ? 'Preview unavailable' : 'Loading Flutter preview…'}
          </div>
        )}
      </div>
    </div>
  );
}
