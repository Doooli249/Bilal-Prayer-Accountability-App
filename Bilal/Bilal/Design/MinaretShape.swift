import SwiftUI

// MARK: - MinaretShape

struct MinaretShape: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height

            var tower = Path()
            tower.addRect(CGRect(
                x: w * 0.36,
                y: h * 0.42,
                width: w * 0.28,
                height: h * 0.58
            ))
            context.fill(tower, with: .color(.white))

            var balcony = Path()
            balcony.addRect(CGRect(
                x: w * 0.21,
                y: h * 0.37,
                width: w * 0.58,
                height: h * 0.055
            ))
            context.fill(balcony, with: .color(.white))

            var upper = Path()
            upper.addRect(CGRect(
                x: w * 0.34,
                y: h * 0.175,
                width: w * 0.32,
                height: h * 0.195
            ))
            context.fill(upper, with: .color(.white))

            var tip = Path()
            tip.move(to: CGPoint(x: w * 0.32, y: h * 0.175))
            tip.addLine(to: CGPoint(x: w * 0.68, y: h * 0.175))
            tip.addLine(to: CGPoint(x: w * 0.5, y: h * 0.0))
            tip.closeSubpath()
            context.fill(tip, with: .color(.white))
        }
    }
}

// MARK: - Preview

#Preview("Minaret") {
    MinaretShape()
        .frame(width: 22, height: 44)
        .padding()
        .background(Color.black)
}
