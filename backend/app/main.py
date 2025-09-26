from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.websocket import websocket_endpoint
from app.routes.test_log import router as test_router
from app.routes.demo_etl import router as demo_etl_router
app = FastAPI(title="Log Stream Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(test_router)
app.include_router(demo_etl_router)
app.add_api_websocket_route("/ws/logs", websocket_endpoint)
