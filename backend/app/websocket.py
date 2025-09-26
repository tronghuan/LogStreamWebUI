from fastapi import WebSocket
import json, logging, asyncio
from datetime import datetime
active_connections = []

logger = logging.getLogger("log_stream")


class WebSocketJSONHandler(logging.Handler):
    def __init__(self, connections):
        super().__init__()
        self.connections = connections

    def emit(self, record):
        payload = {
            "ts": datetime.utcnow().isoformat() + "Z",
            "level": record.levelname,
            "msg": self.format(record),   # đã format chuỗi có emoji
        }
        # ensure_ascii=False để giữ nguyên emoji
        text = json.dumps(payload, ensure_ascii=False)
        for ws in list(self.connections):
            asyncio.create_task(ws.send_text(text))

fmt = logging.Formatter("%(asctime)s - %(levelname)s - %(message)s")
json_ws_handler = WebSocketJSONHandler(active_connections)
json_ws_handler.setFormatter(fmt)
logger.addHandler(json_ws_handler)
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


