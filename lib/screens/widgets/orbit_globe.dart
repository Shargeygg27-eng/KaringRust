import 'dart:math' as m;
import 'package:flutter/material.dart';

class OrbitMarker {
  final double latitude, longitude;
  final String label;
  const OrbitMarker(this.latitude, this.longitude, this.label);
}

class OrbitGlobe extends StatefulWidget {
  final List<OrbitMarker> markers;
  final bool connected;
  const OrbitGlobe({super.key, this.markers = const [], required this.connected});
  @override
  State<OrbitGlobe> createState() => _OrbitGlobeState();
}
class _OrbitGlobeState extends State<OrbitGlobe> with SingleTickerProviderStateMixin {
  late final AnimationController clock;
  double yaw = 0, pitch = 0, zoom = 1, startZoom = 1;
  bool dragging = false;
  @override
  void initState() {
    super.initState();
    clock = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();
  }
  @override
  void dispose() { clock.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final size = Size(constraints.maxWidth, constraints.maxHeight);
    return AnimatedBuilder(animation: clock, builder: (context, _) {
      final painter = _OrbitPainter(yaw + clock.value * 2 * m.pi, pitch, zoom, clock.value, widget.connected ? widget.markers : const []);
      return GestureDetector(
        onScaleStart: (_) { startZoom = zoom; dragging = true; clock.stop(); },
        onScaleUpdate: (d) => setState(() {
          yaw += d.focalPointDelta.dx * .009;
          pitch = (pitch + d.focalPointDelta.dy * .009).clamp(-1.3, 1.3).toDouble();
          zoom = (startZoom * d.scale).clamp(.65, 1.25).toDouble();
        }),
        onScaleEnd: (_) { dragging = false; clock.repeat(); },
        onTapUp: (d) {
          for (final marker in painter.markers) {
            final p = painter.project(marker.latitude, marker.longitude, size);
            if (p != null && (p-d.localPosition).distance < 22) {
              showDialog<void>(context: context, builder: (context) => AlertDialog(title: Text(marker.label), content: Text('${marker.latitude.toStringAsFixed(2)}, ${marker.longitude.toStringAsFixed(2)}'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))]));
              break;
            }
          }
        },
        child: CustomPaint(size: size, painter: painter),
      );
    });
  });
}
class _OrbitPainter extends CustomPainter {
  final double yaw, pitch, zoom, phase;
  final List<OrbitMarker> markers;
  _OrbitPainter(this.yaw,this.pitch,this.zoom,this.phase,this.markers);
  double radius(Size s) => m.min(s.width,s.height)*.37*zoom;
  Offset? project(double lat,double lon,Size s) {
    final a=lat*m.pi/180, b=lon*m.pi/180+yaw;
    final x=m.cos(a)*m.sin(b), y=m.sin(a), z=m.cos(a)*m.cos(b);
    final yy=y*m.cos(pitch)-z*m.sin(pitch), zz=y*m.sin(pitch)+z*m.cos(pitch);
    if(zz<0) return null;
    return s.center(Offset.zero)+Offset(x,-yy)*radius(s);
  }
  @override
  void paint(Canvas c, Size s) {
    final center=s.center(Offset.zero), r=radius(s);
    c.drawRect(Offset.zero&s,Paint()..color=const Color(0xff020611));
    final random=m.Random(42);
    for(int i=0;i<100;i++){
      c.drawCircle(Offset(random.nextDouble()*s.width,random.nextDouble()*s.height),.35+random.nextDouble()*.8,Paint()..color=const Color(0xffa4caff).withValues(alpha:.25+random.nextDouble()*.5));
    }
    c.drawCircle(center,r,Paint()..color=const Color(0xff008cff)..maskFilter=const MaskFilter.blur(BlurStyle.normal,14));
    c.drawCircle(center,r,Paint()..shader=const RadialGradient(colors:[Color(0xff12365b),Color(0xff071326),Color(0xff092c50)],stops:[0,.8,1]).createShader(Rect.fromCircle(center:center,radius:r)));
    final grid=Paint()..color=const Color(0xff358bc7).withValues(alpha:.55)..strokeWidth=.7..style=PaintingStyle.stroke;
    void line(List<Offset?> points){
      final path=Path(); bool started=false;
      for(final p in points){if(p==null){started=false;continue;} if(started){path.lineTo(p.dx,p.dy);}else{path.moveTo(p.dx,p.dy);started=true;}}
      c.drawPath(path,grid);
    }
    for(int lat=-75;lat<=75;lat+=15){line([for(int lon=-180;lon<=180;lon+=2)project(lat.toDouble(),lon.toDouble(),s)]);}
    for(int lon=-180;lon<180;lon+=15){line([for(int lat=-90;lat<=90;lat+=2)project(lat.toDouble(),lon.toDouble(),s)]);}
    c.drawCircle(center,r,Paint()..color=const Color(0xff55cfff)..style=PaintingStyle.stroke..strokeWidth=1.5);
    for(final marker in markers){
      final p=project(marker.latitude,marker.longitude,s);if(p==null)continue;
      final pulse=(phase*40)%1;
      c.drawCircle(p,5+13*pulse,Paint()..color=Colors.redAccent.withValues(alpha:1-pulse)..style=PaintingStyle.stroke..strokeWidth=1.5);
      c.drawCircle(p,7,Paint()..color=Colors.red..maskFilter=const MaskFilter.blur(BlurStyle.normal,6));
      c.drawCircle(p,3.5,Paint()..color=const Color(0xffff3344));
    }
  }
  @override
  bool shouldRepaint(covariant _OrbitPainter old)=>true;
}
