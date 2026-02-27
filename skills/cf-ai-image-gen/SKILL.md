---
name: cf-ai-image-gen
description: Generate and edit images using Cloudflare Workers AI with Flux 2 Klein 4B model (faster, higher quality). Use when you need to create AI-generated images, edit existing images, or integrate image generation into Discord commands.
---

# Cloudflare Workers AI Image Generation 🎨

Generate and edit high-quality images using Cloudflare Workers AI's Flux 2 Klein 9B model. Supports both text-to-image generation and image-to-image editing.

## Quick Start

```bash
# Set environment variables
export CLOUDFLARE_ACCOUNT_ID="your-account-id"
export CLOUDFLARE_API_TOKEN="your-api-token"

# Generate image
python3 scripts/cf_ai_image.py generate "a sunset at the alps"

# Edit image
python3 scripts/cf_ai_image.py edit "add a dog" input_image.png
```

## Features

### Image Generation
- 🎨 **Text-to-Image**: Generate images from text prompts
- ⚡ **Fast & High Quality**: Ultra-fast Flux 2 Klein 4B model
- 📐 **Customizable Size**: Default 512x512, adjustable
- 🎛️ **Step Control**: 4 steps default (adjustable for quality control)
- 💾 **Save Locally**: Automatically saves to output/ directory

### Image Editing
- 🖼️ **Image-to-Image**: Edit existing images with text prompts
- ✨ **Preserve Content**: Input image guides output style
- 🔄 **Iterative Editing**: Chain multiple edits on same image
- 📊 **Same Quality**: 512x512 output by default

### Pricing (Cloudflare Workers AI)
- **First image (MP)**: $0.015 per 1024x1024
- **Subsequent images**: $0.002 per image (generation or edit)
- **Input image MP**: $0.002 for image editing
- **Note**: 512x512 images are cheaper and faster to generate

## Usage

### Environment Variables (Required)

Set these before running or in your shell profile:

```bash
export CLOUDFLARE_ACCOUNT_ID="e2bfef5e6be7123cf8af442c8c316da1"
export CLOUDFLARE_API_TOKEN="ReUa72KJTyNHSqW_TTGh2fPUFfQrJVLkPMaf-R3J"
```

### CLI Commands

#### Generate Image

```bash
# Generate at default resolution (512x512) and steps (4)
python3 scripts/cf_ai_image.py generate "a sunset at the alps"

# Generate with custom steps
python3 scripts/cf_ai_image.py generate "a futuristic city at sunset" 40

# Generate with custom resolution and steps
python3 scripts/cf_ai_image.py generate "a beautiful landscape" 1024 1024 30
```

**Output:**
- Saved to `output/generated_<timestamp>.png`
- Base64 string also returned for API use

#### Edit Image

```bash
python3 scripts/cf_ai_image.py edit "make it rainy" photo.png
python3 scripts/cf_ai_image.py edit "add snow" photo.png 40
```

**Input Image:**
- Must be PNG format
- Automatically converted to base64
- Path relative to current directory

### Discord Integration

#### Generate Command

```bash
# In Discord bot
!generate a cyberpunk street with neon lights
!gen a portrait of a robot artist
```

**Implementation:**
```python
import subprocess
from pathlib import Path

def generate_discord_image(prompt):
    """Generate image for Discord and return file path"""
    result = generate_image(prompt)
    
    if "error" in result:
        return None, result['error']
    
    # Save and return path
    timestamp = int(time.time())
    output_path = f"output/discord_gen_{timestamp}.png"
    saved = save_image(result['image_base64'], output_path)
    
    return saved, None
```

#### Edit Command

```bash
# In Discord bot
!edit "add fireworks" https://example.com/image.png
```

**Implementation:**
```python
import requests
import base64

def edit_discord_image(prompt, image_url):
    """Download, edit, and return image for Discord"""
    
    # Download image
    response = requests.get(image_url)
    if response.status_code != 200:
        return None, f"Failed to download image"
    
    # Convert to base64
    image_b64 = base64.b64encode(response.content).decode('utf-8')
    
    # Edit image
    result = edit_image(prompt, image_b64)
    
    if "error" in result:
        return None, result['error']
    
    # Save
    timestamp = int(time.time())
    output_path = f"output/discord_edit_{timestamp}.png"
    saved = save_image(result['image_base64'], output_path)
    
    return saved, None
```

### Python API

The script provides functions you can import into other projects:

```python
from scripts.cf_ai_image import generate_image, edit_image, save_image

# Generate
result = generate_image("a beautiful landscape with mountains")

if result.get("success"):
    save_image(result["image_base64"], "output.png")

# Edit
with open("input.png", "rb") as f:
    input_b64 = base64.b64encode(f.read()).decode()

result = edit_image("add trees", input_b64)

if result.get("success"):
    save_image(result["image_base64"], "edited.png")
```

## Model Details

### Flux 2 Klein 4B
- **Type**: Image generation and editing
- **Provider**: Black Forest Labs (@cf/black-forest-labs/flux-2-klein-4b)
- **Resolution**: 512x512 (default, adjustable)
- **Inference Steps**: 25 (default, for quality/speed balance)
- **Output Format**: PNG (base64 encoded)
- **Speed**: Ultra-fast, latency-optimized, faster than Klein 9B

### API Endpoints

**Generate Image:**
```
POST https://api.cloudflare.com/client/v4/accounts/{ACCOUNT_ID}/ai/run/@cf/black-forest-labs/flux-2-klein-4b

Headers:
  Authorization: Bearer {API_TOKEN}

Body (multipart/form-data):
  prompt: string (required)
  width: integer (default: 512)
  height: integer (default: 512)
  steps: integer (default: 25)

Response:
  {
    "result": {
      "image": "base64_encoded_png"
    },
    "success": true
  }
```

**Edit Image:**
```
POST https://api.cloudflare.com/client/v4/accounts/{ACCOUNT_ID}/ai/run/@cf/black-forest-labs/flux-2-klein-4b

Headers:
  Authorization: Bearer {API_TOKEN}

Body (multipart/form-data):
  prompt: string (required)
  image: base64 string (required)
  width: integer (default: 512)
  height: integer (default: 512)
  steps: integer (default: 25)

Response:
  {
    "result": {
      "image": "base64_encoded_png"
    },
    "success": true
  }
```

## Examples

### Basic Generation

```bash
# Simple prompt
python3 scripts/cf_ai_image.py generate "a cute cat"

# Detailed prompt
python3 scripts/cf_ai_image.py generate "a majestic wolf howling at the moon under a starry sky, 4k, cinematic lighting"

# Art style
python3 scripts/cf_ai_image.py generate "portrait in the style of Van Gogh, woman with hat, oil painting"
```

### Image Editing

```bash
# Simple edit
python3 scripts/cf_ai_image.py edit "add a red hat" person.png

# Style transfer
python3 scripts/cf_ai_image.py edit "make it look like watercolor painting" photo.jpg

# Add elements
python3 scripts/cf_ai_image.py edit "add a rainbow in the background" landscape.png
```

### Discord Bot Integration

```python
import discord
from discord.ext import commands
from pathlib import Path
import time
from scripts.cf_ai_image import generate_image, edit_image, save_image

bot = commands.Bot(command_prefix='!')

@bot.command()
async def generate(ctx, *, prompt: str):
    """Generate an image from a prompt"""
    
    # Generate image
    result = generate_image(prompt)
    
    if "error" in result:
        await ctx.send(f"❌ Error: {result['error']}")
        return
    
    # Save to file
    timestamp = int(time.time())
    output_path = f"output/discord_{ctx.message.id}_{timestamp}.png"
    saved = save_image(result['image_base64'], output_path)
    
    # Send to Discord
    file = discord.File(saved)
    await ctx.send(f"🎨 Generated: {prompt}", file=file)

@bot.command()
async def edit(ctx, prompt: str, image_url: str):
    """Edit an existing image"""
    
    # Download image
    import requests
    response = requests.get(image_url)
    if response.status_code != 200:
        await ctx.send("❌ Failed to download image")
        return
    
    # Convert to base64
    import base64
    image_b64 = base64.b64encode(response.content).decode('utf-8')
    
    # Edit image
    result = edit_image(prompt, image_b64)
    
    if "error" in result:
        await ctx.send(f"❌ Error: {result['error']}")
        return
    
    # Save and send
    timestamp = int(time.time())
    output_path = f"output/discord_edit_{ctx.message.id}_{timestamp}.png"
    saved = save_image(result['image_base64'], output_path)
    
    file = discord.File(saved)
    await ctx.send(f"🖼️ Edited: {prompt}", file=file)

bot.run("YOUR_DISCORD_BOT_TOKEN")
```

## Error Handling

### Common Errors

**Missing Credentials:**
```
Error: CLOUDFLARE_ACCOUNT_ID or CLOUDFLARE_API_TOKEN not set
```
**Solution**: Set environment variables (see "Environment Variables" section)

**API Failure:**
```
Error: API request failed: 401
Details: Invalid API token
```
**Solution**: Verify API token has Workers AI permissions

**Invalid Prompt:**
```
Error: API request failed: 400
Details: Invalid prompt format
```
**Solution**: Check prompt is non-empty and properly formatted

**Rate Limiting:**
```
Error: API request failed: 429
Details: Too many requests
```
**Solution**: Wait before retrying or upgrade Cloudflare plan

## Configuration

### Default Settings

In `scripts/cf_ai_image.py`:

```python
# Model
MODEL = "@cf/black-forest-labs/flux-2-klein-9b"

# Default image size
DEFAULT_WIDTH = 1024
DEFAULT_HEIGHT = 1024

# Default inference steps
DEFAULT_STEPS = 25
```

### Customizing Defaults

Edit the script to change defaults:

```python
# Change default size
DEFAULT_WIDTH = 512
DEFAULT_HEIGHT = 512

# More steps = higher quality, slower
DEFAULT_STEPS = 50

# Fewer steps = faster, lower quality
DEFAULT_STEPS = 15
```

## Best Practices

### Prompt Engineering

**Good prompts:**
- "a majestic mountain at sunset, photorealistic, 4k"
- "portrait of a woman in a renaissance painting style, dramatic lighting"
- "futuristic city with flying cars, cyberpunk aesthetic, neon lights"

**Better results with:**
- Specific styles: "in the style of X", "photorealistic", "oil painting"
- Lighting: "dramatic lighting", "soft morning light", "neon glow"
- Details: "4k", "highly detailed", "cinematic"

### Performance

- **Generation**: ~2-5 seconds per 512x512 image
- **Editing**: ~3-6 seconds per edit
- **Resolution**: 1024x1024 is faster than 512x512
- **Steps**: Fewer steps = faster but lower quality (use 4 steps default for better quality)

### Cost Optimization

- Use 512x512 for previews/iterations
- Batch similar prompts together
- Reuse generated images for multiple edits
- Monitor Cloudflare Workers AI dashboard for usage

## Troubleshooting

### Image Not Saving

**Problem**: "Permission denied" when saving to output/

**Solution**:
```bash
# Create output directory
mkdir -p output

# Or change output path
```

### Base64 Errors

**Problem**: "Incorrect padding" or invalid base64

**Solution**: Script automatically handles data URL prefixes, but verify:
```python
# Script handles both formats:
image_base64  # Pure base64
data:image/png;base64,image_base64  # Data URL format
```

### Large Images

**Problem**: Timeout or memory error with 1024x1024

**Solution**: Use smaller resolution:
```bash
python3 scripts/cf_ai_image.py generate "prompt" 512 512
```

## Related Resources

- [Cloudflare Workers AI Documentation](https://developers.cloudflare.com/workers-ai/)
- [Flux 2 Klein 9B Model Details](https://developers.cloudflare.com/workers-ai/models/flux-2-klein-9b/)
- [REST API Guide](https://developers.cloudflare.com/workers-ai/get-started/rest-api/)
- [Pricing](https://developers.cloudflare.com/workers-ai/models/flux-2-klein-9b/)

## Requirements

- Python 3.6+
- `requests` library
- Cloudflare Workers AI account with API token

Install dependencies:
```bash
pip install requests
```

## Credits

- **Model**: Flux 2 Klein 9B by Black Forest Labs
- **Powered by**: Cloudflare Workers AI
- **Integration**: OpenClaw Agent Skill
