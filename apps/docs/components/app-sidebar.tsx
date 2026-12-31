'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';

import { componentCatalog } from '@/lib/component-catalog';
import { Sidebar, SidebarContent, SidebarGroup, SidebarGroupContent, SidebarGroupLabel, SidebarHeader, SidebarMenu, SidebarMenuButton, SidebarMenuItem, SidebarRail } from '@/components/ui/sidebar';

const guides = [
  { title: 'Introduction', href: '/docs/' },
  { title: 'Getting started', href: '/docs/getting-started/' },
  { title: 'Installation', href: '/docs/installation/' },
  { title: 'Theming', href: '/docs/theming/' },
  { title: 'Accessibility', href: '/docs/accessibility/' },
  { title: 'Design system', href: '/docs/design-system/' },
];

export function AppSidebar({ activeSlug }: { activeSlug?: string }) {
  const pathname = usePathname();
  return (
    <Sidebar collapsible="icon" className="docs-sidebar-shadcn">
        <SidebarHeader className="docs-sidebar-header"><Link href="/" className="sidebar-brand">Lumen<span>✳</span></Link><p>Flutter design system</p></SidebarHeader>
        <SidebarContent>
          <SidebarGroup><SidebarGroupLabel>Sections</SidebarGroupLabel><SidebarGroupContent><SidebarMenu>{guides.map((item) => <SidebarMenuItem key={item.href}><SidebarMenuButton asChild isActive={!activeSlug && pathname === item.href}><Link href={item.href}>{item.title}</Link></SidebarMenuButton></SidebarMenuItem>)}</SidebarMenu></SidebarGroupContent></SidebarGroup>
          <SidebarGroup><SidebarGroupLabel>Components</SidebarGroupLabel><SidebarGroupContent><SidebarMenu>{componentCatalog.map((component) => <SidebarMenuItem key={component.slug}><SidebarMenuButton asChild isActive={activeSlug === component.slug}><Link href={`/components/${component.slug}/`}>{component.name}</Link></SidebarMenuButton></SidebarMenuItem>)}</SidebarMenu></SidebarGroupContent></SidebarGroup>
        </SidebarContent>
        <SidebarRail />
    </Sidebar>
  );
}
