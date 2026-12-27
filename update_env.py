import re
import sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit("Usage: python3 update_env.py APP_HOST DB_HOST")

app_host, db_host = sys.argv[1], sys.argv[2]

env_file = Path("/opt/shortlink/.env.aws")
if not env_file.is_file():
    raise SystemExit(".env file not found")

web_keys = ("PUBLIC_BASE_URL=", "FRONTEND_API_BASE_URL=", "ALLOWED_FRONTEND_ORIGINS=")
result = []

for line in env_file.read_text().splitlines():
    if line.startswith("DATABASE_URL="):
        line = re.sub(r"@[^:/]+", f"@{db_host}", line, count=1)
    elif line.startswith(web_keys):
        line = re.sub(r"//[^:/]+", f"//{app_host}", line, count=1)
    result.append(line)

env_file.write_text("\n".join(result) + "\n")
print("Environment configuration updated successfully.")