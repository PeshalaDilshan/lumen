# Lumen documentation site

`apps/docs` is the Next.js App Router site for `https://peshaladilshan.github.io/lumen/`. It uses TypeScript, Tailwind CSS, shadcn/ui source components, and Fumadocs MDX. Static output is generated under `out/` with the `/lumen/` base path.

The site owns the landing page, component explorer, documentation pages, static search index, and theme controls. Component preview hosts are wired to the Flutter preview app through one shared multi-view engine; React code in this app implements site navigation and presentation only. The Brave smoke test currently confirms direct route navigation and mobile layout, but does not pass the Flutter host rendering assertion, so preview rendering is still unverified.

## Commands

Run these from the repository root:

```sh
pnpm install --frozen-lockfile
pnpm --filter @lumen/docs dev
pnpm --filter @lumen/docs lint
pnpm --filter @lumen/docs typecheck
pnpm --filter @lumen/docs test
pnpm --filter @lumen/docs build
```

`pnpm build` runs the Flutter preview web release build first, stages its files under `apps/docs/public/flutter/`, and then builds the static site. `pnpm verify:site` checks generated routes, static search data, Flutter runtime files, and subpath asset configuration.

Browser QA uses Playwright with an existing Brave installation. Set `BRAVE_PATH` if Brave is installed outside the common Linux paths, then run `pnpm test:browser` after `pnpm build`. The test runner does not install Playwright browsers.

On Zorin OS with the system Flatpak export, the executable can be selected with:

```sh
BRAVE_PATH=/var/lib/flatpak/exports/bin/com.brave.Browser pnpm test:browser
```
