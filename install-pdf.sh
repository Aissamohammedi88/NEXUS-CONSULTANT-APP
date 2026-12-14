( cd ~/nexus-consultant-app/nexus-consultant-app || exit 1
echo "--- Python appelé par l'app :"; grep -rhoE "spawn(Sync)?\(['\"][a-z0-9.]*python[0-9.]*" --include='*.ts' --include='*.js' . 2>/dev/null | grep -v node_modules | sort -u
sudo apt update && sudo apt install -y python3-reportlab python3-pil
python3 -c "import reportlab" 2>/dev/null || python3 -m pip install --user --break-system-packages reportlab pillow
for f in python/*.py; do
  for m in $(grep -oP '^\s*(from|import)\s+\K[A-Za-z_][A-Za-z0-9_]*' "$f" | sort -u); do
    [ -f "python/$m.py" ] && continue
    python3 -c "import $m" 2>/dev/null || { echo "Module manquant : $m -> installation"; python3 -m pip install --user --break-system-packages "$m"; }
  done
done
python3 -c "import reportlab; print('=== reportlab OK, version', reportlab.Version, '===')" )
