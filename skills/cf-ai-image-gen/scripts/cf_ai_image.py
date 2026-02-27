#!/usr/bin/env python3
"""
Cloudflare Workers AI Image Generator
Generate and edit images using Flux 2 Klein 4B model
"""

import os
import sys
import base64
import json
import requests
from pathlib import Path

# Cloudflare Workers AI API Configuration
API_BASE = "https://api.cloudflare.com/client/v4/accounts"
ACCOUNT_ID = os.environ.get("CLOUDFLARE_ACCOUNT_ID", "")
API_TOKEN = os.environ.get("CLOUDFLARE_API_TOKEN", "")

# Flux 2 Klein 4B Model
MODEL = "@cf/black-forest-labs/flux-2-klein-4b"


def generate_image(prompt, width=512, height=512, steps=4):
    """Generate image from text prompt using Flux 2 Klein 4B"""
    
    if not ACCOUNT_ID or not API_TOKEN:
        return {"error": "CLOUDFLARE_ACCOUNT_ID or CLOUDFLARE_API_TOKEN not set"}
    
    url = f"{API_BASE}/{ACCOUNT_ID}/ai/run/{MODEL}"
    headers = {
        "Authorization": f"Bearer {API_TOKEN}"
    }
    
    # Build multipart form data
    form_data = {
        'prompt': prompt,
        'width': str(width),
        'height': str(height),
        'steps': str(steps)
    }
    
    # Send request
    response = requests.post(url, headers=headers, data=form_data)
    
    if response.status_code != 200:
        return {
            "error": f"API request failed: {response.status_code}",
            "details": response.text
        }
    
    result = response.json()
    
    # Check for errors
    if 'result' not in result or 'image' not in result['result']:
        return {
            "error": "Invalid response format",
            "details": result
        }
    
    return {
        "success": True,
        "image_base64": result['result']['image'],
        "prompt": prompt,
        "width": width,
        "height": height
    }


def edit_image(prompt, input_image_b64, width=512, height=512, steps=4):
    """Edit existing image using Flux 2 Klein 4B image-to-image"""
    
    if not ACCOUNT_ID or not API_TOKEN:
        return {"error": "CLOUDFLARE_ACCOUNT_ID or CLOUDFLARE_API_TOKEN not set"}
    
    if not input_image_b64:
        return {"error": "No input image provided"}
    
    url = f"{API_BASE}/{ACCOUNT_ID}/ai/run/{MODEL}"
    headers = {
        "Authorization": f"Bearer {API_TOKEN}"
    }
    
    # Prepare multipart form data with input image
    form_data = {
        'prompt': prompt,
        'image': input_image_b64,
        'width': str(width),
        'height': str(height),
        'steps': str(steps)
    }
    
    # Send request
    response = requests.post(url, headers=headers, data=form_data)
    
    if response.status_code != 200:
        return {
            "error": f"API request failed: {response.status_code}",
            "details": response.text
        }
    
    result = response.json()
    
    if 'result' not in result or 'image' not in result['result']:
        return {
            "error": "Invalid response format",
            "details": result
        }
    
    return {
        "success": True,
        "image_base64": result['result']['image'],
        "prompt": prompt,
        "width": width,
        "height": height
    }


def save_image(image_base64, output_path):
    """Save base64 image to file"""
    
    # Remove data URL prefix if present
    if image_base64.startswith('data:image/png;base64,'):
        image_base64 = image_base64.split(',', 1)[1]
    
    # Decode and save
    image_data = base64.b64decode(image_base64)
    
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    
    with open(output_path, 'wb') as f:
        f.write(image_data)
    
    return str(output_path)


def main():
    """CLI interface for image generation and editing"""
    
    if len(sys.argv) < 2:
        print("Usage:")
        print("  Generate: cf_ai_image.py generate \"your prompt here\" [steps]")
        print("  Edit:     cf_ai_image.py edit \"your prompt\" input_image.png [steps]")
        print("\nEnvironment variables required:")
        print("  CLOUDFLARE_ACCOUNT_ID - Your Cloudflare Account ID")
        print("  CLOUDFLARE_API_TOKEN - Your Cloudflare API Token")
        print("\nParameters:")
        print("  steps        - Number of inference steps (default: 4)")
        print("  width       - Image width in pixels (default: 512)")
        print("  height      - Image height in pixels (default: 512)")
        sys.exit(1)
    
    command = sys.argv[1].lower()
    
    # Parse optional parameters
    width = 512
    height = 512
    steps = 4
    
    if command == "generate":
        if len(sys.argv) < 3:
            print("Usage: cf_ai_image.py generate \"your prompt here\" [steps]")
            sys.exit(1)
        
        # Extract prompt (everything after command until a numeric argument)
        prompt_parts = []
        for arg in sys.argv[2:]:
            if arg.isdigit():
                steps = int(arg)
                break
            else:
                prompt_parts.append(arg)
        
        prompt = " ".join(prompt_parts)
        
        if not prompt:
            print("Error: No prompt provided")
            sys.exit(1)
        
        print(f"Generating image: {prompt}")
        print(f"Resolution: {width}x{height}, Steps: {steps}")
        
        result = generate_image(prompt, width, height, steps)
        
        if "error" in result:
            print(f"Error: {result['error']}")
            if 'details' in result:
                print(f"Details: {result['details']}")
            sys.exit(1)
        
        # Save image
        timestamp = int(time.time())
        output_path = f"output/generated_{timestamp}.png"
        saved = save_image(result['image_base64'], output_path)
        
        print(f"✓ Image saved: {saved}")
        print(f"  Prompt: {result['prompt']}")
        print(f"  Size: {result['width']}x{result['height']}")
    
    elif command == "edit":
        if len(sys.argv) < 4:
            print("Usage: cf_ai_image.py edit \"your prompt\" input_image.png [steps]")
            sys.exit(1)
        
        prompt = sys.argv[2]
        input_path = Path(sys.argv[3])
        
        if not input_path.exists():
            print(f"Error: Input image not found: {input_path}")
            sys.exit(1)
        
        # Parse steps if provided
        for arg in sys.argv[4:]:
            if arg.isdigit():
                steps = int(arg)
                break
        
        print(f"Editing image: {prompt}")
        print(f"Input image: {input_path}")
        print(f"Resolution: {width}x{height}, Steps: {steps}")
        
        # Read input image and convert to base64
        with open(input_path, 'rb') as f:
            input_image_b64 = base64.b64encode(f.read()).decode('utf-8')
        
        result = edit_image(prompt, input_image_b64, width, height, steps)
        
        if "error" in result:
            print(f"Error: {result['error']}")
            if 'details' in result:
                print(f"Details: {result['details']}")
            sys.exit(1)
        
        # Save edited image
        timestamp = int(time.time())
        output_path = f"output/edited_{timestamp}.png"
        saved = save_image(result['image_base64'], output_path)
        
        print(f"✓ Edited image saved: {saved}")
        print(f"  Prompt: {result['prompt']}")
        print(f"  Size: {result['width']}x{result['height']}")
    
    else:
        print(f"Unknown command: {command}")
        print("Available commands: generate, edit")
        sys.exit(1)


if __name__ == "__main__":
    import time
    main()
