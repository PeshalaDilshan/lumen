import { expect, test } from '@playwright/test';

test('one Flutter engine mounts separate scenes, updates theme, and removes a view', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  page.on('console', (message) => {
    if (message.type() === 'error') errors.push(message.text());
  });
  await page.goto('/lumen/preview-check/');

  const button = page.getByTestId('button-preview');
  const card = page.getByTestId('card-preview');
  await expect(button).toHaveAttribute('data-preview-state', 'ready', { timeout: 60_000 });
  await expect(card).toHaveAttribute('data-preview-state', 'ready');
  await expect(button.locator('canvas')).toHaveCount(1);
  await expect(card.locator('canvas')).toHaveCount(1);

  await page.getByLabel('Lumen style').selectOption('sage');
  await expect(page.locator('html')).toHaveAttribute('data-style', 'sage');
  await page.getByRole('button', { name: 'Unmount card preview' }).click();
  await expect(page.getByTestId('card-preview')).toHaveCount(0);
  await expect(button.locator('canvas')).toHaveCount(1);
  expect(errors).toEqual([]);
});

test('static docs and component routes open directly on desktop and mobile', async ({ page }) => {
  for (const route of ['/lumen/docs/getting-started/', '/lumen/components/button/', '/lumen/components/']) {
    const response = await page.goto(route);
    expect(response?.ok()).toBe(true);
    await expect(page.locator('h1')).toBeVisible();
  }

  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/lumen/components/');
  await expect(page.getByRole('heading', { name: 'Components' })).toBeVisible();
  await expect(page.getByLabel('Search components')).toBeVisible();
  expect(await page.locator('body').evaluate((body) => body.scrollWidth <= window.innerWidth)).toBe(true);
});
