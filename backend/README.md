# Baseera FastAPI Backend

FastAPI backend use `HuggingFaceTB/SmolVLM-500M-Instruct` for generating descriptions from images captured by the mobile app.

## 1. how to run backend

### 1. Install dependencies:
```
pip install -r requirements.txt
```
### 2. start fastAPI:
```
uvicorn main_api:app --host 0.0.0.0 --port 8000
```

## 2. Connecting your phone and laptop

Option A: Same Network (Same Wi-Fi / Router) — No ngrok needed
If your phone and laptop are connected to the same Wi-Fi network, they can communicate directly over your local network:

### 1. Find your laptop's local IPv4 address:

Windows: Run ipconfig in Command Prompt and look for IPv4 Address (e.g., 192.168.1.25).
macOS / Linux: Run ifconfig or ip a.

### 2. Make sure your laptop's firewall allows incoming connections on port 8000.

### 3. Set the Flutter app API URL to:
```
http://<YOUR-LAPTOP-IPV4>:8000/analyze-image
```
Option B: Different Networks (Mobile Data / Remote Device) — Requires ngrok
If your phone is on mobile data or a different network from your laptop, a local IPv4 address cannot be reached. Use ngrok to create a secure public tunnel to your laptop's local port 8000.

## 3. How to Install & Use ngrok

### 1. Install ngrok:

Windows (Command Prompt / PowerShell):
```
winget install ngrok -s msstore
```
macOS (Homebrew):
```
ngrok config add-authtoken YOUR_AUTHTOKEN
```
### 2. Link your free ngrok account (one-time setup):

Create a free account at ngrok.com and copy your authtoken from the dashboard.
```
ngrok config add-authtoken YOUR_AUTHTOKEN
```
### 3. Expose port 8000:
Keep uvicorn main_api:app --host 0.0.0.0 --port 8000 running in your first terminal.

Open a second terminal and run:
```
ngrok http 8000
```
### 4. Update the Flutter app URL:
Copy the https://....ngrok-free.app forwarding URL displayed in the ngrok terminal and set the Flutter endpoint to:
```
https://<YOUR-NGROK-URL>/analyze-image
```
