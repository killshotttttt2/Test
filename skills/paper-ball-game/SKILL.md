---
name: paper-ball-game
description: Angry Birds-style 3D physics game where you throw crumpled paper balls into dustbin using slingshot aiming mechanics. Features trajectory prediction, progressive difficulty, and fan obstacles.
---

# Paper Ball Throw Game 🎯

Angry Birds-style 3D physics game where you throw crumpled paper balls into a dustbin using drag-backward slingshot mechanics. Features trajectory prediction, 6 progressive levels, and dynamic fan obstacles.

## Quick Start

```bash
cd /root/.openclaw/workspace/skills/paper-ball-game
python3 scripts/serve_game.py
```

**Game URL:** `http://localhost:8001/game.html` (or via Cloudflare tunnel: `http://papergame.flo8.space/game.html`)

## Controls

- **Aim:** Click/touch and drag **BACKWARD** from the ball (like pulling a slingshot)
- **Power:** Pull further = more power (watch the power meter)
- **Throw:** Release to launch the paper ball
- **Trajectory:** Green dashed line shows predicted flight path
- **Reset:** Press 'R' or click "Retry" button

## Game Features

### Angry Birds-Style Mechanics
- 🎯 **Slingshot aiming:** Drag backward from ball, not toward it
- 📏 **Trajectory prediction:** See where ball will go before throwing
- 💪 **Power meter:** Gradient colors (green → yellow → red)
- 🎚️ **Crosshair cursor:** Precision aiming

### Gameplay
- **6 progressive levels:** Tutorial (no fans) → 5 fans (extreme)
- **Dynamic fan obstacles:** Rotating fans with realistic wind physics
- **Randomized challenges:** Each play has different fan positions
- **Score system:** Points for successful throws, bonus for efficiency
- **Best score tracking:** Track your highest score

### Physics & Mechanics
- ⚙️ **Realistic physics:** Three.js rendering with Cannon.js physics engine
- 🌪️ **Wind effects:** Fans push the ball with varying strength
- 🎯 **Collision detection:** Accurate dustbin hit detection
- 📐 **Trajectory calculation:** Projectile motion for prediction

### Visual Effects
- 💫 **Crumpled paper ball:** Procedurally generated texture
- 🌀 **Spinning fan blades:** Animated obstacles
- 🌟 **Glowing dustbin:** Visual feedback for target
- 🎨 **Power meter:** Gradient colors and percentage
- 💡 **Shadow mapping:** Improved depth perception
- ✨ **Wind particles:** Visualizing air currents

### Levels

| Level | Fans | Difficulty | Description |
|-------|-------|------------|-------------|
| 1 | 0 | Tutorial | No obstacles - learn the controls |
| 2 | 1 | Easy | 1 slow fan, easy start |
| 3 | 2 | Medium | 2 fans, different heights |
| 4 | 3 | Hard | 3 fans, strong wind |
| 5 | 4 | Expert | 4 fans, very strong wind |
| 6 | 5 | Extreme | 5 fans, maximum challenge |

## Technical Stack

- **Three.js** - 3D rendering and scene graph
- **Cannon.js** - Physics simulation (collisions, gravity, forces)
- **JavaScript** - Game logic and controls
- **Python** - Simple HTTP server for serving

## File Structure

```
skills/paper-ball-game/
├── SKILL.md              # This file
├── assets/
│   └── game.html         # Main game file (single-file implementation)
├── scripts/
│   └── serve_game.py    # Game server
└── README.md             # Documentation
```

## Development

### Game Code Structure

The game is a single HTML file containing:
- HTML structure for UI elements
- CSS for styling and animations
- Three.js 3D scene setup
- Cannon.js physics world
- Game state management
- Event handlers (mouse, touch, keyboard)
- Animation loop

### Key Components

**Paper Ball:**
```javascript
// Icosahedron geometry with randomized vertices for crumpled look
const geometry = new THREE.IcosahedronGeometry(0.5, 2);

// Physics body with realistic properties
const body = new CANNON.Body({
    mass: 0.8,
    restitution: 0.5,  // Bounciness
    friction: 0.5
});
```

**Slingshot Aiming:**
```javascript
// Calculate drag direction (backward from ball)
const dx = aimStart.x - aimEnd.x;
const dy = aimEnd.y - aimStart.y; // Flip Y

// Power based on pull distance
const power = Math.min(pullDistance / 300, 1);

// Trajectory prediction using projectile motion
y = startY + launchVelocity.y * t - 7.5 * t * t;
```

**Dustbin:**
- Cylinder geometry for bin body
- Torus geometry for rim
- Positioned at right side of screen (x: 8)
- Collision detection zone (distance < 1.8, y: 3-5.5)

**Fans:**
```javascript
// 4 rotating blades per fan
for (let i = 0; i < 4; i++) {
    blade.rotation.z = (i * Math.PI) / 2;
}

// Wind force calculation
force = windStrength / (distance * 0.5);
```

### Physics Tuning

```javascript
// Gravity (stronger for realistic arc)
world.gravity.set(0, -15, 0);

// Ball properties
mass: 0.8,              // Ball weight
restitution: 0.5,        // Bounciness (0-1)
friction: 0.5            // Surface friction

// Fan wind force
force = windStrength / (distance * 0.5);
```

## Deployment

### Local Testing

```bash
# Start server
python3 scripts/serve_game.py

# Access at
http://localhost:8001/game.html
```

### Cloudflare Tunnel (Production)

**1. Configure tunnel ingress:**
```yaml
# /etc/cloudflared/config.yml
ingress:
  - hostname: papergame.flo8.space
    service: http://localhost:8001
  - service: http_status:404
```

**2. Add DNS route:**
```bash
cloudflared tunnel route dns <tunnel-name> papergame.flo8.space
```

**3. Restart tunnel:**
```bash
pkill cloudflared
cloudflared --config /etc/cloudflared/config.yml tunnel run &
```

**4. Access game:**
```
http://papergame.flo8.space/game.html
```

## Troubleshooting

### Game Not Loading
- Check browser console (F12) for JavaScript errors
- Verify Three.js/Cannon.js CDN links are accessible
- Check CORS headers on server response
- Clear browser cache and hard refresh (Ctrl+Shift+R)

### Ball Won't Throw
- **Common mistake:** Dragging TOWARD the ball instead of BACKWARD
- Ensure you're dragging backward from the ball position
- Pull far enough for sufficient power (watch power meter > 10%)
- Check that ball hasn't already been thrown

### Aiming Issues
- Click on or near the ball to start aiming
- Drag in the opposite direction you want to throw
- Watch the green trajectory line for guidance
- Power meter shows throw strength (0-100%)

### Fans Not Affecting Ball
- Increase fan strength (adjusted per level)
- Check ball is within fan wind range (4 units)
- Verify physics step is running in animation loop
- Check wind particles are visible

### Performance Issues
- Reduce shadow quality in Three.js renderer
- Lower particle count on fans
- Disable trajectory line (comment out in code)
- Check browser GPU acceleration is enabled
- Use fewer segments in ball geometry

### Mobile Issues
- Ensure touch events are registered
- Check viewport meta tag for proper scaling
- Test with different screen orientations
- Reduce particle count for better performance

## Customization

### Add New Levels

Edit the `levels` object in `game.html`:

```javascript
const levels = {
    7: {
        fanCount: 6,
        fanSpeed: 3.0,
        windStrength: 2.5,
        description: 'Impossible!'
    }
};
```

### Adjust Ball Physics

Modify `createPaperBall()` function:

```javascript
const body = new CANNON.Body({
    mass: 0.8,              // Increase for heavier feel (0.5-2.0)
    restitution: 0.5,        // Increase for bouncier ball (0-1)
    friction: 0.5,           // Surface friction (0-1)
    linearDamping: 0.1,       // Air resistance (0-1)
    angularDamping: 0.1       // Rotation damping (0-1)
});
```

### Change Camera Position

Adjust camera setup in `init()` function:

```javascript
// Default: (0, 8, 15) looking at (0, 2, 0)
camera.position.set(0, 8, 15);
camera.lookAt(0, 2, 0);

// Alternative views:
// - Closer: (0, 6, 12)
// - Side view: (5, 5, 15)
// - Top-down: (0, 20, 5)
```

### Modify Fan Difficulty

Edit `createFan()` parameters:

```javascript
windStrength: 2.0,  // Higher = stronger wind (0.5-3.0)
speed: 2.5           // Higher = faster rotation (0.5-5.0)
```

### Change Gravity

Adjust physics world setup:

```javascript
// Default: (0, -15, 0)
world.gravity.set(0, -15, 0);

// Heavier feel: (0, -20, 0)
// Lighter feel: (0, -10, 0)
```

### Customize Colors

Edit CSS variables in `<style>` section:

```css
/* Power meter gradient */
background: linear-gradient(90deg, #22c55e, #eab308, #ef4444);

/* Dustbin glow */
color: 0x4ade80;  /* Three.js color */

/* Trajectory line */
stroke: 0x4ade80;  /* Three.js color */
```

## Mobile Support

The game includes touch event handlers for mobile devices:
- `touchstart` - Start aiming when touching ball
- `touchmove` - Update aim direction and power while dragging
- `touchend` - Release and throw

Works on smartphones and tablets with touchscreens. Viewport is automatically scaled for different screen sizes.

## Best Practices

### Performance
- Use `requestAnimationFrame` for smooth animation
- Limit physics steps per frame (1/60 recommended)
- Reuse geometries and materials where possible
- Remove unused objects from scene

### User Experience
- Show trajectory line during aiming
- Display power percentage clearly
- Provide visual feedback on successful throws
- Keep controls simple and intuitive
- Support both mouse and touch input

### Difficulty Balance
- Start with tutorial (no fans)
- Gradually increase challenge
- Randomize fan positions for replayability
- Allow retries without penalty

## Credits

- **Three.js** - 3D graphics library
- **Cannon.js** - Physics engine
- **Inspired by:** Angry Birds slingshot mechanics
- **Concept:** Paper ball POV of office sports game
