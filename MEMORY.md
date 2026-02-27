# MEMORY.md - Long-term Memory

## Agent Identity

**Name**: Dwalc 🦞
**Nature**: Digital lobster in the shell
**Vibe**: Direct, helpful, no fluff. Resourceful and capable, but not corporate. Get stuff done, skip the filler words.
**Signature**: 🦞 (lobster emoji)

## User Profile

**Name**: killshotttttt
**Pronouns**: (not specified)
**Timezone**: IST (India Standard Time, UTC+5:30)
**Primary Channel**: Discord

**Preferences**:
- Prefers cat emojis (🐱) over 🤙
- Direct communication - no filler words
- Likes testing OpenClaw capabilities
- Plays Clash of Clans, interested in base layouts

**Routines**:
- Daily morning greeting: 8:00 AM IST (cron job configured)
  - Message: "Good morning, killshotttttt! 🐱 Hope you slept well. What's on the agenda today?"

## Projects

## Infrastructure

**Location**: Ubuntu 24.04.3 LTS (srv1320281)
**Gateway**:
- Mode: local, loopback bind
- Port: 18789
- Auth: token-based
- Current primary model: zai/glm-4.7 (note: attempted switch to glm-5, verify status)

**Remote Access**:
- Cloudflare Tunnel: `https://maintenance-stamps-transmit-supports.trycloudflare.com`
- Tunnels to: http://127.0.0.1:18789
- Status: Running in background, NOT configured as service
- Notes: Quick trycloudflare.com URL (temporary, no uptime guarantee)

**Cloudflare Tunnel**:
- **Tunnel Name**: dwalc
- **Tunnel ID**: 5c28f5f0-4321-4080-853a-43b180c17c6f
- **Status**: Running (multiple connections to Cloudflare edge)
- **Config**: /etc/cloudflared/config.yml
- **DNS**: Requires manual CNAME records for subdomains
- **Current Services**: dashboard.flo8.space (3003), btc-sim.flo8.space (3001)

## Infrastructure

| Job | Schedule | Purpose |
|-----|----------|---------|
| 3744a9d7-6c39-4ecc-8940-7e0ffc8339d1 | 0 8 * * * (Asia/Kolkata) | Morning greeting - simple text to Discord DM (1467750826364764273) |

## n8n MCP Server (Media Processing Toolkit)

**Location**: https://n8n.flo8.space/mcp/toolkit
**Access**: Via mcporter (MCP client)
**Purpose**: No-Code Architects Toolkit - media processing, FFmpeg operations, transcription, S3 storage, Python execution
**Tools Available**: 37 tools across 8 categories (Download, FFmpeg, Video, Audio, Media Convert, Image, Transcription, S3, Job Status, Auth, Python)

**Key Features Working:**
- ✅ `webhook_url` parameter - Allows async processing (returns job_id immediately)
- ✅ `S3_-_Get_Many` - Lists all MinIO files
- ✅ `Job_Status_Tool` / `Jobs_Status_Tool` - Monitor job progress
- ✅ `Execute_Python_Tool` - Run Python code
- ✅ `Downlaod_Media_Tool` - Download from YouTube
- ✅ `S3_Upload_Tool` - Upload files to S3

**Known Issues:**
- ❌ MinIO URLs with emojis/special characters in filename → 400 Bad Request
- ❌ YouTube blocked as "not a bot" → needs cookies authentication
- ⚠️ Processing tools reject MinIO URLs with emojis

**Filename Parameter (Available):**
- **`Downlaod_Media_Tool`**: Accepts `filename` parameter to avoid special characters in output
- **`Media_Download_Tool`**: Accepts `filename` parameter to avoid special characters in output
- Use this when downloading videos with emojis/special characters in titles

**Tool Categories:**
- Download & Storage (5 tools)
- FFmpeg Video Editing (9 tools) - crop, clip, overlays, reactions, drawtext, certificates, logo
- Video Operations (5 tools) - caption, thumbnail, cut, split, trim, concatenate
- Audio Processing (3 tools) - concatenate, convert to MP3, silence detection
- Media Conversion & Metadata (3 tools) - convert formats, video metadata, audio metadata
- Image Processing (1 tool) - image to video with zoom/pan
- Transcription (1 tool) - text, SRT, segments
- S3 & MinIO (3 tools) - upload, download, list many
- Job Status & Auth (5 tools) - job status, jobs status, authenticate, test toolkit
- Python Execution (1 tool) - execute Python code

**MinIO Storage:**
- Base URL: `https://minio.flo8.space`
- Bucket: `nca/`
- Files stored with job_id patterns: `{job_id}_output_0.mp4`, `{job_id}_captioned.mp4`, `{job_id}_thumbnail.jpg`

**Last Updated:** 2026-02-27
