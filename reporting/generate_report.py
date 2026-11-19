#!/usr/bin/env python3
import json
import os
import time

EVE_LOG = "logs/suricata/eve.json"
REPORT_DIR = "reporting"
REPORT_FILE = os.path.join(REPORT_DIR, f"Incident_Report_{time.strftime('%Y%m%d_%H%M%S')}.html")

def generate_report():
    os.makedirs(REPORT_DIR, exist_ok=True)
    alerts = []
    unique_sigs = {}
    attackers = set()

    if os.path.exists(EVE_LOG):
        try:
            with open(EVE_LOG, "r") as f:
                for line in f:
                    try:
                        data = json.loads(line.strip())
                        if data.get("event_type") == "alert":
                            sig = data.get("alert", {}).get("signature", "Unknown Alert")
                            src = data.get("src_ip", "Unknown")
                            alerts.append({
                                "time": data.get("timestamp", "").split(".")[0],
                                "signature": sig,
                                "src": src,
                                "dest": f"{data.get('dest_ip')}:{data.get('dest_port')}",
                                "severity": data.get("alert", {}).get("severity", 3)
                            })
                            unique_sigs[sig] = unique_sigs.get(sig, 0) + 1
                            attackers.add(src)
                    except Exception:
                        pass
        except Exception:
            pass

    risk_level = "CRITICAL" if len(alerts) > 10 else ("HIGH" if len(alerts) > 0 else "LOW")
    risk_color = "#f85149" if risk_level == "CRITICAL" else ("#d29922" if risk_level == "HIGH" else "#238636")

    html = f"""<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Executive Incident Response & Security Audit Report</title>
    <style>
        body {{ font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; background: #0b0f19; color: #c9d1d9; padding: 40px; margin: 0; }}
        .container {{ max-width: 900px; margin: auto; background: #161b22; border: 1px solid #30363d; border-radius: 12px; padding: 30px; }}
        .header {{ display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #30363d; padding-bottom: 20px; }}
        h1 {{ margin: 0; color: #58a6ff; font-size: 24px; }}
        .badge {{ background: {risk_color}; color: #fff; padding: 6px 16px; border-radius: 20px; font-weight: bold; font-size: 14px; }}
        .stat-grid {{ display: grid; grid-template-columns: repeat(3, 1fr); gap: 15px; margin: 25px 0; }}
        .stat-card {{ background: #21262d; border: 1px solid #30363d; padding: 15px; border-radius: 8px; text-align: center; }}
        .stat-num {{ font-size: 28px; font-weight: bold; color: #f0f6fc; }}
        .stat-label {{ font-size: 12px; color: #8b949e; text-transform: uppercase; margin-top: 5px; }}
        table {{ width: 100%; border-collapse: collapse; margin-top: 15px; }}
        th {{ background: #21262d; color: #8b949e; text-align: left; padding: 10px; font-size: 12px; }}
        td {{ padding: 10px; border-bottom: 1px solid #30363d; font-size: 13px; }}
        .alert-sig {{ color: #ff7b72; font-weight: 600; }}
        .recommendation {{ background: #0d1117; border-left: 4px solid #58a6ff; padding: 15px; margin: 20px 0; border-radius: 0 8px 8px 0; }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div>
                <h1>🛡️ Executive Incident Response & Threat Audit</h1>
                <p style="margin: 5px 0 0 0; color: #8b949e; font-size: 13px;">Platform: Red vs Blue Pi CyberLab | Generated: {time.strftime('%Y-%m-%d %H:%M:%S')}</p>
            </div>
            <div class="badge">OVERALL THREAT: {risk_level}</div>
        </div>

        <div class="stat-grid">
            <div class="stat-card">
                <div class="stat-num">{len(alerts)}</div>
                <div class="stat-label">Total Security Events</div>
            </div>
            <div class="stat-card">
                <div class="stat-num">{len(unique_sigs)}</div>
                <div class="stat-label">Unique Attack Signatures</div>
            </div>
            <div class="stat-card">
                <div class="stat-num">{len(attackers)}</div>
                <div class="stat-label">Adversary IP Addresses</div>
            </div>
        </div>

        <h3>Identified Attack Signatures (MITRE ATT&CK Mapping)</h3>
        <table>
            <thead>
                <tr>
                    <th>Alert Signature</th>
                    <th>Count</th>
                </tr>
            </thead>
            <tbody>
"""
    for sig, count in unique_sigs.items():
        html += f"""                <tr>
                    <td class="alert-sig">{sig}</td>
                    <td><b>{count}</b> times</td>
                </tr>
"""

    html += f"""            </tbody>
        </table>

        <h3>Chronological Event Log (Recent 15 Events)</h3>
        <table>
            <thead>
                <tr>
                    <th>Timestamp</th>
                    <th>Signature</th>
                    <th>Source IP</th>
                    <th>Target IP</th>
                </tr>
            </thead>
            <tbody>
"""
    for a in alerts[-15:]:
        html += f"""                <tr>
                    <td>{a['time']}</td>
                    <td class="alert-sig">{a['signature']}</td>
                    <td>{a['src']}</td>
                    <td>{a['dest']}</td>
                </tr>
"""

    html += """            </tbody>
        </table>

        <div class="recommendation">
            <h4 style="margin: 0 0 10px 0; color: #58a6ff;">Executive Remediation Roadmap:</h4>
            <ul style="margin: 0; padding-left: 20px; font-size: 13px; line-height: 1.6;">
                <li><b>Input Validation:</b> Sanitize all shell-executable parameters on <code>blue-web:8080</code> using parameterized interfaces.</li>
                <li><b>Active Directory Hardening:</b> Enforce Kerberos pre-authentication on <code>svc_backup</code> and enforce 25+ character passwords on accounts with SPNs (<code>svc_sql</code>).</li>
                <li><b>Network Segmentation:</b> Restrict RPC/SMB replication ports (135/445) to authorized Domain Controllers to eliminate DCSync risks.</li>
            </ul>
        </div>
    </div>
</body>
</html>"""

    with open(REPORT_FILE, "w", encoding="utf-8") as f:
        f.write(html)

    print(f"[✓] Executive Incident Report Generated: {REPORT_FILE}")

if __name__ == "__main__":
    generate_report()
