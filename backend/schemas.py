from pydantic import BaseModel
from datetime import datetime

class EventCreate(BaseModel):
    title: str
    description: str | None = None
    location: str
    start_time: datetime
    category: str
    image_url: str | None = None

class EventResponse(BaseModel):
    id: int
    title: str
    description: str | None
    location: str
    start_time: datetime
    category: str
    image_url: str | None
    rsvp_count: int

    class Config:
        from_attributes = True

class RSVPResponse(BaseModel):
    message: str
    rsvp_count: int