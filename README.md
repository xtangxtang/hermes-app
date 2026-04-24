# HermesKB - Hermes Knowledge Base Client

Clients for browsing and interacting with the Hermes knowledge base from iOS and web browsers.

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
┌─────────────────┐         HTTP
│   Web App       │ ◄──────────────────────►   (same server)
│   (Vue 3+Vite)  │
│                 │
│  ┌───────────┐  │
│  │ KB Browser│  │
│  └───────────┘  │
│  ┌───────────┐  │
│  │ Terminal  │  │
│  └───────────┘  │
│  ┌───────────┐  │
│  │ Sessions  │  │
│  └───────────┘  │
└─────────────────┘
```

## Features

| Feature | iOS (SwiftUI) | Web (Vue 3) |
|---------|---------------|-------------|
| Knowledge Browser | Tree view, file content | Tree view, file content |
| Markdown | Basic parser | Full GFM (marked.js) |
| Terminal | Yes | Yes |
| Sessions | Yes | Yes |
| Platforms | iOS 17+ | Any browser (desktop + mobile) |
| Edit/Save | No | No (future) |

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

### 2. iOS App Setup

1. Open Xcode on your Mac
2. Create a new iOS App project:
   - Product Name: `HermesKB`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum iOS: 17.0

3. Copy all `.swift` files from `HermesKB/` into your Xcode project:
   ```
   HermesKB/Models/KBModels.swift
   HermesKB/Services/KBAPIService.swift
   HermesKB/ViewModels/ViewModels.swift
   HermesKB/ViewModels/SettingsStore.swift
   HermesKB/Views/ContentView.swift
   ```

4. In `ContentView.swift`, ensure `HermesKBApp` is set as the `@main` struct.

5. Build and run on your iPhone/iPad.

### 3. Web App Setup

```bash
cd web
npm install
npm run dev
```

Open `http://localhost:5173` in your browser. For production:

```bash
npm run build
# Serve the dist/ folder with any static file server
```

### 4. Configure the App

1. Open the app on your iPhone or browser
2. Go to Settings tab
3. Enter your server URL: `http://YOUR_SERVER_IP:8765`
4. Enter your API token
5. Tap/Click "Test Connection"

## Production Deployment

### Web App with Nginx Reverse Proxy

```nginx
server {
    listen 443 ssl http2;
    server_name hermes-kb.example.com;

    ssl_certificate /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

    # Web frontend
    root /path/to/hermes-ios/web/dist;
    index index.html;

    # API backend
    location /api/ {
        proxy_pass http://127.0.0.1:8765;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # SPA fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

### API systemd Service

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
| GET | `/api/status` | Server status |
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
│   └── KBModels.swift        # iOS data models
├── Services/
│   └── KBAPIService.swift    # iOS HTTP API client
├── ViewModels/
│   ├── ViewModels.swift      # iOS view model classes
│   └── SettingsStore.swift   # iOS app settings
├── Views/
│   └── ContentView.swift     # iOS all UI views
├── start_kb_api.sh           # Server startup script
├── README.md                 # This file
└── web/                      # Web frontend
    ├── index.html
    ├── vite.config.js
    └── src/
        ├── api.js            # Web API client
        ├── stores/           # Pinia stores
        ├── views/            # Page components
        ├── components/       # Reusable components
        └── styles/           # Global styles
```
