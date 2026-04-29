import * as THREE from "three";
import GUI from "lil-gui";
import { Renderer } from "./renderer";
import { Time } from "./Time";

// Importamos los shaders directamente gracias a vite-plugin-glsl
import vertexShader from "../shaders/vertex.glsl";
import fragmentShader from "../shaders/fragment.glsl";

/**
 * @class Experience
 * @description Clase maestra que coordina la escena, los objetos y la interfaz de usuario.
 */
export class Experience {
  private renderer: Renderer;
  private time: Time;
  private gui: GUI;
  private scene: THREE.Scene;

  // Elementos de la escena
  private shaderMesh!: THREE.Mesh;
  private shaderMaterial!: THREE.ShaderMaterial;

  // Estado de la aplicación (Variables del Fractal)
  private config = {
    power: 8.0,           // El exponente de la ecuación
    iterations: 8,        // Nivel de detalle/complejidad
    brightness: 1.5,      // Intensidad de luz
    color1: "#ff0088",    // Color primario
    color2: "#00ffff",    // Color secundario
    autoRotate: true,     // Rotación automática
    speed: 0.2            // Velocidad de animación
  };

  /**
   * @param {HTMLCanvasElement} canvas - El elemento canvas donde se renderizará la escena.
   */
  constructor(canvas: HTMLCanvasElement) {
    this.time = new Time();
    this.renderer = new Renderer(canvas);
    this.scene = this.renderer.scene;
    this.gui = new GUI({ title: "Mandelbrot" });

    this.initLights();
    this.initWorld();
    this.initGUI();

    this.start();
  }

  private initLights(): void {
    // En Raymarching la luz se calcula en el shader, pero dejamos una base
    const ambientLight = new THREE.AmbientLight(0xffffff, 0.5);
    this.scene.add(ambientLight);
  }

  private initWorld(): void {
    // 1. Material de Raymarching
    this.shaderMaterial = new THREE.ShaderMaterial({
      vertexShader: vertexShader,
      fragmentShader: fragmentShader,
      uniforms: {
        uTime: { value: 0 },
        uResolution: { value: new THREE.Vector2(window.innerWidth, window.innerHeight) },
        uPower: { value: 8.0 },
        uIterations: { value: 10 },
        uBrightness: { value: 1.5 },
        uColor1: { value: new THREE.Color("#ff0088") },
        uColor2: { value: new THREE.Color(0x00ffff) },
        uCameraPosition: { value: new THREE.Vector3() },
        uViewMatrix: { value: new THREE.Matrix4() },
        // Nuevos uniformes de calidad
        uMaxSteps: { value: 128 },
        uMinDist: { value: 0.001 }
      }
    });

    // 2. Plano de pantalla completa que sigue a la cámara
    this.shaderMesh = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), this.shaderMaterial);
    this.shaderMesh.frustumCulled = false;
    this.scene.add(this.shaderMesh);
    
    // Posición inicial
    this.renderer.camera.position.set(0, 0, 3);
  }

  private initGUI(): void {
    const fractalFolder = this.gui.addFolder("Control del Universo");
    fractalFolder.add(this.shaderMaterial.uniforms.uPower, "value", 1, 20).name("Poder Fractal");
    fractalFolder.add(this.shaderMaterial.uniforms.uIterations, "value", 1, 256, 1).name("Detalle");
    
    const qualityFolder = this.gui.addFolder("Calidad de Renderizado");
    qualityFolder.add(this.shaderMaterial.uniforms.uMaxSteps, "value", 32, 2000, 1).name("Pasos del Rayo");
    qualityFolder.add(this.shaderMaterial.uniforms.uMinDist, "value", 0.00001, 0.01).name("Umbral de Precisión");

    const visualFolder = this.gui.addFolder("Visuales");
    visualFolder.add(this.shaderMaterial.uniforms.uBrightness, "value", 0, 5).name("Luminiscencia");
    visualFolder.addColor({ color: "#ff0088" }, "color").name("Color Primario").onChange((v: string) => {
      this.shaderMaterial.uniforms.uColor1.value.set(v);
    });
    visualFolder.addColor({ color: "#00ffff" }, "color").name("Color Secundario").onChange((v: string) => {
      this.shaderMaterial.uniforms.uColor2.value.set(v);
    });

    this.gui.add({ reset: () => {
        this.renderer.camera.position.set(0, 0, 3);
        this.renderer.camera.lookAt(0, 0, 0);
    }}, "reset").name("Reiniciar Cámara");
  }

  private start(): void {
    this.renderer.animate(() => {
      this.time.tick();
      const elapsedTime = this.time.getElapsedTime();

      // Inyectamos los datos de la cámara real en el shader
      const camera = this.renderer.camera;
      this.shaderMaterial.uniforms.uCameraPosition.value.copy(camera.position);
      this.shaderMaterial.uniforms.uViewMatrix.value.copy(camera.matrixWorld);
      this.shaderMaterial.uniforms.uTime.value = elapsedTime;
      
      this.shaderMaterial.uniforms.uResolution.value.set(
        window.innerWidth * window.devicePixelRatio,
        window.innerHeight * window.devicePixelRatio
      );
    });
  }

  public destroy(): void {
    this.scene.traverse((child) => {
      if (child instanceof THREE.Mesh) {
        child.geometry.dispose();
        if (child.material instanceof THREE.Material) {
          child.material.dispose();
        }
      }
    });
    this.gui.destroy();
    this.renderer.dispose();
  }
}

