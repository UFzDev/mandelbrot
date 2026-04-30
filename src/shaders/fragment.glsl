uniform float uTime;
uniform vec2 uResolution;
uniform float uPower;
uniform int uIterations;
uniform float uBrightness;
uniform vec3 uColor1;
uniform vec3 uColor2;

uniform vec3 uCameraPosition;
uniform mat4 uViewMatrix;
uniform mat4 uProjectionMatrixInverse;

uniform int uMaxSteps;
uniform float uMinDist;

varying vec2 vUv;

// --- CONFIGURACIÓN ESTABLE ---
const float MAX_DIST = 100.0;

// SDF de Mandelbulb (Sin zoom manual, para máxima estabilidad)
float mandelbulbSDF(vec3 p) {
    vec3 z = p;
    float dr = 1.0;
    float r = 0.0;
    
    for (int i = 0; i < 256; i++) {
        if (i >= uIterations) break;
        r = length(z);
        if (r > 1.5) break;
        
        float theta = acos(z.z / r);
        float phi = atan(z.y, z.x);
        dr = pow(r, uPower - 1.0) * uPower * dr + 1.0;
        
        float zr = pow(r, uPower);
        theta = theta * uPower;
        phi = phi * uPower;
        
        z = zr * vec3(sin(theta) * cos(phi), sin(phi) * sin(theta), cos(theta));
        z += p;
    }
    return 0.5 * log(r) * r / dr;
}

vec3 getNormal(vec3 p, float currentDist) {
    // Adaptamos la precisión de la normal a la distancia del objeto
    float eps = uMinDist * (1.0 + currentDist * 0.5);
    vec2 e = vec2(eps, 0.0);
    vec3 n = mandelbulbSDF(p) - vec3(
        mandelbulbSDF(p - e.xyy),
        mandelbulbSDF(p - e.yxy),
        mandelbulbSDF(p - e.yyx)
    );
    return normalize(n);
}

void main() {
    // 1. Generación de Rayo Perfecta (Mapeo 1:1 con la cámara de Three.js)
    vec2 ndc = vUv * 2.0 - 1.0;
    vec4 rayDirNDC = vec4(ndc, 1.0, 1.0);
    vec4 rayDirView = uProjectionMatrixInverse * rayDirNDC;
    vec3 rd = normalize((uViewMatrix * vec4(rayDirView.xyz, 0.0)).xyz);
    vec3 ro = uCameraPosition;

    float t = 0.0;
    int steps = 0;
    bool hit = false;
    
    // Raymarching con Precisión Adaptativa (Evita las líneas de error)
    for(int i = 0; i < 2000; i++) {
        if (i >= uMaxSteps) break; 
        vec3 p = ro + rd * t;
        float d = mandelbulbSDF(p);
        
        // La precisión se relaja a medida que nos alejamos para evitar artefactos
        float adaptiveMinDist = uMinDist * (1.0 + t * 0.5);
        
        if(d < adaptiveMinDist) {
            hit = true;
            break;
        }
        t += d;
        steps = i;
        if(t > MAX_DIST) break;
    }

    vec3 color = vec3(0.002, 0.002, 0.005); // Espacio profundo
    
    if(hit) {
        vec3 p = ro + rd * t;
        vec3 n = getNormal(p, t);
        
        vec3 lightPos = vec3(5.0, 5.0, 5.0);
        vec3 lightDir = normalize(lightPos - p);
        float diff = max(dot(n, lightDir), 0.0);
        float rim = pow(1.0 - max(dot(n, -rd), 0.0), 4.0);
        
        float trap = float(steps) / float(uMaxSteps);
        vec3 fractalColor = mix(uColor1, uColor2, trap + 0.2 * sin(uTime * 0.5));
        
        color = fractalColor * (diff + 0.1);
        color += uColor2 * rim * 0.3;
        
        // Niebla cinemática para profundidad
        color = mix(color, vec3(0.0), 1.0 - exp(-0.01 * t * t));
    }

    // Post-procesamiento
    color *= uBrightness;
    gl_FragColor = vec4(pow(color, vec3(0.85)), 1.0);
}
