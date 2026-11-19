from flask import Flask, request, render_template_string
import subprocess

app = Flask(__name__)

TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>Corp Network Diagnostic Portal</title>
    <style>
        body { font-family: monospace; background: #0d1117; color: #58a6ff; padding: 40px; }
        .box { border: 1px solid #30363d; padding: 20px; border-radius: 8px; max-width: 600px; }
        input[type=text] { width: 80%; padding: 8px; background: #161b22; color: #fff; border: 1px solid #30363d; }
        input[type=submit] { padding: 8px 15px; background: #238636; color: #fff; border: none; cursor: pointer; }
        pre { background: #161b22; padding: 15px; border-radius: 4px; color: #7ee787; overflow-x: auto; }
    </style>
</head>
<body>
    <div class="box">
        <h2>Corporate Intranet - Ping Diagnostic Tool</h2>
        <p>Target System: Blue Team Internal Diagnostic Node</p>
        <form method="GET">
            <input type="text" name="host" placeholder="e.g. 172.20.20.10" value="{{ host or '' }}">
            <input type="submit" value="Ping Host">
        </form>
        {% if output %}
        <h3>Output:</h3>
        <pre>{{ output }}</pre>
        {% endif %}
    </div>
</body>
</html>
"""

@app.route("/", methods=["GET"])
def index():
    host = request.args.get("host")
    output = ""
    if host:
        # Deliberate Command Injection vulnerability for Red Team exploitation
        cmd = f"ping -c 2 {host}"
        try:
            output = subprocess.check_output(cmd, shell=True, stderr=subprocess.STDOUT, text=True)
        except subprocess.CalledProcessError as e:
            output = e.output
    return render_template_string(TEMPLATE, host=host, output=output)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
