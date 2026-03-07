#!/bin/bash
DELAY=${1:-200}
JITTER=${2:-100}

echo "⚠️  Inyectando latencia de ${DELAY}ms con jitter de ±${JITTER}ms en el contenedor video-source..."
# Eliminar reglas previas si existen para permitir re-ejecución idempotente
docker exec video-source tc qdisc del dev eth0 root 2>/dev/null
docker exec video-source tc qdisc add dev eth0 root netem delay "${DELAY}ms" "${JITTER}ms" distribution normal
echo "✅ Tráfico alterado: Latencia ${DELAY}ms ± ${JITTER}ms activa."
echo "   👉 Observa el stream UDP — debería mostrar stuttering, saltos y posibles desconexiones."
echo "   👉 El stream SRT debería absorber la variación sin afectar la fluidez del video."
echo ""
echo "💡 Uso: ./inject_jitter.sh [delay_ms] [jitter_ms]  (default: 200 100)"
echo "   Ejemplos: ./inject_jitter.sh 100 50    → leve"
echo "             ./inject_jitter.sh 200 100   → moderado"
echo "             ./inject_jitter.sh 500 300   → severo"
