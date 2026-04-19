# HermesKB - iOS Knowledge Base & Terminal for Hermes

An iOS app to browse your Hermes knowledge base (like Obsidian) and interact with the Hermes server via terminal.

## Architecture

```
┌─────────────────┐         HTTPS/HTTP         ┌─────────────────────┐
│   iOS App       │ ◄──────────────────────►   │  FastAPI Server     │
│   (SwiftUI)     │                            │  (on VPS/server)    │
│                 │                            │                     │
│  ┌───────────┐  │     ┌──────────────┐       │  ┌───────────────┐  │
│  │ KB Browser│  │     │ API Service  │       │  │ kb_api_server │  │
│  │ (Obsidian)│  │     │ (HTTP Client)│       │  │   .py         │  │
│  └───────────┘  │     └──────────────┘       │  └───────────────┘  │
│  ┌───────────┐  │                            │  ┌───────────────┐  │
│  │ Terminal  │  │                            │  │ ~/.hermes/    │  │
│  └───────────┘  │                            │  │  skills/      │  │
│  ┌───────────┐  │                            │  │  sessions/    │  │
│  │ Sessions  │  │                            │  │  memories/    │  │
│  └───────────┘  │                            │  └───────────────┘  │
└─────────────────┘                            └─────────────────────┘
```

## Features

- **Knowledge Browser**: Browse skills directory like Obsidian (tree view, file content, search)
- **Terminal**: Execute commands on the Hermes server
- **Sessions**: Browse past conversation history
- **Markdown Rendering**: View skill files with formatted content
- **Search**: Full-text search across all knowledge files

## Quick Start

### 1. Start the API Server

```bash
# On your Hermes server
cd ~/.hermes

# Set a secure token (IMPORTANT: change this!)
export HERMES_API_TOKEN="your-secure-token-here"

# Install dependencies
pip install fastapi uvicorn pyyaml

# Start the server
python3 kb_api_server.py
```

Or use the provided script:
```bash
chmod +x ~/hermes-ios/start_kb_api.sh
~/hermes-ios/start_kb_api.sh
```

The server runs on `0.0.0.0:8765` by default.

### 2. Set Up the iOS App in Xcode

1. Open Xcode on your Mac
2. Create a new iOS App project:
   - Product Name: `HermesKB`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum iOS: 17.0

3. Copy all `.swift` files from `HermesKB/` into your Xcode project:
   ```
   Models/KBModels.swift
   Services/KBAPIService.swift
   ViewModels/ViewModels.swift
   ViewModels/SettingsStore.swift
   Views/ContentView.swift
   ```

4. In `ContentView.swift`, ensure `HermesKBApp` is set as the `@main` struct.

5. Build and run on your iPhone/iPad.

### 3. Configure the App

1. Open the app on your iPhone
2. Go to Settings tab
3. Enter your server URL: `http://YOUR_SERVER_IP:8765`
4. Enter your API token
5. Tap "Test Connection"

## Production Deployment

### Nginx Reverse Proxy (Recommended)

```nginx
server {
    listen 443 ssl http2;
    server_name hermes-kb.example.com;

    ssl_certificate /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:8765;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### systemd Service

```ini
[Unit]
Description=Hermes KB API Server
After=network.target

[Service]
Type=simple
User=hermes
WorkingDirectory=/home/hermes/.hermes
Environment="HERMES_API_TOKEN=your-secure-token"
ExecStart=/usr/bin/python3 /home/hermes/.hermes/kb_api_server.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/kb/tree` | Get knowledge base file tree |
| GET | `/api/kb/file?path=` | Get file content |
| POST | `/api/kb/search` | Search files |
| GET | `/api/kb/sessions` | List sessions |
| GET | `/api/kb/status` | Server status |
| POST | `/api/terminal` | Execute command |

All endpoints require `x-token` header.

## Security Notes

- Always use HTTPS in production
- Use a strong, unique API token
- Consider adding IP whitelisting
- The API gives shell access — secure it properly

## File Structure

```
HermesKB/
├── Models/
│   └── KBModels.swift        # Data models
├── Services/
│   └── KBAPIService.swift    # HTTP API client
├── ViewModels/
│   ├── ViewModels.swift      # View model classes
│   └── SettingsStore.swift   # App settings
├── Views/
│   └── ContentView.swift     # All UI views
├── start_kb_api.sh           # Server startup script
└── README.md                 # This file
```
