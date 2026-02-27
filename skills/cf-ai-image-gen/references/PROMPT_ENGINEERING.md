# Prompt Engineering Guide

Best practices and examples for getting high-quality images from Flux 2 Klein 9B model.

## Prompt Structure

Good prompts typically follow this structure:

```
[Subject] + [Style] + [Details] + [Technical Specs]
```

### Components

**Subject**: Main subject of the image
- "a cat", "a woman", "a futuristic city", "a landscape"

**Style**: Artistic style or aesthetic
- "photorealistic", "oil painting", "cyberpunk", "watercolor"
- "in the style of Van Gogh", "anime style", "cinematic"

**Details**: Specific elements or actions
- "wearing a red hat", "at sunset", "with neon lights"
- "dramatic lighting", "soft morning light", "storm clouds"

**Technical Specs**: Quality and format
- "4k", "highly detailed", "ultra high resolution"
- "depth of field", "dramatic composition"

## Effective Prompt Patterns

### Photography Style

```
a photorealistic cat, depth of field, studio lighting, 8k, professional photography
```

**Result**: Highly detailed, realistic cat image with professional lighting

---

```
portrait of a woman, golden hour lighting, dslr camera quality, 85mm lens, soft bokeh
```

**Result**: Cinematic portrait with beautiful lighting and shallow depth of field

---

```
street photography, rainy day, city lights reflecting on wet pavement, cinematic, urban night scene
```

**Result**: Moody urban scene with realistic lighting and reflections

### Art Styles

```
in the style of Van Gogh, a woman with a hat, oil painting, thick brushstrokes, vibrant colors
```

**Result**: Impressionist-style portrait with Van Gogh's characteristic technique

---

```
watercolor landscape, mountains at sunset, soft colors, gentle gradients, delicate brushwork
```

**Result**: Dreamy, soft watercolor landscape with beautiful colors

---

```
cyberpunk city with neon lights, 4k, highly detailed, futuristic architecture, rainy atmosphere
```

**Result**: Detailed cyberpunk scene with dramatic lighting

### Fantasy & Sci-Fi

```
dragon flying over mountains, epic fantasy art, detailed scales, dramatic clouds, cinematic lighting
```

**Result**: Epic fantasy scene with strong composition

---

```
magical forest, glowing mushrooms, fireflies, night scene, fantasy art style
```

**Result**: Enchanted forest scene with magical atmosphere

---

```
futuristic space station, orbiting Earth, highly detailed, sci-fi, 4k, cinematic
```

**Result**: Detailed sci-fi scene with space station and Earth

## Prompt Modifiers

### Quality Boosters

Add these to improve quality:

- "4k", "8k", "ultra high resolution"
- "highly detailed", "intricate details", "sharp focus"
- "professional photography", "masterpiece", "award-winning"
- "trending on ArtStation", "top quality"

### Lighting

- "golden hour lighting", "sunrise", "sunset"
- "dramatic lighting", "studio lighting", "rim light"
- "soft ambient light", "neon glow", "bioluminescent"
- "dark and moody", "bright and cheerful"

### Composition

- "rule of thirds", "dynamic composition", "symmetrical"
- "wide angle shot", "close-up", "macro photography"
- "panoramic view", "bird's eye view"

### Art Medium

- "oil painting", "watercolor", "digital art", "pencil sketch"
- "concept art", "illustration", "comic book style"
- "3D render", "octane render", "unreal engine"

## Editing Prompts

When editing images, focus on what to change:

### Add Elements

```
add a red hat to the person
```

```
make it rainy, add raindrops
```

```
add fireworks in the background, night sky
```

### Change Style

```
make it look like a watercolor painting
```

```
convert to cyberpunk style, add neon lights
```

```
apply oil painting filter, Van Gogh style
```

### Modify Atmosphere

```
change lighting to golden hour, warm tones
```

```
add dramatic clouds, storm atmosphere
```

```
make it more vibrant, boost saturation
```

## Negative Prompts

Note: Flux 2 doesn't require explicit negative prompts, but you can be specific about what you want:

**Instead of:**
```
a cat, not blurry, not low quality
```

**Use positive specification:**
```
a cat, sharp focus, high resolution, professional photography
```

## Examples by Category

### Portraits

```
portrait of a young woman, curly hair, hazel eyes, soft studio lighting, professional photography, 85mm lens
```

```
self-portrait, artistic, oil painting style, Renaissance influence, dramatic lighting
```

### Landscapes

```
dramatic mountain landscape at sunrise, fog in valleys, golden light on peaks, 4k, panoramic
```

```
tropical beach, crystal clear water, palm trees swaying in breeze, sunset, peaceful atmosphere
```

### Animals

```
a majestic lion, savanna grassland, golden hour, portrait style, intense gaze, detailed fur
```

```
colorful parrot, tropical rainforest, perched on branch, vibrant feathers, macro photography
```

### Architecture

```
Gothic cathedral, stained glass windows, moonlight, atmospheric night scene, detailed stonework
```

```
modern minimalist house, white walls, large windows, desert landscape, architectural photography
```

### Food

```
gourmet burger, melted cheese, fresh vegetables, professional food photography, appetizing lighting
```

```

colorful macarons, pastel colors, elegant plating, French patisserie style, soft lighting
```

### Vehicles

```
vintage sports car, classic red, sunny day, car show photography, reflections on hood
```

```
futuristic motorcycle, sleek design, neon city background, cyberpunk aesthetic
```

## Chain of Thought Examples

When generating, think through the scene:

### Iteration 1 (Basic)
```
a cat
```

### Iteration 2 (Add style)
```
a photorealistic cat, professional photography
```

### Iteration 3 (Add details)
```
a photorealistic cat, professional photography, soft studio lighting, amber eyes
```

### Iteration 4 (Refine)
```
a photorealistic cat, professional photography, soft studio lighting, amber eyes, depth of field, 8k
```

## Troubleshooting

### Poor Quality

**Symptoms**: Blurry, low detail, or artifacts

**Solutions**:
- Add "highly detailed", "4k", "sharp focus"
- Specify "professional photography" or "masterpiece"
- Add quality boosters like "trending on ArtStation"
- Increase steps parameter (default: 25, try: 30-40)

### Wrong Style

**Symptoms**: Not the art style you wanted

**Solutions**:
- Be explicit: "in the style of [Artist Name]"
- Specify medium: "oil painting", "watercolor", "digital art"
- Add style keywords: "cinematic", "anime", "concept art"
- Use reference: "similar to [specific artwork/movie]"

### Missing Elements

**Symptoms**: Prompt didn't include key elements

**Solutions**:
- List all desired elements in prompt
- Use specific locations: "in the background", "on the right side"
- Be detailed: "red hat with gold trim" not just "hat"
- Prioritize: "with [element]" to emphasize inclusion

### Inconsistent Results

**Symptoms**: Same prompt gives different results

**Solutions**:
- Add randomness: "variation", "different angle", "alternative composition"
- Seed control (if supported): Add random element to prompt
- Regenerate: Try multiple times with same prompt
- Adjust prompt: Be more specific or less specific as needed

## Advanced Techniques

### Composition Templates

**Rule of Thirds:**
```
landscape, rule of thirds, subject in right third, balanced composition
```

**Center Focus:**
```
portrait, center composition, subject in center, symmetrical
```

**Leading Lines:**
```
road leading to horizon, vanishing point perspective, dramatic perspective
```

### Lighting Templates

**Golden Hour:**
```
sunset, golden hour lighting, warm tones, long shadows
```

**Blue Hour:**
```
after sunset, blue hour lighting, cool tones, city lights on
```

**Studio Lighting:**
```
soft studio lighting, diffused light, professional setup, clean background
```

**Dramatic:**
```
dramatic lighting, rim light, contrasty, moody atmosphere
```

### Style Fusion

Combine multiple styles:

```
photorealistic cyberpunk city, neon lights, 4k, but with impressionist brushwork
```

```
fantasy art style, but with realistic textures and lighting
```

```
anime style, but with photorealistic lighting and details
```

## Quick Reference

### Common Keywords

**Quality:** 4k, 8k, highly detailed, sharp focus, masterpiece
**Lighting:** golden hour, dramatic lighting, neon glow, soft light
**Style:** photorealistic, oil painting, cyberpunk, watercolor
**Composition:** rule of thirds, dynamic, symmetrical, wide angle
**Technical:** depth of field, bokeh, 85mm lens, studio lighting

### Building Blocks

Start with basics and add modifiers:

```
[Subject] + [Style] + [Details] + [Quality]

Examples:
cat + photorealistic + amber eyes + 4k
portrait + oil painting + woman with hat + dramatic lighting
city + cyberpunk + neon lights + highly detailed
```

## Testing Your Prompts

1. Start simple: "[subject] + [style]"
2. Add details one at a time
3. Note what works and what doesn't
4. Iterate and refine
5. Save successful prompts for reuse

## Resources

- [Midjourney Prompt Guide](https://midjourney.gitbook.io/docs/) - Prompt structure principles
- [Stable Diffusion Prompts](https://prompthero.com/) - Community prompt library
- [ArtStation Trends](https://www.artstation.com/) - Current styles and techniques
