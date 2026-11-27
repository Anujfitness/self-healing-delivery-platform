import os, random, time
from flask import Flask, jsonify, request, Response
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)
VERSION = os.getenv("APP_VERSION", "dev")
ERROR_RATE = float(os.getenv("ERROR_RATE", "0"))  # chaos knob: 0.0 - 1.0

REQS = Counter("http_requests_total", "Total HTTP requests", ["method", "path", "status"])
LAT = Histogram("http_request_duration_seconds", "Request latency", ["path"],
                buckets=(0.01, 0.05, 0.1, 0.25, 0.5, 1, 2.5))

@app.before_request
def _start():
    request._t = time.time()

@app.after_request
def _record(resp):
    if request.path != "/metrics":
        LAT.labels(request.path).observe(time.time() - request._t)
        REQS.labels(request.method, request.path, resp.status_code).inc()
    return resp

@app.get("/")
def index():
    return jsonify(service="devops-app", version=VERSION)

@app.get("/healthz")
def healthz():
    return jsonify(status="ok")

@app.get("/work")
def work():
    time.sleep(random.uniform(0.01, 0.3))
    if random.random() < ERROR_RATE:
        return jsonify(error="simulated failure"), 500
    return jsonify(result="done")

@app.get("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
