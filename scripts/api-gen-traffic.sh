set -euo pipefail
DURATION=1
REQ_PATH="gopi123"
LOCAL_PORT=8000
echo "Generating traffic for ${DURATION}s against http://localhost:${LOCAL_PORT} ..."
end=$((SECONDS + DURATION))
while [ "$SECONDS" -lt "$end" ]; do
  echo "curl -s -o /dev/null "http://localhost:${LOCAL_PORT}/${REQ_PATH}" || true"
  curl -s -o /dev/null http://localhost:8000/gopi123  
  #curl -s -o /dev/null "http://localhost:${LOCAL_PORT}/${PATH}" || true
  sleep 30
done