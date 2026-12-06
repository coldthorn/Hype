from fastapi import APIRouter, Depends, Query, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import Optional
from database import SessionLocal
import models, schemas

router = APIRouter(prefix="/events", tags=["events"])


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


@router.get("/", response_model=list[schemas.EventResponse])
def list_events(
    search: Optional[str] = Query(None),
    db: Session = Depends(get_db),
):
    query = db.query(
        models.Event,
        func.count(models.RSVP.id).label("rsvp_count"),
    ).outerjoin(models.RSVP, models.RSVP.event_id == models.Event.id)

    if search:
        query = query.filter(models.Event.title.ilike(f"%{search}%"))

    results = query.group_by(models.Event.id).order_by(models.Event.start_time).all()

    return [
        schemas.EventResponse(
            id=e.id,
            title=e.title,
            description=e.description,
            location=e.location,
            start_time=e.start_time,
            category=e.category,
            image_url=e.image_url,
            rsvp_count=count,
        )
        for e, count in results
    ]


@router.post("/", response_model=schemas.EventResponse, status_code=201)
def create_event(payload: schemas.EventCreate, db: Session = Depends(get_db)):
    new_event = models.Event(
        title=payload.title,
        description=payload.description,
        location=payload.location,
        start_time=payload.start_time,
        category=payload.category,
        image_url=payload.image_url,
    )
    db.add(new_event)
    db.commit()
    db.refresh(new_event)

    return schemas.EventResponse(
        id=new_event.id,
        title=new_event.title,
        description=new_event.description,
        location=new_event.location,
        start_time=new_event.start_time,
        category=new_event.category,
        image_url=new_event.image_url,
        rsvp_count=0,
    )


@router.post("/{event_id}/rsvp", response_model=schemas.RSVPResponse)
def rsvp_event(event_id: int, db: Session = Depends(get_db)):
    # Check if the event exists
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    existing = db.query(models.RSVP).filter(
        models.RSVP.event_id == event_id,
        models.RSVP.user_id == 1,
    ).first()

    if existing:
        db.delete(existing)
        db.commit()
        message = "RSVP cancelled"
    else:
        user = db.query(models.User).filter(models.User.id == 1).first()
        if not user:
            db.add(models.User(id=1, email="demo@hype.app", display_name="Demo User"))
            db.commit()
        db.add(models.RSVP(user_id=1, event_id=event_id))
        db.commit()
        message = "RSVP confirmed"

    count = db.query(models.RSVP).filter(models.RSVP.event_id == event_id).count()
    return schemas.RSVPResponse(message=message, rsvp_count=count)