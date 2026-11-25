from flask import Flask, render_template_string, jsonify, request
import os
import json

app = Flask(__name__)

EVE_LOG = "/var/log/suricata/eve.json"
FAST_LOG = "/var/log/suricata/fast.log"
HONEYPOT_LOG = "/var/log/suricata/honeypot.log"

HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>PurplePi Live Cyber Range & Threat Stream</title>
    <meta http-equiv="refresh" content="4">
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, monospace; background: #0b0f19; color: #c9d1d9; margin: 0; padding: 25px; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #6e40c9; padding-bottom: 15px; }
        .title { font-size: 24px; color: #a371f7; font-weight: bold; display: flex; align-items: center; gap: 10px; }
        .badge { background: #238636; color: #fff; padding: 6px 14px; border-radius: 12px; font-size: 12px; font-weight: bold; letter-spacing: 0.5px; }
        
        /* Unified Portal Navigation Bar */
        .portal-bar { display: flex; gap: 12px; margin-top: 20px; flex-wrap: wrap; }
        .portal-btn { display: inline-flex; align-items: center; gap: 8px; padding: 10px 16px; border-radius: 6px; font-size: 14px; font-weight: 600; text-decoration: none; transition: 0.2s; border: 1px solid transparent; }
        .btn-red { background: #b62324; color: #fff; border-color: #f85149; }
        .btn-red:hover { background: #da3633; }
        .btn-blue { background: #1f6feb; color: #fff; border-color: #388bfd; }
        .btn-blue:hover { background: #388bfd; }
        .btn-target { background: #d29922; color: #000; border-color: #e3b341; }
        .btn-target:hover { background: #e3b341; }
        .btn-report { background: #238636; color: #fff; border-color: #2ea043; }
        .btn-report:hover { background: #2ea043; }

        .grid { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; margin-top: 20px; }
        @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } }
        
        .card { background: #161b22; border: 1px solid #30363d; border-radius: 8px; padding: 15px; }
        .card-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; border-bottom: 1px solid #21262d; padding-bottom: 8px; }
        .card h3 { margin: 0; font-size: 16px; }
        
        table { width: 100%; border-collapse: collapse; font-size: 13px; }
        th { text-align: left; padding: 8px; background: #21262d; color: #8b949e; border-bottom: 1px solid #30363d; }
        td { padding: 8px; border-bottom: 1px solid #21262d; }
        .alert-row { color: #f85149; font-weight: 500; }
        .canary-row { color: #f0883e; font-weight: 500; }
        .code-pill { background: #21262d; padding: 2px 6px; border-radius: 4px; font-family: monospace; font-size: 11px; }
    </style>
</head>
<body>
    <div class="header">
        <div class="title">🟣 PurplePi: Cyber Range & Threat Stream</div>
        <div class="badge">● SENSOR & DECEPTION ACTIVE</div>
    </div>

    <!-- Quick Navigation Hub -->
    <div class="portal-bar">
        <a class="portal-btn btn-red" href="http://{{ host_ip }}:7681" target="_blank">🔴 Red Operator Shell (:7681)</a>
        <a class="portal-btn btn-blue" href="http://{{ host_ip }}:8443">🛡️ Blue SOC Threat Stream (:8443)</a>
        <a class="portal-btn btn-target" href="http://{{ host_ip }}:8080" target="_blank">🌐 Vulnerable Web Target (:8080)</a>
    </div>

    <div class="grid">
        <!-- Suricata Intrusion Stream -->
        <div class="card">
            <div class="card-header">
                <h3>🛡️ Suricata NIDS Live Threat Alerts</h3>
                <span class="code-pill">{{ alerts|length }} Recent Alerts</span>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>Time</th>
                        <th>Signature</th>
                        <th>Attacker (Red)</th>
                        <th>Target (Blue)</th>
                    </tr>
                </thead>
                <tbody>
                    {% if alerts %}
                        {% for a in alerts %}
                        <tr class="alert-row">
                            <td>{{ a.time }}</td>
                            <td>{{ a.msg }}</td>
                            <td><span class="code-pill">{{ a.src }}</span></td>
                            <td><span class="code-pill">{{ a.dest }}</span></td>
                        </tr>
                        {% endfor %}
                    {% else %}
                        <tr>
                            <td colspan="4" style="color: #8b949e; text-align: center; padding: 25px;">
                                No malicious traffic captured yet. Run an attack in the Red Terminal (<a href="http://{{ host_ip }}:7681" target="_blank" style="color: #58a6ff;">:7681</a>)!
                            </td>
                        </tr>
                    {% endif %}
                </tbody>
            </table>
        </div>

        <!-- Canary Honeypot & Deception Feed -->
        <div class="card">
            <div class="card-header">
                <h3>🪤 Canary Deception Feed (SSH Trap)</h3>
                <span class="code-pill">Port 2222</span>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>Time</th>
                        <th>Event</th>
                        <th>Probe Details</th>
                    </tr>
                </thead>
                <tbody>
                    {% if honeypot_events %}
                        {% for h in honeypot_events %}
                        <tr class="canary-row">
                            <td>{{ h.time }}</td>
                            <td>{{ h.type }}</td>
                            <td><span class="code-pill">{{ h.details }}</span></td>
                        </tr>
                        {% endfor %}
                    {% else %}
                        <tr>
                            <td colspan="3" style="color: #8b949e; text-align: center; padding: 25px;">
                                Honeypot active on 172.20.20.30:2222. Waiting for decoy probes...
                            </td>
                        </tr>
                    {% endif %}
                </tbody>
            </table>
        </div>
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

def get_honeypot_events():
    events = []
    if os.path.exists(HONEYPOT_LOG):
        try:
            with open(HONEYPOT_LOG, "r") as f:
                lines = f.readlines()[-20:]
                for line in reversed(lines):
                    data = json.loads(line.strip())
                    events.append({
                        "time": data.get("timestamp", ""),
                        "type": data.get("type", "probe"),
                        "details": f"{data.get('src_ip')} - {data.get('details', '')}"
                    })
        except Exception:
            pass
    return events

@app.route("/")
def index():
    # Detect request host to build accurate portal links for any IP
    host_ip = request.host.split(":")[0]
    return render_template_string(
        HTML_TEMPLATE,
        alerts=get_alerts(),
        honeypot_events=get_honeypot_events(),
        host_ip=host_ip
    )

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8443)
