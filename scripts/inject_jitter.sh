#!/bin/bash
echo "⚠️  Inyectando latencia de 200ms y un jitter de 100ms en el contenedor video-source..."
# Eliminar reglas previas si existen para permitir re-ejecución idempotente
docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
docker exec video-source tc qdisc add dev eth0 root netem delay 200ms 100ms distribution normal
echo "✅ Tráfico alterado: Latencia alta y fluctuación severa introducidas."
echo "   👉 Observa el stream UDP — debería mostrar stuttering, saltos y posibles desconexiones."
echo "   👉 El stream SRT debería absorber la variación sin afectar la fluidez del video."
