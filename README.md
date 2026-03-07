# AV Network Demonstration (UDP vs SRT)

[![CI](https://github.com/jdpinedac/av-network-demonstration/actions/workflows/ci.yml/badge.svg)](https://github.com/jdpinedac/av-network-demonstration/actions/workflows/ci.yml)

> [!CAUTION]
> **Disclaimer:** Este proyecto **no ha sido desarrollado por un ingeniero de broadcast profesional**. Es una herramienta **exclusivamente didáctica** creada para ilustrar conceptos de transporte de video sobre IP en un entorno controlado de laboratorio. No debe utilizarse como referencia para implementaciones de producción en entornos broadcast o AV profesionales. Los valores de impairment, configuraciones de codificación y arquitectura de red son simplificados intencionalmente para fines demostrativos.

---

## 📖 Descripción

Este proyecto fue diseñado para la demostración en vivo de la conferencia **"Hackeando la Señal: La Verdad Oculta de la Infraestructura de Video sobre IP"** presentada en **BICSI CALA 2026**.

Utiliza contenedores Docker para generar una señal de video de prueba (un patrón de test SMPTE con reloj de alta precisión) y transmitirla simultáneamente a través de dos protocolos:

1. **UDP puro** (vía RTSP) — Sin corrección de errores
2. **SRT** (Secure Reliable Transport) — Con retransmisión inteligente (ARQ)

Ambas señales son recibidas y presentadas con **latencia casi nula (sub-segundo)** directamente en el navegador web usando tecnología **WebRTC** mediante el servidor [MediaMTX](https://github.com/bluenviron/mediamtx).

Durante la demostración interactiva, se utilizan scripts de Bash que inyectan problemas típicos de red (pérdida de paquetes y jitter) usando la herramienta `tc` de Linux para ilustrar visualmente por qué los protocolos resilientes como SRT son el nuevo estándar en la industria AV.

---

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────────────┐
│                        Docker Network (av-net)                  │
│                                                                 │
│  ┌──────────────────┐          ┌──────────────────────────┐     │
│  │  video-source     │  RTSP   │  mediamtx                │     │
│  │                  │─────────▶│                          │     │
│  │  FFmpeg testsrc  │  (UDP)   │  RTSP ──▶ WebRTC :8889  │─────┼──▶ Browser
│  │  + drawtext      │          │                          │     │    /udp_stream
│  │  + libx264       │  SRT     │                          │     │
│  │                  │─────────▶│  SRT  ──▶ WebRTC :8889  │─────┼──▶ Browser
│  │  cap: NET_ADMIN  │          │                          │     │    /srt_stream
│  └──────────────────┘          └──────────────────────────┘     │
│         ▲                                                       │
│         │ tc netem (inject_loss / inject_jitter)                 │
│         │ Impairments applied on egress                         │
└─────────────────────────────────────────────────────────────────┘
```

### Componentes

- **`video-source`**: Contenedor basado en Ubuntu 22.04 con FFmpeg. Genera video virtual codificado en H.264 (`libx264`, preset `ultrafast`, tune `zerolatency`) y lo transmite simultáneamente vía RTSP/UDP y SRT. Tiene capacidad `NET_ADMIN` para permitir la inyección de impairments de red con `tc netem`.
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

### 2. Visualizar los Streams (en vivo)

Abre dos pestañas en tu navegador web:

| Stream | URL | Protocolo de transporte |
|--------|-----|------------------------|
| **UDP** | [http://localhost:8889/udp_stream](http://localhost:8889/udp_stream) | RTSP sobre UDP |
| **SRT** | [http://localhost:8889/srt_stream](http://localhost:8889/srt_stream) | SRT (Secure Reliable Transport) |

Verás el mismo patrón de test con un reloj de tiempo real corriendo en ambas ventanas simultáneamente.

### 3. Ejecutar los Ataques a la Red (En vivo)

Abre una terminal interactiva al lado de las ventanas del navegador para lanzar los scripts y que el público vea la magia:

#### 🌧️ Inyectar Pérdida de Paquetes (30%)

```bash
./scripts/inject_loss.sh
```

> **Observación:** El stream **UDP** se llenará de artefactos visuales (bloques verdes, cuadros corruptos y congelamientos). El stream **SRT** se mantendrá estable gracias a su mecanismo de retransmisión inteligente (ARQ).

#### ⏱️ Inyectar Jitter (200ms ± 100ms)

```bash
./scripts/inject_jitter.sh
```

> **Observación:** El stream **UDP** experimentará "stuttering" (saltos temporales), descarte de frames, o desconexiones. El stream **SRT** absorberá la variación sin afectar la fluidez del video.

#### 🧹 Restaurar la Red

```bash
./scripts/clear_network.sh
```

> **Observación:** Ambos streams recuperarán instantáneamente la fluidez limpia.

### 4. Apagar la Demostración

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
└── scripts/
    ├── run_video.sh            # Script principal de FFmpeg
    ├── inject_loss.sh          # Inyectar pérdida de paquetes (30%)
    ├── inject_jitter.sh        # Inyectar jitter (200ms ± 100ms)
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
