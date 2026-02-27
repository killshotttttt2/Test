# Discord Bot Integration Examples

This reference file provides complete examples for integrating Cloudflare Workers AI image generation into a Discord bot.

## Discord.py Example

```python
import discord
from discord.ext import commands
import requests
import base64
import time
from pathlib import Path
import os

# Import skill functions
from sys import path as sys_path
sys.path.append(str(Path(__file__).parent))
from scripts.cf_ai_image import generate_image, edit_image, save_image

# Discord bot configuration
intents = discord.Intents.default()
intents.message_content = True

bot = commands.Bot(
    command_prefix='!',
    intents=intents
)

@bot.event
async def on_ready():
    print(f'✓ {bot.user} is ready!')

@bot.command(name='generate')
async def generate_cmd(ctx, *, prompt: str):
    """Generate an image from a text prompt"""
    
    await ctx.send("🎨 Generating image... This may take a few seconds.")
    
    # Generate image using Cloudflare Workers AI
    result = generate_image(prompt)
    
    if "error" in result:
        await ctx.send(f"❌ Error: {result['error']}")
        return
    
    # Save image to file
    output_dir = Path("output/discord")
    output_dir.mkdir(parents=True, exist_ok=True)
    
    timestamp = int(time.time())
    output_path = output_dir / f"gen_{ctx.message.id}_{timestamp}.png"
    saved = save_image(result['image_base64'], str(output_path))
    
    # Create Discord file and send
    file = discord.File(saved, filename=f"generated_{timestamp}.png")
    
    embed = discord.Embed(
        title="🎨 Generated Image",
        description=f"**Prompt:** {prompt}",
        color=0x4ade80
    )
    embed.add_field(name="Size", value=f"{result['width']}x{result['height']}", inline=True)
    embed.add_field(name="Model", value="Flux 2 Klein 9B", inline=True)
    
    await ctx.send(embed=embed, file=file)

@bot.command(name='gen')
async def gen_cmd(ctx, *, prompt: str):
    """Alias for generate command"""
    await generate_cmd(ctx, prompt=prompt)

@bot.command(name='edit')
async def edit_cmd(ctx, prompt: str, image_url: str):
    """Edit an existing image with a prompt"""
    
    # Validate URL
    if not image_url.startswith(('http://', 'https://')):
        await ctx.send("❌ Please provide a valid image URL")
        return
    
    await ctx.send("🖼️ Editing image... This may take a few seconds.")
    
    # Download image from URL
    try:
        response = requests.get(image_url, timeout=10)
        if response.status_code != 200:
            await ctx.send("❌ Failed to download image")
            return
        
        # Convert to base64
        image_b64 = base64.b64encode(response.content).decode('utf-8')
        
    except Exception as e:
        await ctx.send(f"❌ Error downloading image: {str(e)}")
        return
    
    # Edit image using Cloudflare Workers AI
    result = edit_image(prompt, image_b64)
    
    if "error" in result:
        await ctx.send(f"❌ Error: {result['error']}")
        return
    
    # Save edited image
    output_dir = Path("output/discord")
    output_dir.mkdir(parents=True, exist_ok=True)
    
    timestamp = int(time.time())
    output_path = output_dir / f"edit_{ctx.message.id}_{timestamp}.png"
    saved = save_image(result['image_base64'], str(output_path))
    
    # Send to Discord
    file = discord.File(saved, filename=f"edited_{timestamp}.png")
    
    embed = discord.Embed(
        title="🖼️ Edited Image",
        description=f"**Edit Prompt:** {prompt}",
        color=0xf59e0b
    )
    embed.add_field(name="Size", value=f"{result['width']}x{result['height']}", inline=True)
    embed.add_field(name="Model", value="Flux 2 Klein 9B", inline=True)
    embed.set_image(url=image_url)
    
    await ctx.send(embed=embed, file=file)

@bot.command(name='help')
async def help_cmd(ctx):
    """Show available commands"""
    
    embed = discord.Embed(
        title="🎨 Cloudflare AI Image Bot",
        description="Generate and edit images using Flux 2 Klein 9B",
        color=0x4ade80
    )
    
    embed.add_field(
        name="!generate <prompt>",
        value="Generate an image from text",
        inline=False
    )
    embed.add_field(
        name="!gen <prompt>",
        value="Alias for !generate",
        inline=False
    )
    embed.add_field(
        name="!edit <prompt> <image_url>",
        value="Edit an existing image",
        inline=False
    )
    embed.add_field(
        name="Examples",
        value="`!generate a cat in space`\n`!edit add rain https://example.com/cat.jpg`",
        inline=False
    )
    
    await ctx.send(embed=embed)

@bot.event
async def on_command_error(ctx, error):
    """Handle command errors"""
    if isinstance(error, commands.MissingRequiredArgument):
        await ctx.send("❌ Missing required argument")
    elif isinstance(error, commands.BadArgument):
        await ctx.send(f"❌ Invalid argument: {str(error)}")
    else:
        print(f"Error: {error}")

# Run bot
bot.run(os.environ.get("DISCORD_BOT_TOKEN"))
```

## Usage Examples

### Basic Generation

```
User: !generate a cute cat
Bot: [Generates cat image] 🎨 Generated Image
     Prompt: a cute cat
     Size: 1024x1024
     Model: Flux 2 Klein 9B
```

### Edit Image

```
User: !edit add sunglasses https://cdn.discordapp.com/attachments/123/456/cat.jpg
Bot: [Downloads image, edits it] 🖼️ Edited Image
     Edit Prompt: add sunglasses
     Size: 1024x1024
     Model: Flux 2 Klein 9B
```

### Short Alias

```
User: !gen a dog at the beach
Bot: [Same as !generate] 🎨 Generated Image
```

## Advanced Features

### Custom Resolution

Modify the Discord command to accept resolution:

```python
@bot.command(name='generate')
async def generate_cmd(ctx, prompt: str, width: int = 1024, height: int = 1024):
    """Generate image with custom resolution"""
    
    result = generate_image(prompt, width=width, height=height)
    # ... rest of code
```

Usage:
```
User: !generate a cat 512 512
Bot: [Generates 512x512 cat image]
```

### Batch Generation

Generate multiple variations:

```python
@bot.command(name='batch')
async def batch_cmd(ctx, prompt: str, count: int = 4):
    """Generate multiple variations"""
    
    await ctx.send(f"🎨 Generating {count} variations...")
    
    for i in range(count):
        result = generate_image(f"{prompt}, variation {i+1}")
        
        if "error" not in result:
            saved = save_image(result['image_base64'], f"output/batch_{i}.png")
            file = discord.File(saved)
            await ctx.send(file=file)
    
    await ctx.send("✓ All variations generated!")
```

### Progress Updates

Show real-time progress:

```python
from discord.ext import tasks

@bot.command(name='generate')
async def generate_cmd(ctx, *, prompt: str):
    """Generate with progress updates"""
    
    # Send initial message
    status_msg = await ctx.send("🎨 Generating image...")
    
    # Generate image
    await asyncio.sleep(1)
    await status_msg.edit(content="🎨 Generating image... (25%)")
    await asyncio.sleep(1)
    await status_msg.edit(content="🎨 Generating image... (50%)")
    await asyncio.sleep(1)
    
    # Actually generate
    result = generate_image(prompt)
    
    await status_msg.edit(content="🎨 Finalizing...")
    await asyncio.sleep(0.5)
    
    # Send result
    if "error" not in result:
        saved = save_image(result['image_base64'], "output.png")
        file = discord.File(saved)
        await status_msg.delete()
        await ctx.send(file=file)
```

## Error Handling

### Timeout Handling

```python
from asyncio import TimeoutError

async def download_with_timeout(url, timeout=30):
    """Download image with timeout"""
    try:
        async with aiohttp.ClientSession() as session:
            async with session.get(url, timeout=aiohttp.ClientTimeout(total=timeout)) as response:
                if response.status == 200:
                    return await response.read()
    except asyncio.TimeoutError:
        raise TimeoutError("Download timed out")

@bot.command(name='edit')
async def edit_cmd(ctx, prompt: str, image_url: str):
    try:
        image_data = await download_with_timeout(image_url)
        image_b64 = base64.b64encode(image_data).decode('utf-8')
        result = edit_image(prompt, image_b64)
        # ... send result
    except TimeoutError as e:
        await ctx.send(f"❌ {str(e)}")
```

### Rate Limiting

Add cooldown to prevent abuse:

```python
from discord.ext import commands, cooldowns

bot = commands.Bot(...)

@bot.command(name='generate')
@commands.cooldown(1, 5, commands.BucketType.user)  # 1 use per 5 seconds
async def generate_cmd(ctx, *, prompt: str):
    # ... generate code

@bot.event
async def on_command_error(ctx, error):
    if isinstance(error, commands.CommandOnCooldown):
        await ctx.send(f"⏳ Please wait {error.retry_after:.0f}s before using this command again")
```

## Setup Instructions

1. **Install dependencies:**
   ```bash
   pip install discord.py requests aiohttp
   ```

2. **Set environment variables:**
   ```bash
   export DISCORD_BOT_TOKEN="your-discord-bot-token"
   export CLOUDFLARE_ACCOUNT_ID="your-account-id"
   export CLOUDFLARE_API_TOKEN="your-api-token"
   ```

3. **Run bot:**
   ```bash
   python3 discord_bot.py
   ```

4. **Invite bot to server:**
   - Go to Discord Developer Portal
   - Create OAuth2 URL with bot scope
   - Invite to your server

## Best Practices

### User Experience

- Send status updates during generation
- Show estimated wait time
- Use embeds for rich responses
- Include prompt in response for reference
- Support both !generate and !gen commands

### Performance

- Cache frequently used prompts
- Use asyncio for concurrent operations
- Implement cooldowns to prevent abuse
- Clean up old generated images

### Error Messages

- Be specific about what went wrong
- Provide actionable solutions
- Show relevant error details
- Don't expose API tokens or secrets

## Example Prompts

### Art Styles

```
!generate in the style of Van Gogh, a woman with a hat, oil painting
!generate cyberpunk city with neon lights, 4k, highly detailed
!generate watercolor landscape, mountains at sunset, soft colors
```

### Photography

```
!generate photorealistic cat, depth of field, studio lighting, 8k
!generate portrait, woman, golden hour lighting, dsl camera quality
!generate street photography, rainy day, bokeh, cinematic
```

### Fantasy

```
!generate dragon flying over mountains, epic fantasy art, detailed scales
!generate magical forest, glowing mushrooms, fireflies, night scene
!generate wizard's tower, dark fantasy, gothic architecture
```
