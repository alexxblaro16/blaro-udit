# ADR-0006 · IA local del robot

- Estado: aceptada · 12/12/2026

## Contexto
El robot social tiene que oír, hablar y razonar con un modelo local (RAG) en el mini PC, sin GPU; en la Jetson Orin se usaría CUDA.

## Decisión
- **Modelo de lenguaje: llama.cpp** (binarios oficiales para CPU, paquete `udit-llama-cpp`). Ollama se descarta para la v1.0: su versión para Linux incluye librerías de CUDA y pasa de 1 GB, lo que rompe la meta de disco del perfil Robot; además, por debajo usa llama.cpp. Se puede añadir después como alternativa.
- **Voz a texto: Vosk** (modelo pequeño en español, ~40 MB, en tiempo real en CPU) y **faster-whisper** (más preciso, más lento).
- **Texto a voz: Piper** (voz neuronal `es_ES-davefx-medium`) y **espeak-ng** como respaldo inmediato (viene instalado).
- **Memoria del RAG: Chroma y FAISS.**
- Las librerías de Python se instalan en un entorno aparte, `/opt/blaro-ia`, con `sudo blaro-ia instalar`, para no mezclarse con el Python del sistema ni con ROS 2. Los modelos se descargan entonces (no caben en el repositorio APT).
- Modelo por defecto: Qwen2.5 0.5B Instruct en GGUF Q4_K_M (~400 MB), suficiente para probar en CPU; el laboratorio puede cambiarlo con `LLM_URL`.

## Consecuencias
- El perfil Robot queda dentro de la meta de disco; la IA completa añade del orden de 1-1,5 GB.
- `blaro-robot-check` comprueba qué partes están instaladas.
