import type { ReactNode } from 'react';
import { DocsSidebar } from '@/components/layout/docs-sidebar';
import { DocsToc } from '@/components/layout/docs-toc';
import { SidebarProvider, SidebarTrigger } from '@/components/ui/sidebar';

export default function DocsLayout({ children }: { children: ReactNode }) {
  return (
    <SidebarProvider className="docs-layout">
      <DocsSidebar />
      <article className="docs-content prose"><div className="mobile-sidebar-trigger"><SidebarTrigger aria-label="Open documentation navigation" /></div>{children}</article>
      <DocsToc items={['Introduction', 'Install', 'Next steps']} />
    </SidebarProvider>
  );
}
