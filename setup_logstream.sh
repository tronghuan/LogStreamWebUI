#!/usr/bin/env bash
set -euo pipefail

# Backend
mkdir -p backend/app/routes
: > backend/app/__init__.py
: > backend/app/routes/__init__.py

cat > backend/app/main.py <<'EOF'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.websocket import websocket_endpoint
from app.routes.test_log import router as test_router

app = FastAPI(title="Log Stream Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(test_router)
app.add_api_websocket_route("/ws/logs", websocket_endpoint)
EOF

cat > backend/app/websocket.py <<'EOF'
from fastapi import WebSocket
import logging
import asyncio

active_connections = []

logger = logging.getLogger("log_stream")

class WebSocketHandler(logging.Handler):
    def emit(self, record):
        message = self.format(record)
        for ws in list(active_connections):
            try:
                asyncio.create_task(ws.send_text(message))
            except Exception:
                pass

ws_handler = WebSocketHandler()
ws_handler.setFormatter(logging.Formatter('%(asctime)s - %(levelname)s - %(message)s'))
logger.addHandler(ws_handler)
logger.setLevel(logging.INFO)

async def websocket_endpoint(websocket: WebSocket):
    await websocket.accept()
    active_connections.append(websocket)
    try:
        while True:
            await websocket.receive_text()  # keep alive
    except Exception:
        pass
    finally:
        if websocket in active_connections:
            active_connections.remove(websocket)
EOF

cat > backend/app/routes/test_log.py <<'EOF'
from fastapi import APIRouter
from app.websocket import logger

router = APIRouter()

@router.get("/test-log")
async def test_log():
    logger.info("Test log sent to WebSocket clients")
    print("Print statement also sent to WebSocket clients")
    return {"message": "Log sent!"}
EOF

cat > backend/requirements.txt <<'EOF'
fastapi
uvicorn[standard]
EOF

cat > backend/run.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
EOF
chmod +x backend/run.sh

# Frontend
mkdir -p frontend/src/components

cat > frontend/src/components/LogViewer.vue <<'EOF'
<script setup>
import { ref, onMounted, onUnmounted } from 'vue';

const logs = ref([]);
let socket;

onMounted(() => {
  socket = new WebSocket("ws://localhost:8000/ws/logs");

  socket.onmessage = (event) => {
    logs.value.push(event.data);
  };

  socket.onclose = () => {
    console.log("WebSocket closed");
  };
});

onUnmounted(() => {
  if (socket) socket.close();
});
</script>

<template>
  <div class="log-container">
    <h2>Real-time Logs</h2>
    <div v-for="(log, index) in logs" :key="index" class="log-line">
      {{ log }}
    </div>
  </div>
</template>

<style>
.log-container {
  background: #000;
  color: #0f0;
  padding: 10px;
  font-family: monospace;
  max-height: 400px;
  overflow-y: auto;
}
.log-line {
  white-space: pre-wrap;
}
</style>
EOF

cat > frontend/package.json <<'EOF'
{
  "name": "logstream-frontend",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "vue": "^3.4.0"
  },
  "devDependencies": {
    "vite": "^5.0.0",
    "@vitejs/plugin-vue": "^5.0.0"
  }
}
EOF

cat > frontend/vite.config.js <<'EOF'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  server: {
    port: 5173,
    strictPort: true
  }
})
EOF

cat > frontend/src/main.js <<'EOF'
import { createApp } from 'vue'
import LogViewer from './components/LogViewer.vue'
createApp(LogViewer).mount('#app')
EOF

cat > frontend/index.html <<'EOF'
<!doctype html>
<html>
  <head>
    <meta charset="UTF-8" />
    <title>Log Stream WebUI</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.js"></script>
  </body>
</html>
EOF

cat > README.md <<'EOF'
# LogStreamWebUI

## Backend
```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
./run.sh
EOF