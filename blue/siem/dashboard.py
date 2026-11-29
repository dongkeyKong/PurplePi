from flask import Flask, render_template_string, jsonify, request, send_file
import os
import json
import time
import zipfile
import io
import hashlib

app = Flask(__name__)

EVE_LOG = "/var/log/suricata/eve.json"
FAST_LOG = "/var/log/suricata/fast.log"
HONEYPOT_LOG = "/var/log/suricata/honeypot.log"
SCORE_FILE = "/workspace/ctf/.score.txt"
PCAP_DIR = "/logs/pcaps"

HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>PurplePi Dual-Sided Range & SOC Dashboard</title>
    <meta http-equiv="refresh" content="4">
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, monospace; background: #0b0f19; color: #c9d1d9; margin: 0; padding: 20px; }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #6e40c9; padding-bottom: 12px; }
        .title { font-size: 22px; color: #a371f7; font-weight: bold; display: flex; align-items: center; gap: 10px; }
        .badge { background: #238636; color: #fff; padding: 5px 12px; border-radius: 12px; font-size: 12px; font-weight: bold; }
        
        /* Unified Portal Navigation Bar */
        .portal-bar { display: flex; gap: 10px; margin-top: 15px; flex-wrap: wrap; align-items: center; }
        .portal-btn { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; border-radius: 6px; font-size: 13px; font-weight: 600; text-decoration: none; transition: 0.2s; }
        .btn-red { background: #b62324; color: #fff; }
        .btn-red:hover { background: #da3633; }
        .btn-blue { background: #1f6feb; color: #fff; }
        .btn-target { background: #d29922; color: #000; }
        .btn-export { background: #238636; color: #fff; }
        .btn-export:hover { background: #2ea043; }
        .btn-badge { background: #8957e5; color: #fff; }
        .btn-badge:hover { background: #a371f7; }

        /* Split Screen Container */
        .split-container { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-top: 15px; }
        @media (max-width: 1100px) { .split-container { grid-template-columns: 1fr; } }

        .terminal-panel { background: #161b22; border: 1px solid #30363d; border-radius: 8px; padding: 12px; display: flex; flex-direction: column; }
        .terminal-panel iframe { width: 100%; height: 580px; border: 1px solid #21262d; border-radius: 6px; background: #0d1117; }

        .stream-panel { display: flex; flex-direction: column; gap: 15px; }
        .card { background: #161b22; border: 1px solid #30363d; border-radius: 8px; padding: 12px; }
        .card-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; border-bottom: 1px solid #21262d; padding-bottom: 6px; }
        .card h3 { margin: 0; font-size: 15px; }

        /* CTF Scorecard */
        .ctf-card { background: linear-gradient(135deg, #161b22 0%, #1a162b 100%); border: 1px solid #8957e5; border-radius: 8px; padding: 12px; }
        .score-bar { background: #21262d; border-radius: 8px; height: 12px; overflow: hidden; margin-top: 8px; }
        .score-fill { background: #8957e5; height: 100%; transition: width 0.5s ease; }

        table { width: 100%; border-collapse: collapse; font-size: 12px; }
        th { text-align: left; padding: 6px 8px; background: #21262d; color: #8b949e; border-bottom: 1px solid #30363d; }
        td { padding: 6px 8px; border-bottom: 1px solid #21262d; }
        .alert-row { color: #f85149; font-weight: 500; }
        .canary-row { color: #f0883e; font-weight: 500; }
        .code-pill { background: #21262d; padding: 2px 6px; border-radius: 4px; font-family: monospace; font-size: 11px; }
    </style>
</head>
<body>
    <div class="header">
        <div class="title">🟣 PurplePi: Live Dual-Perspective Cyber Range</div>
        <div class="badge">● DUAL STREAM ACTIVE</div>
    </div>

    <!-- Quick Navigation Hub & Actions -->
    <div class="portal-bar">
        <a class="portal-btn btn-blue" href="http://{{ host_ip }}:8443">🛡️ SOC Threat Stream</a>
        <a class="portal-btn btn-target" href="http://{{ host_ip }}:8080" target="_blank">🌐 Diagnostic Web Target</a>
        <a class="portal-btn btn-export" href="/api/export-bundle" target="_blank">📦 Export Wireshark PCAP & Logs</a>
        {% if ctf_score == 5 %}
        <a class="portal-btn btn-badge" href="/certificate" target="_blank">🏆 View Operator Certificate</a>
        {% endif %}
    </div>

    <!-- Split-Screen Experience -->
    <div class="split-container">
        <!-- Left: Embedded Red Team Interactive Shell -->
        <div class="terminal-panel">
            <div class="card-header">
                <h3>🔴 Red Operator Terminal (Kali Linux)</h3>
                <span class="code-pill">Port 7681</span>
            </div>
            <iframe src="http://{{ host_ip }}:7681"></iframe>
        </div>

        <!-- Right: Live Threat Stream & Honeypot Feed -->
        <div class="stream-panel">
            <!-- CTF Progress Card -->
            <div class="ctf-card">
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <span style="font-weight:bold; color:#a371f7;">🏆 CTF Flag Progress: {{ ctf_score }}/5 Captured</span>
                    {% if ctf_score == 5 %}
                    <span style="color:#7ee787; font-weight:bold;">★ RANGE MASTERED!</span>
                    {% else %}
                    <span class="code-pill">Submit via /workspace/submit-flag.sh</span>
                    {% endif %}
                </div>
                <div class="score-bar">
                    <div class="score-fill" style="width: {{ (ctf_score / 5) * 100 }}%;"></div>
                </div>
            </div>

            <!-- Suricata Alerts -->
            <div class="card">
                <div class="card-header">
                    <h3>🛡️ Suricata NIDS Live Telemetry</h3>
                    <span class="code-pill">{{ alerts|length }} Recent Alerts</span>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Time</th>
                            <th>Alert Signature</th>
                            <th>Attacker</th>
                            <th>Target</th>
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
                                <td colspan="4" style="color: #8b949e; text-align: center; padding: 15px;">
                                    Waiting for offensive traffic... Launch a scenario on the left!
                                </td>
                            </tr>
                        {% endif %}
                    </tbody>
                </table>
            </div>

            <!-- Canary Honeypot Stream -->
            <div class="card">
                <div class="card-header">
                    <h3>🪤 Canary SSH Honeypot (Port 2222)</h3>
                    <span class="code-pill">Active Trap</span>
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
                                <td colspan="3" style="color: #8b949e; text-align: center; padding: 15px;">
                                    Honeypot listening on 172.20.20.30:2222. Zero decoy probes detected.
                                </td>
                            </tr>
                        {% endif %}
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>
"""

CERTIFICATE_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>PurplePi Certified Operator</title>
    <style>
        body { background: #0b0f19; color: #fff; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; }
        .cert { background: #161b22; border: 4px solid #8957e5; border-radius: 12px; padding: 40px; max-width: 750px; text-align: center; box-shadow: 0 0 30px rgba(137, 87, 229, 0.4); }
        h1 { color: #a371f7; font-size: 32px; margin-bottom: 5px; }
        h2 { color: #58a6ff; font-size: 20px; font-weight: normal; margin-top: 0; }
        .badge-icon { font-size: 64px; margin: 20px 0; }
        p { color: #c9d1d9; font-size: 16px; line-height: 1.6; }
        .hash-box { background: #0d1117; border: 1px solid #30363d; padding: 12px; border-radius: 6px; font-family: monospace; font-size: 13px; color: #7ee787; word-break: break-all; margin-top: 25px; }
    </style>
</head>
<body>
    <div class="cert">
        <div class="badge-icon">🟣</div>
        <h1>CERTIFICATE OF RANGE MASTERY</h1>
        <h2>PurplePi Dual-Sided Cyber Range Operator</h2>
        <p>This credential certifies that the operator has successfully compromised and defended the PurplePi enterprise environment, identifying all 5 cryptographic flags across Web Command Injection, Kerberoasting, AS-REP Roasting, DCSync Directory Replication, and Covert DNS Exfiltration.</p>
        <div class="hash-box">
            VERIFICATION SIGNATURE (SHA256):<br>
            {{ cert_hash }}
        </div>
        <p style="font-size: 12px; color: #8b949e; margin-top: 20px;">Issued by PurplePi Security Engine | SecureBytez.com</p>
    </div>
</body>
</html>
"""

def get_alerts():
    alerts = []
    if os.path.exists(EVE_LOG):
        try:
            with open(EVE_LOG, "r") as f:
                lines = f.readlines()[-25:]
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
                lines = f.readlines()[-15:]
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

def get_ctf_score():
    score = 0
    if os.path.exists(SCORE_FILE):
        try:
            with open(SCORE_FILE, "r") as f:
                score = len([line for line in f if line.strip()])
        except Exception:
            pass
    return min(score, 5)

@app.route("/")
def index():
    host_ip = request.host.split(":")[0]
    return render_template_string(
        HTML_TEMPLATE,
        alerts=get_alerts(),
        honeypot_events=get_honeypot_events(),
        host_ip=host_ip,
        ctf_score=get_ctf_score()
    )

@app.route("/certificate")
def certificate():
    raw_data = f"PurplePi-Mastery-{time.strftime('%Y%m%d')}-SecureBytez"
    cert_hash = hashlib.sha256(raw_data.encode()).hexdigest()
    return render_template_string(CERTIFICATE_TEMPLATE, cert_hash=cert_hash)

@app.route("/api/export-bundle")
def export_bundle():
    """Bundles Suricata eve.json, honeypot.log, and latest PCAP into a Wireshark-ready investigator zip."""
    memory_file = io.BytesIO()
    with zipfile.ZipFile(memory_file, 'w', zipfile.ZIP_DEFLATED) as zipf:
        if os.path.exists(EVE_LOG):
            zipf.write(EVE_LOG, arcname="suricata_eve.json")
        if os.path.exists(HONEYPOT_LOG):
            zipf.write(HONEYPOT_LOG, arcname="honeypot_events.log")
        if os.path.exists(FAST_LOG):
            zipf.write(FAST_LOG, arcname="suricata_fast.log")
        # Include PCAP if present
        if os.path.exists(PCAP_DIR):
            for f in os.listdir(PCAP_DIR):
                if f.endswith(".pcap"):
                    zipf.write(os.path.join(PCAP_DIR, f), arcname=f"pcaps/{f}")

    memory_file.seek(0)
    timestamp = time.strftime("%Y%m%d_%H%M%S")
    return send_file(
        memory_file,
        mimetype="application/zip",
        as_attachment=True,
        download_name=f"purplepi_forensic_bundle_{timestamp}.zip"
    )

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8443)
