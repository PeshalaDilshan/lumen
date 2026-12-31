import { existsSync } from 'node:fs';
import { defineConfig } from '@playwright/test';

const bravePath = process.env.BRAVE_PATH ?? [
  '/usr/bin/brave-browser',
  '/usr/bin/brave',
  '/opt/brave.com/brave/brave-browser',
  '/var/lib/flatpak/exports/bin/com.brave.Browser',
  `${process.env.HOME ?? ''}/.local/share/flatpak/exports/bin/com.brave.Browser`,
].find((path) => existsSync(path));

if (!bravePath) {
  throw new Error('Set BRAVE_PATH to an installed Brave browser executable. This test does not install or use another browser.');
}

export default defineConfig({
  testDir: './tests',
  use: {
    baseURL: 'http://127.0.0.1:4173',
    launchOptions: { executablePath: bravePath, args: ['--no-sandbox'] },
    headless: true,
    trace: 'retain-on-failure',
  },
  webServer: {
    command: 'python3 ../../scripts/serve-site.py',
    url: 'http://127.0.0.1:4173/lumen/',
    reuseExistingServer: !process.env.CI,
    timeout: 15_000,
  },
});
