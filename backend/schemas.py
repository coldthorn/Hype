from pydantic import BaseModel, Field, field_validator
from datetime import datetime


class EventCreate(BaseModel):
    title: str = Field(min_length=3, max_length=120)
    description: str | None = None
    location: str = Field(min_length=2, max_length=200)
    start_time: datetime
    category: str
    image_url: str | None = None

    @field_validator("start_time")
    @classmethod
    def must_be_future(cls, v: datetime) -> datetime:
        if v < datetime.now(v.tzinfo):
            raise ValueError("start_time must be in the future")
        return v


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


class UserCreate(BaseModel):
    email: str
    password: str
    display_name: str


class UserResponse(BaseModel):
    id: int
    email: str
    display_name: str | None

    class Config:
        from_attributes = True


class Token(BaseModel):
    access_token: str
    token_type: str