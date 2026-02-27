const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ 
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  });
  const page = await browser.newPage();
  
  // Navigate to YouTube
  await page.goto('https://youtu.be/XUe0snba3VU', { waitUntil: 'networkidle' });
  
  // Wait for video player to load
  await page.waitForTimeout(5000);
  
  // Try to seek to 2:00
  await page.evaluate(() => {
    const video = document.querySelector('video');
    if (video) {
      video.currentTime = 120; // 2 minutes in seconds
    }
  });
  
  // Wait a bit for the frame to render
  await page.waitForTimeout(3000);
  
  // Screenshot
  await page.screenshot({ 
    path: '/root/.openclaw/workspace/yt_2min.jpg',
    fullPage: false 
  });
  
  await browser.close();
  console.log('Screenshot saved at 2:00');
})();
