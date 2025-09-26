from fastapi import APIRouter
from app.websocket import logger

router = APIRouter()

@router.get("/test-log")
async def test_log():
    logger.info("Test log sent to WebSocket clients")
    print("Print statement also sent to WebSocket clients")
    return {"message": "Log sent!"}
