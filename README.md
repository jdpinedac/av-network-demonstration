# AV Network Demonstration (UDP vs SRT)

[![CI](https://github.com/jdpinedac/av-network-demonstration/actions/workflows/ci.yml/badge.svg)](https://github.com/jdpinedac/av-network-demonstration/actions/workflows/ci.yml)

> [!CAUTION]
> **Disclaimer:** Este proyecto **no ha sido desarrollado por un ingeniero de broadcast profesional**. Es una herramienta **exclusivamente didáctica** creada para ilustrar conceptos de transporte de video sobre IP en un entorno controlado de laboratorio. No debe utilizarse como referencia para implementaciones de producción en entornos broadcast o AV profesionales. Los valores de impairment, configuraciones de codificación y arquitectura de red son simplificados intencionalmente para fines demostrativos.

---

## 📖 Descripción

Este proyecto fue diseñado para la demostración en vivo de la conferencia **"Hackeando la Señal: La Verdad Oculta de la Infraestructura de Video sobre IP"** presentada en **BICSI CALA 2026**.

Utiliza contenedores Docker para transmitir video simultáneamente a través de dos protocolos:

1. **UDP puro** (vía RTSP) — Sin corrección de errores
2. **SRT** (Secure Reliable Transport) — Con retransmisión inteligente (ARQ)

El sistema soporta tanto un **patrón de test generado automáticamente** como un **video personalizado** proporcionado por el usuario. Ambas señales incluyen un overlay de reloj en tiempo real (hora local) y son presentadas directamente en el navegador web usando tecnología **WebRTC** mediante el servidor [MediaMTX](https://github.com/bluenviron/mediamtx).

Durante la demostración interactiva, se utilizan scripts de Bash que inyectan problemas típicos de red (pérdida de paquetes y jitter) usando la herramienta `tc` de Linux para ilustrar visualmente por qué los protocolos resilientes como SRT son el nuevo estándar en la industria AV.

---

## 🏗️ Arquitectura

```mermaid
graph LR
    subgraph Docker Network - av-net
        VS["video-source<br/>(FFmpeg + libx264)<br/>cap: NET_ADMIN"]
        MTX["mediamtx<br/>(bluenviron/mediamtx)"]
        VS -- "RTSP/UDP :8554" --> MTX
        VS -- "SRT :8890" --> MTX
    end

    subgraph Host
        TC["tc netem<br/>(inject_loss / inject_jitter)"]
        TC -. "Impairments en egress" .-> VS
    end

    MTX -- "WebRTC :8889<br/>/udp_stream" --> B1["Browser<br/>UDP Stream"]
    MTX -- "WebRTC :8889<br/>/srt_stream" --> B2["Browser<br/>SRT Stream"]

    style VS fill:#e74c3c,stroke:#c0392b,color:#fff
    style MTX fill:#3498db,stroke:#2980b9,color:#fff
    style TC fill:#f39c12,stroke:#e67e22,color:#fff
    style B1 fill:#2ecc71,stroke:#27ae60,color:#fff
    style B2 fill:#2ecc71,stroke:#27ae60,color:#fff
```

### Componentes

- **`video-source`**: Contenedor basado en Ubuntu 22.04 con FFmpeg. Transmite video codificado en H.264 (`libx264`, preset `ultrafast`, tune `zerolatency`) simultáneamente vía RTSP/UDP y SRT. Soporta video personalizado desde la carpeta `media/` o genera un patrón de test automáticamente. Incluye overlay de reloj con hora local y tiene capacidad `NET_ADMIN` para la inyección de impairments de red con `tc netem`.
- **`mediamtx`**: Servidor de medios open source ([bluenviron/mediamtx](https://github.com/bluenviron/mediamtx)) que recibe ambos streams y los re-expone como WebRTC para visualización en el navegador con latencia mínima.

---

## 🚀 Cómo ejecutar la Demostración

### Requisitos Previos

- [Docker](https://docs.docker.com/get-docker/) y [Docker Compose](https://docs.docker.com/compose/install/) instalados
- Puerto `8889` disponible (WebRTC viewer)

### 1. Levantar la Infraestructura

```bash
git clone https://github.com/jdpinedac/av-network-demonstration.git
cd av-network-demonstration
docker compose up -d --build
```

### 2. (Opcional) Usar un Video Personalizado

Por defecto, se genera un patrón de test (barras SMPTE). Para usar tu propio video:

```bash
cp /ruta/a/tu/video.mp4 media/
docker compose down && docker compose up -d --build
```

> [!TIP]
> El script detecta automáticamente el primer archivo de video (`.mp4`, `.mkv`, `.avi`, `.mov`, `.ts`) en la carpeta `media/`. El video se reproduce en loop infinito y se escala a 1280x720 automáticamente.

### 3. Visualizar los Streams (en vivo)

Abre dos pestañas en tu navegador web:

| Stream | URL | Protocolo de transporte |
|--------|-----|------------------------|
| **UDP** | [http://localhost:8889/udp_stream](http://localhost:8889/udp_stream) | RTSP sobre UDP |
| **SRT** | [http://localhost:8889/srt_stream](http://localhost:8889/srt_stream) | SRT (Secure Reliable Transport) |

Ambas ventanas mostrarán el mismo video con un **reloj de hora local** en la esquina superior izquierda.

> [!NOTE]
> **¿Por qué el stream SRT tiene ~1 segundo más de latencia que el UDP?** Esto es comportamiento esperado. SRT agrega un buffer de latencia para poder retransmitir paquetes perdidos (ARQ). UDP envía los paquetes sin esperar confirmación, lo que resulta en menor latencia pero sin protección contra pérdidas. Este trade-off (latencia vs. fiabilidad) es precisamente lo que la demostración busca ilustrar.

### 4. Ejecutar los Ataques a la Red (En vivo)

Ejecuta el panel de control interactivo:

```bash
./scripts/demo-control.sh
```

El menú te permite seleccionar el tipo e intensidad del impairment con un solo número:

| Tecla | Acción | Intensidad |
|-------|--------|------------|
| `1` | Packet Loss | 10% (leve) |
| `2` | Packet Loss | 30% (moderado) |
| `3` | Packet Loss | 50% (severo) |
| `4` | Jitter | 100ms ± 50ms (leve) |
| `5` | Jitter | 200ms ± 100ms (moderado) |
| `6` | Jitter | 500ms ± 300ms (severo) |
| `7` | Loss + Jitter | 30% + 200ms ± 100ms |
| `0` | Restaurar red | Limpia |
| `q` | Salir | — |

> [!TIP]
> El panel muestra el estado actual de la red en tiempo real. Al salir con `q`, la red se restaura automáticamente.

<details>
<summary>🛠️ Uso avanzado: Scripts individuales</summary>

También puedes usar los scripts directamente con parámetros personalizados:

```bash
./scripts/inject_loss.sh [porcentaje]              # default: 30%
./scripts/inject_jitter.sh [delay_ms] [jitter_ms]  # default: 200 100
./scripts/clear_network.sh                         # restaurar
```

</details>

### 5. Apagar la Demostración

```bash
docker compose down
```

---

## 📁 Estructura del Proyecto

```
av-network-demonstration/
├── Dockerfile                  # Imagen del contenedor video-source
├── docker-compose.yml          # Orquestación de servicios
├── README.md                   # Esta documentación
├── LICENSE                     # Licencia MIT
├── .github/
│   └── workflows/
│       └── ci.yml              # GitHub Actions CI
├── media/                      # Video personalizado (opcional)
│   └── .gitkeep
└── scripts/
    ├── demo-control.sh         # Panel de control interactivo
    ├── run_video.sh            # Script principal de FFmpeg
    ├── inject_loss.sh          # Inyectar pérdida de paquetes (configurable)
    ├── inject_jitter.sh        # Inyectar jitter (configurable)
    └── clear_network.sh        # Restaurar red limpia
```

---

## 🧪 CI/CD

Este proyecto usa **GitHub Actions** para validar la integridad del Dockerfile y la configuración de Docker Compose en cada push y pull request. El workflow CI verifica:

- ✅ Lint del Dockerfile con [Hadolint](https://github.com/hadolint/hadolint)
- ✅ Validación de la configuración de Docker Compose
- ✅ Build exitoso de la imagen Docker
- ✅ Validación de sintaxis de los scripts de Bash con [ShellCheck](https://www.shellcheck.net/)

---

## 📜 Licencia

Este proyecto está licenciado bajo la [Licencia MIT](LICENSE).

---

## 🤖 Nota de Desarrollo

Este proyecto fue desarrollado con asistencia de **Gemini** (Google DeepMind) como herramienta de pair-programming.

---

## 👤 Autor

**Juan David Pineda** — [@jdpinedac](https://github.com/jdpinedac)

Presentado en **BICSI CALA 2026** — Conferencia: *"Hackeando la Señal: La Verdad Oculta de la Infraestructura de Video sobre IP"*
