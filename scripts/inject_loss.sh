#!/bin/bash
echo "⚠️  Inyectando 30% de Packet Loss en el contenedor video-source..."
# Eliminar reglas previas si existen para permitir re-ejecución idempotente
docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
docker exec video-source tc qdisc add dev eth0 root netem loss 30%
echo "✅ Tráfico alterado: Pérdida severa de paquetes activa (30%)."
echo "   👉 Observa el stream UDP — debería mostrar artefactos visuales y congelamientos."
echo "   👉 El stream SRT debería mantenerse estable gracias a ARQ (retransmisión)."
