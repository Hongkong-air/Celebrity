class Bridge {
  constructor(digitalHuman) {
    this.digitalHuman = digitalHuman;
    this.init();
  }
  
  init() {
    // 检查是否在Flutter WebView环境中
    if (typeof window.flutter_inappwebview !== 'undefined') {
      // Flutter WebView环境
      window.addEventListener('flutterInAppWebViewPlatformReady', () => {
        console.log('Flutter WebView platform ready');
      });
    } else {
      // 浏览器环境，模拟Flutter通信
      window.flutter_inappwebview = {
        callHandler: (handlerName, ...args) => {
          console.log('Browser mock callHandler:', handlerName, args);
          // 在浏览器中，可以将消息打印到控制台或显示在页面上
        }
      };
    }
  }
  
  // 发送消息到Flutter
  sendMessage(message) {
    if (typeof window.flutter_inappwebview !== 'undefined') {
      window.flutter_inappwebview.callHandler('onDigitalHumanEvent', JSON.stringify(message));
    } else {
      console.log('Mock sendMessage to Flutter:', message);
    }
  }
  
  // 接收来自Flutter的消息（通过window.digitalHuman.handleMessage调用）
  // 这个方法已经在app.js中实现
}