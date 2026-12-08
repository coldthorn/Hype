# Hype — Campus Event Discovery

A hyper-local iOS app that aggregates every event happening on and around a college campus into a single, personalized feed. Browse events, search by keyword, RSVP with one tap, and create your own events — all backed by a live cloud database.

**Live backend:** https://hype-api-hy2r.onrender.com
**API docs:** https://hype-api-hy2r.onrender.com/docs
**Platform:** iOS 17+ (SwiftUI)
**Backend:** Python 3.14 + FastAPI
**Database:** PostgreSQL (Supabase)

## Features
- **Feed** — scrollable cards of upcoming events with category-colored gradients, dates, locations, attendee counts, and one-tap RSVP
- **Search** — live filtering across all events by title
- **RSVP** — one-tap toggle with real-time attendee count updates
- **Create Event** — modal form with validation, posts directly to the cloud database
- **My Events** — per-user list of RSVP'd events
- **Profile** — account info, interest picker, sign out
- **JWT authentication** — tokens issued by the backend, stored on-device, attached to every authenticated request


## Repository Structure
```
Hype/
├── backend/
│   ├── main.py              # FastAPI app entry point
│   ├── auth.py              # JWT, bcrypt, get_current_user dependency
│   ├── database.py          # SQLAlchemy engine + session
│   ├── models.py            # User, Event, RSVP models
│   ├── schemas.py           # Pydantic request/response models
│   ├── seed.py              # Seed script (inserts 3 sample events)
│   ├── requirements.txt     # Python dependencies
│   └── routers/
│       ├── auth.py          # /auth/signup, /auth/login, /auth/me
│       └── events.py        # /events CRUD, /events/mine, /events/{id}/rsvp
│
└── ios/
    └── Hype/
        ├── Hype.xcodeproj
        └── Hype/
            ├── HypeApp.swift
            ├── Models/
            │   ├── Event.swift
            │   └── SampleEvents.swift
            ├── Networking/
            │   └── APIClient.swift
            └── Views/
                ├── ContentView.swift
                ├── FeedView.swift
                ├── EventCardView.swift
                ├── CreateEventView.swift
                ├── MyEventsView.swift
                └── ProfileView.swift
```

## Prerequisites

**Backend:**
- Python 3.13 or 3.14 (3.14.3 recommended)
- A Supabase account (free tier is fine) — [supabase.com](https://supabase.com)
- A Render account for deployment (free tier is fine) — [render.com](https://render.com)

**iOS:**
- macOS with Xcode 15 or later
- iOS 17+ simulator or device

## Backend Setup
### 1. Clone the repository

```bash
git clone https://github.com/coldthorn/Hype.git
cd Hype
```

### 2. Create a virtual environment

**Mac/Linux:**
```bash
python3 -m venv .venv
source .venv/bin/activate
```

**Windows (PowerShell):**
```powershell
py -3.14 -m venv .venv
.\.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 4. Create a Supabase database

1. Sign in at [supabase.com](https://supabase.com) and click **New Project**.
2. Choose a name (e.g., `hype`), a strong database password, and a region.
3. Wait ~2 minutes for provisioning.
4. Click **Connect** at the top of the dashboard.
5. Copy the **Session pooler** connection string (not Direct — the pooler works on networks without IPv6).
6. It looks like:
   ```
   postgresql://postgres.abcdefgh:[YOUR-PASSWORD]@aws-0-us-east-1.pooler.supabase.com:5432/postgres
   ```
7. Replace `[YOUR-PASSWORD]` with your actual database password.

### 5. Configure environment variables

Create `backend/.env`:

```
DATABASE_URL=postgresql://postgres.abcdefgh:[YOUR-PASSWORD]@aws-0-us-east-1.pooler.supabase.com:5432/postgres
SECRET_KEY=your-random-secret-key-change-this-in-production
```

> **SECRET_KEY** is used to sign JWTs. Use a long random string in production — for local dev, anything is fine. Generate one with `python -c "import secrets; print(secrets.token_hex(32))"`.

**Important:** `.env` must be listed in `.gitignore`. It contains your database password and should never be committed.

### 6. Create tables and seed data

```bash
python seed.py
```

Expected output:
```
Seeded 3 events.
```

Verify in Supabase → **Table Editor** — you should see `users`, `events`, and `rsvps` tables, with 3 rows in `events`.

### 7. Run the backend locally

```bash
uvicorn main:app --reload --port 8000
```

Open **http://127.0.0.1:8000/docs** — FastAPI's interactive API docs should load with all endpoints listed.

**Test the backend:**
1. Expand `POST /auth/signup`, click **Try it out**, paste:
   ```json
   {
     "email": "demo@hype.app",
     "display_name": "Demo Student",
     "password": "demo1234"
   }
   ```
   Click **Execute**. Copy the `access_token` from the response.
2. Click **Authorize** at the top, paste `Bearer <your-token>`, click **Authorize**.
3. Test `POST /events/1/rsvp` → should return `{"message": "RSVP confirmed", "rsvp_count": 1}`.

## Backend Deployment (Render)
The backend is deployed at **https://hype-api-hy2r.onrender.com**. To deploy your own copy:

1. Push your code to GitHub.
2. Sign in to [render.com](https://render.com) and click **New → Web Service**.
3. Connect your GitHub repository.
4. Configure:
   - **Name:** `hype-api` (or any name)
   - **Root Directory:** `backend`
   - **Runtime:** `Python 3`
   - **Build Command:** `pip install -r requirements.txt`
   - **Start Command:** `uvicorn main:app --host 0.0.0.0 --port $PORT`
   - **Instance Type:** Free
5. Under **Environment Variables**, add:
   - `DATABASE_URL` → your Supabase connection string
   - `SECRET_KEY` → a long random string
6. Click **Create Web Service**. Wait 2–3 minutes for the deploy.

**Note on the free tier:** Render services sleep after 15 minutes of inactivity. The first request after a sleep takes 30–45 seconds to wake. Warm the server before demos by visiting `https://your-app.onrender.com/health`.

## iOS Setup
### 1. Open the project

```bash
open ios/Hype/Hype.xcodeproj
```
Or in Xcode: **File → Open** → navigate to `ios/Hype/Hype.xcodeproj`.

### 2. Configure the backend URL
Open `ios/Hype/Hype/Networking/APIClient.swift` and update the `baseURL`:

```swift
private let baseURL = "https://hype-api-hy2r.onrender.com"
```
Replace with your own Render URL if you deployed separately. **No trailing slash, no `/docs`.**

### 3. Configure the demo credentials
The app auto-logs in on first launch using the credentials in `APIClient.ensureLoggedIn()`:

```swift
func ensureLoggedIn() async throws {
    if !demoToken.isEmpty { return }
    let token = try await login(email: "demo1@hype.app", password: "demo1234")
    demoToken = token
}
```
These credentials must match an existing user in your database. Create the user via `/docs → POST /auth/signup` or via the app's signup flow (if you add one later).

### 4. Select a simulator and run
In Xcode's toolbar, choose an iPhone simulator (iPhone 15 or later recommended). Press **Cmd+R** (or click the ▶ button). The simulator launches, the app logs in, fetches events, and shows the feed.

**Expected behavior:**
- Feed loads within 2–3 seconds (add 30s if Render was asleep)
- Four event cards with category-colored gradient headers
- Tapping RSVP increments the count
- Tapping `+` opens the Create Event form
- Bottom tab bar switches between Feed, Map, My Events, and Profile

## Running the App End-to-End

To verify everything is working:
1. **Backend is running** — `uvicorn main:app --reload --port 8000` (local) or the Render URL is live.
2. **iOS app is running** — Cmd+R in Xcode.
3. **Feed loads** — you see at least 3 events.
4. **RSVP works** — tap RSVP on an event, watch the count increment.
5. **Search works** — type a partial event title in the search bar, watch the feed filter.
6. **Create Event works** — tap `+`, fill in Title and Location, tap Post, watch the new event appear in the feed.
7. **My Events** — switch tabs, verify the event you RSVP'd to appears.
8. **Supabase** — open the Table Editor, verify the new event and RSVP are in the database.

## API Reference

**Base URL (deployed):** `https://hype-api-hy2r.onrender.com`

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| GET | `/health` | ❌ | Server health check (used for warm-up) |
| GET | `/events` | ❌ | List all events (supports `?search=` query) |
| GET | `/events/{id}` | ❌ | Get a single event by ID |
| GET | `/events/mine` | ✅ | List events the current user has RSVP'd to |
| POST | `/events` | ✅ | Create a new event (validates future date) |
| POST | `/events/{id}/rsvp` | ✅ | Toggle RSVP (creates or deletes) |
| POST | `/auth/signup` | ❌ | Create a user, returns JWT |
| POST | `/auth/login` | ❌ | Log in with email + password, returns JWT |
| GET | `/auth/me` | ✅ | Get current user info |

**Event schema (JSON):**
```json
{
  "id": 1,
  "title": "Spring Concert",
  "description": "Annual show",
  "location": "University Quad",
  "start_time": "2026-12-04T09:55:56.741161",
  "category": "Music",
  "image_url": null,
  "rsvp_count": 1
}
```

**Note on `start_time`:** The backend emits dates as ISO 8601 without a timezone suffix (`"2026-12-04T09:55:56.741161"`). The iOS `APIClient` decoder handles both this format and ISO 8601 with `Z`. If you extend the backend, consider emitting `Z`-suffixed dates for full ISO 8601 compliance.

## Tech Stack
| Layer | Technology | Version |
|---|---|---|
| iOS | Swift + SwiftUI | Swift 5.9+, iOS 17+ |
| Backend | Python + FastAPI | Python 3.14.3, FastAPI 0.165.1 |
| Database | PostgreSQL (Supabase) | PostgreSQL 15 |
| Auth | JWT (python-jose) + bcrypt | python-jose 3.5.0, bcrypt 5.1.0 |
| Hosting | Render | Free tier |
| Networking | URLSession + async/await | iOS built-in |

## Known Limitations
- **No debouncing on search** — every keystroke fires a network request.
- **No offline mode** — the feed requires a live network connection.
- **No pagination** — `GET /events` returns all events (fine for the MVP's 10 events, not for thousands).
- **No login screen** — credentials are hardcoded in `APIClient.ensureLoggedIn()` for demo purposes. A real production app needs a `LoginView`.
- **No rate limiting** — `POST /auth/login` accepts unlimited attempts.
- **`SECRET_KEY` fallback** — if the environment variable isn't set, `auth.py` falls back to `"dev-secret-change-in-production"`. A production app should refuse to start without a real secret.
- **Map tab is a placeholder** — MapKit integration was deferred to V2.

## Roadmap (V2)
- Map view of nearby events (MapKit)
- Friends and social graph — see who else is attending
- Push notifications for RSVP'd events
- Club/organizer accounts (post as an organization, not a person)
- Proper `LoginView` with signup flow
- Location autocomplete against campus buildings
- Search debouncing
- Backend pagination
- Date format standardization (ISO 8601 UTC everywhere)
- Rate limiting on auth endpoints
