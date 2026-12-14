( cd ~/nexus-consultant-app/nexus-consultant-app || exit 1
export NVM_DIR="$HOME/.nvm"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" >/dev/null 2>&1
for p in $(ss -ltnpH "sport = :3001" | grep -oP 'pid=\K[0-9]+' | sort -u); do kill "$p" 2>/dev/null; done; sleep 2
rm -rf .next
(sleep 8; xdg-open http://localhost:3001 >/dev/null 2>&1) &
echo "=== App sur http://localhost:3001 (Ctrl+C pour arrêter) ==="
npm run dev -- -p 3001 )
