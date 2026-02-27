const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  await page.goto('https://youtu.be/XUe0snba3VU');
  await page.waitForTimeout(5000);
  await page.screenshot({ path: '/root/.openclaw/workspace/youtube_screenshot.jpg', fullPage: true });
  await browser.close();
  console.log('Screenshot saved');
})();
