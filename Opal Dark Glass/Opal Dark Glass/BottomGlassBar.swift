import SwiftUI

struct BottomGlassBar: View {
    @State private var selected: Int = 1

    var body: some View {
        ZStack {
            // Base dark blur + gradient stack
            VisualEffectBlur(style: .systemChromeMaterialDark)
                .overlay(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.black.opacity(0.92), location: 0.00),
                            .init(color: Color.black.opacity(0.85), location: 0.35),
                            .init(color: Color.black.opacity(0.65), location: 0.70),
                            .init(color: Color.black.opacity(0.30), location: 1.00)
                        ]),
                        startPoint: .bottom, endPoint: .top
                    )
                )
                // Subtle thick-glass inner highlight
                .overlay(
                    Rectangle()
                        .strokeBorder(LinearGradient(
                            colors: [Color.white.opacity(0.14), Color.white.opacity(0.03)],
                            startPoint: .top, endPoint: .bottom
                        ), lineWidth: 1)
                        .blendMode(.overlay)
                        .opacity(0.6)
                )
                .compositingGroup()
                .shadow(color: .black.opacity(0.55), radius: 16, y: -6)

            // Animated refraction overlay, masked to the bar height
            MetalDistortionView()
                .allowsHitTesting(false)
                .opacity(0.38)
                .mask(Rectangle())

            // Content
            HStack(spacing: 34) {
                TabIcon(name: "square.grid.2x2", isActive: selected == 0)
                    .onTapGesture { selected = 0 }

                TabIcon(name: "bolt.circle", isActive: selected == 1)
                    .onTapGesture { selected = 1 }

                FloatingCenterButton()
                    .offset(y: -10)

                TabIcon(name: "chart.bar.fill", isActive: selected == 2)
                    .onTapGesture { selected = 2 }

                TabIcon(name: "person.fill", isActive: selected == 3)
                    .onTapGesture { selected = 3 }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 10)
        }
        .frame(height: 96)
        .background(Color.clear)
        .ignoresSafeArea(edges: .bottom)
    }
}

private struct TabIcon: View {
    var name: String
    var isActive: Bool

    var body: some View {
        Image(systemName: name)
            .font(.system(size: 21, weight: .semibold, design: .rounded))
            .foregroundStyle(isActive ? Color.white : Color.white.opacity(0.7))
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(isActive ? 0.18 : 0.06), lineWidth: 1)
                    .opacity(isActive ? 1 : 0)
            )
    }
}

private struct FloatingCenterButton: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.black.opacity(0.95))
                .frame(width: 86, height: 66)
                .shadow(color: Color.black.opacity(0.75), radius: 18, y: 14)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
            Image(systemName: "sparkles")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .opacity(0.95)
        }
        .padding(.horizontal, 6)
        .contentShape(Rectangle())
    }
}