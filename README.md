# Hype - Campus Event Discovery
## Event API Contract

An event returned by the API looks like this:

```json
{
  "id": 1,
  "title": "Spring Concert",
  "description": "Annual spring concert featuring student bands",
  "location": "University Quad",
  "start_time": "2023-10-26T20:00:00Z",
  "category": "Music",
  "image_url": "https://example.com/concert.jpg",
  "rsvp_count": 247
}
```

Conventions:
- `start_time` is ISO 8601 UTC (trailing `Z`). iOS parses with `ISO8601DateFormatter`.
- Field names are snake_case. iOS dev maps to camelCase in Swift `CodingKeys`.
- `rsvp_count` is computed on the backend from the `rsvps` table — not a column in `events`.