import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'login_page.dart';

class AvatarSplashPage extends StatefulWidget {
  const AvatarSplashPage({super.key});

  @override
  State<AvatarSplashPage> createState() => _AvatarSplashPageState();
}

class _AvatarSplashPageState extends State<AvatarSplashPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // After 5 seconds, go to login page
    Timer(const Duration(seconds: 10), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    });

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(_buildAvatarHtml());
  }

  String _buildAvatarHtml() {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <script src="https://cdn.jsdelivr.net/npm/three@0.140.0/build/three.min.js"></script>
      <script src="https://cdn.jsdelivr.net/npm/three@0.140.0/examples/js/loaders/GLTFLoader.js"></script>
    </head>
    <body style="margin:0; overflow:hidden; background-color:black;">
      <canvas id="avatarCanvas"></canvas>
      <script>
        const canvas = document.getElementById('avatarCanvas');
        const renderer = new THREE.WebGLRenderer({canvas, antialias:true});
        const scene = new THREE.Scene();
        const camera = new THREE.PerspectiveCamera(50, window.innerWidth/window.innerHeight, 0.1, 1000);
        camera.position.z = 5;

        const light = new THREE.DirectionalLight(0xffffff, 2);
        light.position.set(1,1,1);
        scene.add(light);

        const loader = new THREE.GLTFLoader();
        loader.load('${"https://models.readyplayer.me/68fb5ea4d31d96fb9597ea65.glb"}',
          function(gltf) {
            const model = gltf.scene;
            model.rotation.y = Math.PI; // Face forward
            scene.add(model);
            animate();

            function animate() {
              requestAnimationFrame(animate);
              model.rotation.y += 0.01; // simple rotation
              renderer.setSize(window.innerWidth, window.innerHeight);
              renderer.render(scene, camera);
            }
          },
          undefined,
          function(error) { console.error(error); }
        );
      </script>
    </body>
    </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: WebViewWidget(controller: _controller));
  }
}
