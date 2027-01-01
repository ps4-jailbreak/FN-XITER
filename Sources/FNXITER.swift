import SwiftUI
import LocalAuthentication

@main struct FNXITER: App { var body: some Scene { WindowGroup { Arena() } } }
struct Arena: View {
 @AppStorage("skeleton") var skeleton = true
 @AppStorage("boxes") var boxes = true
 @AppStorage("radar") var radar = false
 @AppStorage("fov") var fov = 110.0
 @AppStorage("opacity") var opacity = 0.95
 @AppStorage("speed") var speed = 1.0
 @AppStorage("privacy") var privacy = false
 @Environment(\.scenePhase) var phase
 @State var locked = false
 @State var menu = true
 @State var tab = "ESP"
 @State var offset = CGSize.zero
 @State var dragStart = CGSize.zero
 @State var score = 0
 @State var shots = 0
 @State var start = Date()
 @State var message = ""
 func points(_ t: Double, _ s: CGSize) -> [CGPoint] { (0..<4).map { i in let a = t * speed * (0.65 + Double(i)*0.13) + Double(i)*1.8; return CGPoint(x:s.width*(0.5+0.34*sin(a)), y:s.height*(0.48+0.28*cos(a*0.71))) } }
 var body: some View {
 GeometryReader { geo in
 ZStack(alignment:.topLeading) {
 Color.black.ignoresSafeArea()
 TimelineView(.animation) { timeline in
 let targets = points(timeline.date.timeIntervalSince(start), geo.size)
 Canvas { ctx, size in
 let center = CGPoint(x:size.width/2,y:size.height/2)
 ctx.stroke(Path(ellipseIn:CGRect(x:center.x-fov/2,y:center.y-fov/2,width:fov,height:fov)),with:.color(.white.opacity(0.5)))
 var cross = Path(); cross.move(to:CGPoint(x:center.x-8,y:center.y)); cross.addLine(to:CGPoint(x:center.x+8,y:center.y)); cross.move(to:CGPoint(x:center.x,y:center.y-8)); cross.addLine(to:CGPoint(x:center.x,y:center.y+8)); ctx.stroke(cross,with:.color(.white))
 for p in targets {
 ctx.fill(Path(ellipseIn:CGRect(x:p.x-7,y:p.y-28,width:14,height:14)),with:.color(.red))
 if boxes { ctx.stroke(Path(CGRect(x:p.x-23,y:p.y-32,width:46,height:70)),with:.color(.red.opacity(0.8))) }
 if skeleton { var path = Path(); for (a,b) in [(CGPoint(x:0,y:-14),CGPoint(x:0,y:12)),(CGPoint(x:-18,y:0),CGPoint(x:18,y:0)),(CGPoint(x:0,y:12),CGPoint(x:-15,y:32)),(CGPoint(x:0,y:12),CGPoint(x:15,y:32))] { path.move(to:CGPoint(x:p.x+a.x,y:p.y+a.y)); path.addLine(to:CGPoint(x:p.x+b.x,y:p.y+b.y)) }; ctx.stroke(path,with:.color(.white),lineWidth:2) }
 }
 if radar { let r = CGRect(x:size.width-100,y:55,width:88,height:88); ctx.stroke(Path(r),with:.color(.gray)); for p in targets { ctx.fill(Path(ellipseIn:CGRect(x:r.minX+p.x/size.width*88,y:r.minY+p.y/size.height*88,width:4,height:4)),with:.color(.red)) } }
 }.gesture(DragGesture(minimumDistance:0).onEnded { v in shots += 1; if targets.contains(where:{ hypot($0.x-v.location.x,$0.y-v.location.y)<38 }) { score += 1 } })
 }
 VStack(alignment:.leading) { HStack { Button("FN XITER") { menu.toggle() }.font(.headline).foregroundStyle(.red); Spacer(); Text("\(score)/\(shots)").monospacedDigit() }; Spacer() }.padding()
 if menu { VStack(alignment:.leading,spacing:12) {
 HStack { Text("FN XITER / TRAINING").font(.caption.bold()); Spacer(); Image(systemName:"arrow.up.and.down.and.arrow.left.and.right") }.gesture(DragGesture().onChanged { v in offset = CGSize(width:dragStart.width+v.translation.width,height:dragStart.height+v.translation.height) }.onEnded { _ in dragStart=offset })
 HStack { ForEach(["AIM","ESP","CONFIG"],id:\.self) { item in Button(item) { tab=item }.foregroundStyle(tab==item ? Color.red : Color.white) } }.font(.caption.bold())
 if tab == "ESP" { Toggle("Skeleton ESP",isOn:$skeleton); Toggle("Box ESP",isOn:$boxes); Toggle("Radar",isOn:$radar) }
 if tab == "AIM" { Text("FOV \(Int(fov))"); Slider(value:$fov,in:40...300); Text("Target speed"); Slider(value:$speed,in:0.3...2); Button("Reset score") { score=0;shots=0 } }
 if tab == "CONFIG" { Text("Menu opacity"); Slider(value:$opacity,in:0.4...1); Toggle("Privacy lock",isOn:$privacy); Button("Lock now") { locked=true }; Button("Reset menu position") { offset = .zero; dragStart = .zero } }
 }.font(.subheadline).padding(14).frame(width:min(270,geo.size.width-24)).background(Color(white:0.10).opacity(opacity)).clipShape(RoundedRectangle(cornerRadius:12)).padding(.top,60).padding(.leading,12).offset(offset) }
 if locked { Color.black.ignoresSafeArea(); VStack { Text("FN XITER").font(.title.bold()); Button("Unlock") { let c=LAContext(); var e:NSError?; if c.canEvaluatePolicy(.deviceOwnerAuthentication,error:&e) { c.evaluatePolicy(.deviceOwnerAuthentication,localizedReason:"Unlock training app") { ok,_ in DispatchQueue.main.async { if ok { locked=false } } } } else { message="Device authentication unavailable" } }; Text(message).font(.caption) }.frame(maxWidth:.infinity,maxHeight:.infinity) }
 }.foregroundStyle(.white)
 }.preferredColorScheme(.dark).onChange(of:phase) { p in if p != .active && privacy { locked=true } }.onAppear { if privacy { locked=true } }
 }
}
