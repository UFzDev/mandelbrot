varying vec2 vUv;

void main() {
    vUv = uv;
    // Renderizamos el plano en el espacio de recorte (NDC)
    gl_Position = vec4(position, 1.0);
}
