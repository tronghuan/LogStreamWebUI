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


