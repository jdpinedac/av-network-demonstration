#!/bin/bash
LOSS=${1:-30}

echo "⚠️  Inyectando ${LOSS}% de Packet Loss en el contenedor video-source..."
# Eliminar reglas previas si existen para permitir re-ejecución idempotente
docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
docker exec video-source tc qdisc add dev eth0 root netem loss "${LOSS}%"
echo "✅ Tráfico alterado: Pérdida de paquetes activa (${LOSS}%)."
echo "   👉 Observa el stream UDP — debería mostrar artefactos visuales y congelamientos."
echo "   👉 El stream SRT debería mantenerse estable gracias a ARQ (retransmisión)."
echo ""
echo "💡 Uso: ./inject_loss.sh [porcentaje]  (default: 30)"
echo "   Ejemplos: ./inject_loss.sh 10   → leve"
echo "             ./inject_loss.sh 30   → moderado"
echo "             ./inject_loss.sh 50   → severo"
