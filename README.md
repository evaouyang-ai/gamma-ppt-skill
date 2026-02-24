# gamma-ppt

OpenClaw skill for generating professional presentations via Gamma.app API.

## Features
- Async generation with automatic polling
- Direct PPTX/PDF export URLs
- Works with Chinese and English content

## Installation

Copy the `gamma-ppt` folder to your OpenClaw skills directory:
```bash
cp -r gamma-ppt ~/.openclaw/workspace/skills/
```

## Setup

Create credentials file:
```bash
mkdir -p ~/.config/gamma
echo '{"api_key": "your-gamma-api-key"}' > ~/.config/gamma/credentials.json
```

Get your API key from [gamma.app](https://gamma.app) settings.

## Usage

```bash
# Generate from file
./scripts/generate.sh content.md 30 pptx

# From stdin
echo "# Title\n## Slide 1\n- Point" | ./scripts/generate.sh - 10 pdf
```

## Output

Returns JSON with:
- `gammaUrl` — Online editor link
- `exportUrl` — Direct download URL

## License

MIT
