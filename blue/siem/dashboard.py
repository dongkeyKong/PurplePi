from flask import Flask, render_template_string, jsonify
import os
import json

app = Flask(__name__)

EVE_LOG = "/var/log/suricata/eve.json"
FAST_LOG = "/var/log/suricata/fast.log"

HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>Blue Team Threat Stream - Pi CyberLab</title>
    <meta http-equiv="refresh" content="3">
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, monospace; background: #0b0f19; color: #c9d1d9; margin: 0; padding: 25px; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #238636; padding-bottom: 15px; }
        .title { font-size: 24px; color: #58a6ff; font-weight: bold; }
        .badge { background: #238636; color: #fff; padding: 5px 12px; border-radius: 12px; font-size: 12px; }
        .card { background: #161b22; border: 1px solid #30363d; border-radius: 8px; margin-top: 20px; padding: 15px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; font-size: 14px; }
        th { text-align: left; padding: 10px; background: #21262d; color: #8b949e; border-bottom: 1px solid #30363d; }
        td { padding: 10px; border-bottom: 1px solid #21262d; }
        .alert-row { color: #f85149; font-weight: 600; }
        .recon-row { color: #d29922; }
        .exploit-row { color: #ff7b72; background: rgba(248, 81, 73, 0.1); }
    </style>
</head>
<body>
    <div class="header">
        <div class="title">🛡️ Blue Team Live SOC Dashboard (Raspberry Pi)</div>
        <div class="badge">● LIVE SENSOR ACTIVE</div>
    </div>

    <div class="card">
        <h3>Live Threat Detection Stream (Suricata EVE / Fast Log)</h3>
        <table>
            <thead>
                <tr>
                    <th>Timestamp</th>
                    <th>Alert Signature</th>
                    <th>Source IP (Red)</th>
                    <th>Target IP (Blue)</th>
                </tr>
            </thead>
            <tbody>
                {% if alerts %}
                    {% for a in alerts %}
                    <tr class="alert-row">
                        <td>{{ a.time }}</td>
                        <td>{{ a.msg }}</td>
                        <td>{{ a.src }}</td>
                        <td>{{ a.dest }}</td>
                    </tr>
                    {% endfor %}
                {% else %}
                    <tr>
                        <td colspan="4" style="color: #8b949e; text-align: center; padding: 30px;">
                            No malicious traffic detected yet. Run attacks from Red Team terminal (http://&lt;pi-ip&gt;:7681) to see alerts!
                        </td>
                    </tr>
                {% endif %}
            </tbody>
        </table>
    </div>
</body>
</html>
"""

def get_alerts():
    alerts = []
    if os.path.exists(EVE_LOG):
        try:
            with open(EVE_LOG, "r") as f:
                lines = f.readlines()[-30:] # Last 30 alerts
                for line in reversed(lines):
                    data = json.loads(line.strip())
                    if data.get("event_type") == "alert":
                        alerts.append({
                            "time": data.get("timestamp", "").split(".")[0],
                            "msg": data.get("alert", {}).get("signature", "Alert"),
                            "src": f"{data.get('src_ip')}:{data.get('src_port')}",
                            "dest": f"{data.get('dest_ip')}:{data.get('dest_port')}"
                        })
        except Exception:
            pass
    return alerts

@app.route("/")
def index():
    return render_template_string(HTML_TEMPLATE, alerts=get_alerts())

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8443)
