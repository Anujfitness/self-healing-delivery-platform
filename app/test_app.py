from app import app

def test_health():
    r = app.test_client().get("/healthz")
    assert r.status_code == 200 and r.json["status"] == "ok"

def test_index_has_version():
    assert "version" in app.test_client().get("/").json

def test_metrics_exposed():
    c = app.test_client()
    c.get("/work")
    body = c.get("/metrics").get_data(as_text=True)
    assert "http_requests_total" in body
