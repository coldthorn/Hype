from fastapi import FastAPI

app = FastAPI(title="Hype API")

@app.get("/health")
def health():
    return {"status": "ok"}
