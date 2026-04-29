uniform float uTime;
uniform vec2 uResolution;
uniform float uPower;
uniform int uIterations;
uniform float uBrightness;
uniform vec3 uColor1;
uniform vec3 uColor2;

uniform vec3 uCameraPosition;
uniform mat4 uViewMatrix;

uniform int uMaxSteps;
uniform float uMinDist;

varying vec2 vUv;

const float MAX_DIST = 50.0;

// SDF con límite de iteraciones aumentado (Ultra Detalle)
float mandelbulbSDF(vec3 p) {
    vec3 z = p;
    float dr = 1.0;
    float r = 0.0;
    
    for (int i = 0; i < 256; i++) { // Desbloqueado a 256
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

vec3 getNormal(vec3 p) {
    float d = mandelbulbSDF(p);
    vec2 e = vec2(uMinDist * 0.1, 0.0);
    vec3 n = d - vec3(
        mandelbulbSDF(p - e.xyy),
        mandelbulbSDF(p - e.yxy),
        mandelbulbSDF(p - e.yyx)
    );
    return normalize(n);
}

// Sombras Raymarched (Muy costoso)
float getShadow(vec3 ro, vec3 rd) {
    float res = 1.0;
    float t = 0.02;
    for(int i = 0; i < 64; i++) {
        float h = mandelbulbSDF(ro + rd * t);
        if(h < 0.001) return 0.0;
        res = min(res, 8.0 * h / t);
        t += h;
        if(t > 5.0) break;
    }
    return res;
}

vec3 render(vec2 uv) {
    vec3 ro = uCameraPosition;
    vec3 rd = normalize(vec3(uv, -1.2)); 
    rd = (uViewMatrix * vec4(rd, 0.0)).xyz;

    float t = 0.0;
    int steps = 0;
    bool hit = false;
    
    for(int i = 0; i < 2000; i++) { // Desbloqueado a 2000
        if (i >= uMaxSteps) break; 
        vec3 p = ro + rd * t;
        float d = mandelbulbSDF(p);
        if(d < uMinDist) { hit = true; break; }
        t += d;
        steps = i;
        if(t > MAX_DIST) break;
    }

    vec3 color = vec3(0.0);
    if(hit) {
        vec3 p = ro + rd * t;
        vec3 n = getNormal(p);
        vec3 lightPos = vec3(5.0, 5.0, 5.0);
        vec3 lightDir = normalize(lightPos - p);
        
        float diff = max(dot(n, lightDir), 0.0);
        float shad = getShadow(p, lightDir);
        float rim = pow(1.0 - max(dot(n, -rd), 0.0), 4.0);
        float trap = float(steps) / float(uMaxSteps);
        
        vec3 fractalColor = mix(uColor1, uColor2, trap + 0.2 * sin(uTime * 0.5));
        color = fractalColor * (diff * shad + 0.1);
        color += uColor2 * rim * 0.3;
        color = mix(color, vec3(0.0), 1.0 - exp(-0.02 * t * t));
    }
    return color;
}

void main() {
    vec3 totalColor = vec3(0.0);
    
    // Antialiasing 2x2 (Super-muestreo)
    // Esto calculará 4 rayos por píxel para una nitidez extrema
    for(int y = 0; y < 2; y++) {
        for(int x = 0; x < 2; x++) {
            vec2 offset = (vec2(x, y) / 2.0 - 0.5) / uResolution.xy;
            vec2 uv = (vUv + offset) * 2.0 - 1.0;
            uv.x *= uResolution.x / uResolution.y;
            totalColor += render(uv);
        }
    }
    totalColor /= 4.0;

    totalColor *= uBrightness;
    gl_FragColor = vec4(pow(totalColor, vec3(0.8)), 1.0);
}
