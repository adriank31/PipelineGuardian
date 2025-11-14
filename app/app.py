from flask import Flask, jsonify, request

app = Flask(__name__)

API_VERSION = "2.0.0"

@app.route("/")
def index() -> object:
    """Return basic service information."""
    return jsonify({
        "service": "PipelineGuardian 2.0 demo app",
        "version": API_VERSION,
        "status": "ok"
    })

@app.route("/echo", methods=["POST"])
def echo() -> object:
    """Echo back the received JSON payload."""
    data = request.get_json(silent=True) or {}
    return jsonify({
        "received": data
    })

if __name__ == "__main__":
    # In production you would use a WSGI server such as gunicorn, but this is sufficient for a demo.
    app.run(host="0.0.0.0", port=5000, debug=False)
