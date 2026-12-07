from fastapi import APIRouter, Depends, Query, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import Optional
from auth import get_current_user, get_db
import models, schemas

router = APIRouter(prefix="/events", tags=["events"])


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
            id=e.id, title=e.title, description=e.description,
            location=e.location, start_time=e.start_time,
            category=e.category, image_url=e.image_url,
            rsvp_count=count,
        )
        for e, count in results
    ]


@router.post("/", response_model=schemas.EventResponse, status_code=201)
def create_event(
    payload: schemas.EventCreate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user),
):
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
        id=new_event.id, title=new_event.title,
        description=new_event.description, location=new_event.location,
        start_time=new_event.start_time, category=new_event.category,
        image_url=new_event.image_url, rsvp_count=0,
    )


# ⚠️ IMPORTANT: /mine MUST be defined before /{event_id}
@router.get("/mine", response_model=list[schemas.EventResponse])
def my_rsvps(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user),
):
    results = db.query(
        models.Event,
        func.count(models.RSVP.id).label("rsvp_count"),
    ).join(
        models.RSVP, models.RSVP.event_id == models.Event.id
    ).filter(
        models.RSVP.user_id == current_user.id
    ).group_by(
        models.Event.id
    ).order_by(
        models.Event.start_time
    ).all()

    return [
        schemas.EventResponse(
            id=e.id, title=e.title, description=e.description,
            location=e.location, start_time=e.start_time,
            category=e.category, image_url=e.image_url,
            rsvp_count=count,
        )
        for e, count in results
    ]


@router.post("/{event_id}/rsvp", response_model=schemas.RSVPResponse)
def rsvp_event(
    event_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user),
):
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    existing = db.query(models.RSVP).filter(
        models.RSVP.event_id == event_id,
        models.RSVP.user_id == current_user.id,
    ).first()

    if existing:
        db.delete(existing)
        db.commit()
        message = "RSVP cancelled"
    else:
        db.add(models.RSVP(user_id=current_user.id, event_id=event_id))
        db.commit()
        message = "RSVP confirmed"

    count = db.query(models.RSVP).filter(models.RSVP.event_id == event_id).count()
    return schemas.RSVPResponse(message=message, rsvp_count=count)


# ⚠️ IMPORTANT: /{event_id} MUST be the LAST route in this router
@router.get("/{event_id}", response_model=schemas.EventResponse)
def get_event(event_id: int, db: Session = Depends(get_db)):
    result = db.query(
        models.Event,
        func.count(models.RSVP.id).label("rsvp_count"),
    ).outerjoin(
        models.RSVP, models.RSVP.event_id == models.Event.id
    ).filter(
        models.Event.id == event_id
    ).group_by(models.Event.id).first()

    if not result:
        raise HTTPException(status_code=404, detail="Event not found")
    e, count = result
    return schemas.EventResponse(
        id=e.id, title=e.title, description=e.description,
        location=e.location, start_time=e.start_time,
        category=e.category, image_url=e.image_url, rsvp_count=count,
    )