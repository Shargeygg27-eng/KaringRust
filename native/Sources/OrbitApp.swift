import SwiftUI

@main
struct OrbitApp: App {
    var body: some Scene {
        WindowGroup { HomeView().preferredColorScheme(.dark) }
    }
}

struct HomeView: View {
    @State private var rotation = 0.0
    var body: some View {
        TabView {
            VStack(spacing: 24) {
                Text("O R B I T").font(.title2.weight(.semibold))
                Canvas { context, size in
                    let r = min(size.width, size.height) * 0.44
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    let sphere = Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: 2*r, height: 2*r))
                    context.fill(sphere, with: .radialGradient(Gradient(colors: [.gray.opacity(0.35), .black]), center: c, startRadius: 0, endRadius: r))
                    context.stroke(sphere, with: .color(.white.opacity(0.65)), lineWidth: 1)
                    for i in -3...3 {
                        let y = Double(i) * r / 4
                        let w = sqrt(max(0, r*r-y*y))
                        context.stroke(Path(ellipseIn: CGRect(x:c.x-w,y:c.y+y-5,width:2*w,height:10)), with:.color(.white.opacity(0.2)))
                    }
                    for i in 0..<7 {
                        let w = r * abs(cos(Double(i) * .pi / 7 + rotation))
                        context.stroke(Path(ellipseIn:CGRect(x:c.x-w,y:c.y-r,width:2*w,height:2*r)),with:.color(.white.opacity(0.2)))
                    }
                    for i in 0..<5 {
                        let a = Double(i)*1.7 + rotation
                        let x = c.x + cos(a)*r*0.7
                        let y = c.y + sin(a*1.3)*r*0.6
                        context.fill(Path(ellipseIn:CGRect(x:x-3,y:y-3,width:6,height:6)),with:.color(.red))
                    }
                }.frame(height: 300).gesture(DragGesture().onChanged { rotation = Double($0.translation.width)/100 })
                Text("VPN не подключён").font(.headline)
                Button(action: {}) { Label("Подключить", systemImage: "power").frame(maxWidth: .infinity).padding() }
                    .buttonStyle(.borderedProminent).tint(.white).foregroundStyle(.black).disabled(true)
                Text("VPN-ядро ещё не подключено").font(.caption).foregroundStyle(.secondary)
                Spacer()
            }.padding(24).tabItem { Label("Главная", systemImage: "globe") }
            Text("Нет серверов").tabItem { Label("Серверы", systemImage: "server.rack") }
            Text("Нет профилей").tabItem { Label("Профили", systemImage: "list.bullet") }
            Text("ORBIT 0.1").tabItem { Label("Настройки", systemImage: "gearshape") }
        }.tint(.white)
    }
}
