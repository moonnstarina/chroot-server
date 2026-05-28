#!/bin/bash
export DISPLAY=:1
export USER=root

vncserver -kill :1 2>/dev/null || true
sleep 1

vncserver :1 -geometry 1280x720 -depth 24 -localhost no -SecurityTypes VncAuth

/opt/noVNC/utils/novnc_proxy --vnc localhost:5901 --listen 0.0.0.0:6080 &

echo ""
echo "============================================"
echo " VNC:      localhost:5901"
echo " noVNC:    http://localhost:6080"
echo "============================================"
echo ""
echo "Stop: vncserver -kill :1"
