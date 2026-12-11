
import sys
from pathlib import Path
import ipaddress

if len(sys.argv) != 2:
    raise SystemExit("Usage: python3 update_env.py PUBLIC_IP")

try:
    public_ip = str(ipaddress.IPv4Address(sys.argv[1]))
except ipaddress.AddressValueError:
    raise SystemExit("Invalid public IPv4 address")

env_file = Path("/opt/shortlink/.env")

if not env_file.is_file():
    raise SystemExit(".env file not found")

updates = {
    "PUBLIC_BASE_URL": f"http://{public_ip}:8000",
    "FRONTEND_API_BASE_URL": f"http://{public_ip}:8000/api/v1",
    "VITE_API_BASE_URL": f"http://{public_ip}:8000/api/v1",
    "ALLOWED_FRONTEND_ORIGINS": f"http://{public_ip}:8080",
}

lines = env_file.read_text().splitlines()
found = set()
result = []

for line in lines:
    stripped = line.strip()

    if not stripped or stripped.startswith("#") or "=" not in line:
        result.append(line)
        continue

    key = line.split("=", 1)[0].strip()

    if key in updates:
        if key in found:
            raise SystemExit(f"Duplicate environment key: {key}")

        result.append(f"{key}={updates[key]}")
        found.add(key)
    else:
        result.append(line)

missing = set(updates) - found

if missing:
    raise SystemExit(
        "Missing environment keys: " + ", ".join(sorted(missing))
    )

env_file.write_text("\n".join(result) + "\n")

print("Environment configuration updated successfully.")
