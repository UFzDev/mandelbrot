# Mandelbrot Nexus 3D 🌌

Un explorador de fractales volumétricos de alto rendimiento construido con **Three.js** y **GLSL**. Este proyecto implementa un motor de **Raymarching** avanzado para renderizar el conjunto de Mandelbrot en tres dimensiones (Mandelbulb) con iluminación dinámica y precisión adaptativa.

![Estado del Proyecto](https://img.shields.io/badge/Estado-Estable-green)
![Tecnología](https://img.shields.io/badge/Engine-Three.js-blue)
![Shader](https://img.shields.io/badge/Language-GLSL-orange)

## 🚀 Características Principales

- **Motor de Raymarching Volumétrico:** Renderizado de fractales 3D puros basados en la ecuación $z_{n+1} = z_n^n + c$.
- **Navegación 1:1:** Implementación de inversión de matriz de proyección para una interacción fluida y natural con el ratón.
- **Precisión Adaptativa:** Algoritmo de detección de colisiones que ajusta el umbral de distancia dinámicamente para eliminar artefactos visuales (líneas de error) durante el zoom profundo.
- **Iluminación Cinemática:** Oclusión ambiental, luces de contorno (Rim Lighting) y niebla de profundidad calculada en tiempo real por la GPU.
- **Interfaz Intuitiva:** Control total sobre la topología del fractal, el nivel de detalle y la fidelidad del renderizado.

## 🛠️ Tecnologías Utilizadas

- **Núcleo:** [Three.js](https://threejs.org/) (WebGL 2.0)
- **Lógica de Render:** GLSL (Shaders de fragmento y vértice)
- **Lenguaje:** TypeScript (Strict mode)
- **Bundler:** Vite
- **UI:** lil-gui
- **Estilos:** TailwindCSS

## 📦 Instalación y Ejecución

Para ejecutar este proyecto localmente, asegúrate de tener instalado [Node.js](https://nodejs.org/) o [Bun](https://bun.sh/).

1. **Clonar el repositorio:**

   ```bash
   git clone https://github.com/UFzDev/mandelbrot.git
   ```

2. **Instalar dependencias:**

   ```bash
   bun install
   # o
   npm install
   ```

3. **Ejecutar en modo desarrollo:**
   ```bash
   bun run dev
   # o
   npm run dev
   ```

## 🧠 Detalles de Ingeniería

### La Ecuación de Mandelbulb

El motor utiliza una representación de coordenadas polares para elevar puntos en 3D a potencias superiores, permitiendo que la icónica forma 2D de Mandelbrot se despliegue en un volumen complejo.

### Optimización en GPU

A diferencia del renderizado tradicional por polígonos, este proyecto calcula la superficie del fractal mediante **Esferas de Paso (Sphere Tracing)**. Esto permite una resolución infinita teórica, limitada únicamente por la precisión de coma flotante de la tarjeta gráfica.

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Siéntete libre de explorar, modificar y mejorar el código.

---

Desarrollado con ❤️ por [UFzDev]
