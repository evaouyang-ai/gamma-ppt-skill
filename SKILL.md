---
name: gamma-ppt
description: Generate professional presentations via Gamma.app API. Use when creating PPT/PDF from text content, outlines, or documents. Handles API calls, export, and delivery to Discord/messaging.
---

# Gamma PPT Generator

Generate presentations using Gamma.app's API with automatic PPTX/PDF export.

## Credentials

```bash
cat ~/.config/gamma/credentials.json
# Returns: { "api_key": "..." }
```

## Quick Start

```bash
# Generate with export
curl -X POST "https://public-api.gamma.app/v1.0/generations" \
  -H "X-API-KEY: $GAMMA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "inputText": "Your content here",
    "format": "presentation",
    "textMode": "preserve",
    "numCards": 30,
    "exportAs": "pptx"
  }'
```

## API Parameters

| Parameter | Values | Notes |
|-----------|--------|-------|
| `format` | `presentation`, `document`, `webpage` | Use `presentation` for PPT |
| `textMode` | `preserve`, `rewrite` | `preserve` keeps your structure |
| `numCards` | 1-100 | Number of slides |
| `exportAs` | `pptx`, `pdf`, `null` | Include for direct download URL |

## Response (Async)

Generation is asynchronous. Initial POST returns:
```json
{ "generationId": "abc123" }
```

Poll `GET /v1.0/generations/{id}` until `status: "completed"`:
```json
{
  "generationId": "abc123",
  "status": "completed",
  "url": "https://gamma.app/docs/abc123",
  "exportUrl": "https://assets.api.gamma.app/export/pptx/..."
}
```

## Helper Script

Use `scripts/generate.sh` for automatic polling:

```bash
# From file
./scripts/generate.sh content.md 30 pptx

# From stdin
echo "# My PPT\n## Slide 1\n- Point" | ./scripts/generate.sh - 5 pdf
```

Output: JSON with `url` and `exportUrl` when complete.

## Manual Workflow

1. **Prepare content** — Structure as outline/markdown with `##` headings
2. **POST** to start generation
3. **Poll** GET until `status: "completed"` (typically 30-120s)
4. **Deliver** — Send `exportUrl` (large files exceed Discord 25MB limit)

## Tips

- **Page Setup**: Use "Traditional 16:9" in Gamma editor for consistent sizing
- **Images**: Gamma auto-generates images; for custom images, edit in web UI
- **Large content**: Break into sections with `##` headings for better slide breaks
- **Chinese content**: Works well; Gamma handles CJK fonts properly

## Common Issues

- **Export timeout**: Large presentations may take 30-60s to export; `exportUrl` appears when ready
- **Missing exportUrl**: Ensure `exportAs` is in request body (not query param)
