class SceneManager {
  constructor() {
    this.scene = new THREE.Scene();
    this.camera = new THREE.PerspectiveCamera(45, window.innerWidth / window.innerHeight, 0.1, 1000);
    this.renderer = null;
    this.clock = new THREE.Clock();
    
    this.init();
  }
  
  init() {
    // 设置场景背景
    this.scene.background = new THREE.Color(0x000000);
    
    // 设置相机位置
    this.camera.position.set(0, 1.6, 3);
    this.camera.lookAt(0, 1.6, 0);
    
    // 创建渲染器
    this.renderer = new THREE.WebGLRenderer({ 
      antialias: true,
      alpha: true,
      preserveDrawingBuffer: true
    });
    this.renderer.setSize(window.innerWidth, window.innerHeight);
    this.renderer.setPixelRatio(window.devicePixelRatio);
    this.renderer.shadowMap.enabled = true;
    this.renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    
    document.getElementById('container').appendChild(this.renderer.domElement);
    
    // 添加环境光
    const ambientLight = new THREE.AmbientLight(0x404040, 0.6);
    this.scene.add(ambientLight);
    
    // 添加主光源
    const mainLight = new THREE.DirectionalLight(0xffffff, 0.8);
    mainLight.position.set(5, 5, 5);
    mainLight.castShadow = true;
    mainLight.shadow.mapSize.width = 1024;
    mainLight.shadow.mapSize.height = 1024;
    this.scene.add(mainLight);
    
    // 处理窗口大小变化
    window.addEventListener('resize', () => this.onWindowResize(), false);
  }
  
  onWindowResize() {
    this.camera.aspect = window.innerWidth / window.innerHeight;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(window.innerWidth, window.innerHeight);
  }
  
  startRenderLoop() {
    const animate = () => {
      requestAnimationFrame(animate);
      
      const delta = this.clock.getDelta();
      
      // 这里可以添加动画更新逻辑
      // 例如：this.updateAnimations(delta);
      
      this.renderer.render(this.scene, this.camera);
    };
    
    animate();
  }
  
  updateAnimations(delta) {
    // 动画更新逻辑将在AnimationController中处理
    // 这里预留接口
  }
}