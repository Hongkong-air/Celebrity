import 'dart:io';
import 'dart:async';
import 'package:flutter/services.dart';

class LocalAssetServer {
  static const int defaultPort = 8080;
  late HttpServer _server;
  bool _isRunning = false;
  
  Future<void> start({int port = defaultPort}) async {
    if (_isRunning) return;
    
    try {
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
      _isRunning = true;
      
      _server.listen((HttpRequest request) {
        _handleRequest(request);
      });
      
      print('Local asset server started on http://localhost:$port');
    } catch (e) {
      print('Failed to start local asset server: $e');
      rethrow;
    }
  }
  
  Future<void> stop() async {
    if (!_isRunning) return;
    
    await _server.close();
    _isRunning = false;
    print('Local asset server stopped');
  }
  
  Future<void> _handleRequest(HttpRequest request) async {
    try {
      final path = request.uri.path;
      // 修正路径拼接：直接使用web/digital_human作为前缀
      final assetPath = 'assets/web/digital_human$path';
      
      // 处理根路径
      if (path == '/' || path.isEmpty) {
        final indexPath = 'assets/web/digital_human/index.html';
        await _serveAssetFile(request, indexPath);
        return;
      }
      
      await _serveAssetFile(request, assetPath);
    } catch (e) {
      print('Error handling request ${request.uri}: $e');
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    }
  }
  
  Future<void> _serveAssetFile(HttpRequest request, String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final mimeType = _getMimeType(assetPath);
      
      request.response.headers.contentType = ContentType.parse(mimeType);
      request.response.add(data.buffer.asUint8List());
      await request.response.close();
    } catch (e) {
      print('Asset not found: $assetPath');
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    }
  }
  
  String _getMimeType(String path) {
    if (path.endsWith('.html')) return 'text/html';
    if (path.endsWith('.css')) return 'text/css';
    if (path.endsWith('.js')) return 'application/javascript';
    if (path.endsWith('.json')) return 'application/json';
    if (path.endsWith('.glb') || path.endsWith('.gltf')) return 'model/gltf-binary';
    if (path.endsWith('.png')) return 'image/png';
    if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return 'image/jpeg';
    return 'application/octet-stream';
  }
}