#!/bin/bash
echo "🧹 Limpiando reglas de red en el contenedor video-source..."
docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
echo "✅ Red normalizada. El tráfico debería fluir sin interrupciones."
echo "   👉 Ambos streams (UDP y SRT) deberían verse perfectamente estables."
