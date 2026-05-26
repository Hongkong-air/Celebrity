// 全局数字人对象
window.digitalHuman = {
  sceneManager: null,
  modelLoader: null,
  animationController: null,
  lipSyncEngine: null,
  emotionSystem: null,
  performanceMonitor: null,
  bridge: null,
  
  // 初始化函数
  async init() {
    try {
      // 获取URL参数中的角色名
      const urlParams = new URLSearchParams(window.location.search);
      const characterName = urlParams.get('character') || '孔子';
      
      // 初始化各个子系统
      this.sceneManager = new SceneManager();
      this.modelLoader = new ModelLoader(this.sceneManager.scene);
      this.animationController = new AnimationController();
      this.lipSyncEngine = new LipSyncEngine();
      this.emotionSystem = new EmotionSystem();
      this.performanceMonitor = new PerformanceMonitor();
      this.bridge = new Bridge(this);
      
      // 加载3D模型
      await this.modelLoader.loadModel(characterName);
      
      // 开始渲染循环
      this.sceneManager.startRenderLoop();
      
      console.log('Digital human initialized successfully for character:', characterName);
      
      // 通知Flutter端准备就绪
      if (typeof window.flutter_inappwebview !== 'undefined') {
        this.bridge.sendMessage({ type: 'ready', success: true });
      }
    } catch (error) {
      console.error('Failed to initialize digital human:', error);
      if (typeof window.flutter_inappwebview !== 'undefined') {
        this.bridge.sendMessage({ type: 'ready', success: false, error: error.message });
      }
    }
  },
  
  // 处理来自Flutter的消息
  handleMessage(messageJson) {
    try {
      const message = JSON.parse(messageJson);
      console.log('Received message from Flutter:', message);
      
      switch (message.type) {
        case 'speak':
          this.speakText(message.text, message.ttsPrompt);
          break;
        case 'emotion':
          this.updateEmotion(message.emotion);
          break;
        case 'animation':
          this.playAnimation(message.animation);
          break;
        case 'stop':
          this.stopSpeaking();
          break;
        case 'ready':
          // Flutter端准备就绪，可以开始初始化
          this.init();
          break;
        default:
          console.warn('Unknown message type:', message.type);
      }
    } catch (error) {
      console.error('Error handling message:', error);
    }
  },
  
  // 对外接口方法
  speakText(text, ttsPrompt) {
    if (this.lipSyncEngine && this.animationController) {
      this.lipSyncEngine.startLipSync(text, ttsPrompt);
      this.animationController.playAnimation('speak');
    }
  },
  
  updateEmotion(emotion) {
    if (this.emotionSystem) {
      this.emotionSystem.setEmotion(emotion);
    }
  },
  
  playAnimation(animationName) {
    if (this.animationController) {
      this.animationController.playAnimation(animationName);
    }
  },
  
  stopSpeaking() {
    if (this.lipSyncEngine && this.animationController) {
      this.lipSyncEngine.stopLipSync();
      this.animationController.playAnimation('idle');
    }
  }
};

// 页面加载完成后自动初始化（如果Flutter没有主动调用）
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => {
    // 如果是直接在浏览器中打开，自动初始化
    if (typeof window.flutter_inappwebview === 'undefined') {
      window.digitalHuman.init();
    }
  });
} else {
  // 如果页面已经加载完成
  if (typeof window.flutter_inappwebview === 'undefined') {
    window.digitalHuman.init();
  }
}