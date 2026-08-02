import SwiftUI

struct MainContentView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            // Background scrolling content
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 28) {
                    Spacer().frame(height: 40)
                    Text("Earn 4.5% on your\nstablecoins")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.98))
                        .padding(.horizontal, 20)
                        .shadow(color: .black.opacity(0.5), radius: 8, y: 2)

                    ForEach(0..<8) { i in
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.06), Color.white.opacity(0.02)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
                            )
                            .frame(height: 160)
                            .padding(.horizontal, 18)
                            .overlay(
                                Text("Card \(i+1)")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.9))
                            )
                    }

                    Spacer().frame(height: 160) // breathing space above the bar
                }
                .padding(.top, 12)
            }
            .background(
                ZStack {
                    // Deep space background
                    LinearGradient(
                        colors: [Color.black, Color.black.opacity(0.92)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    // Soft vignette
                    RadialGradient(
                        colors: [Color.white.opacity(0.08), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 500
                    )
                    .blendMode(.overlay)
                    // Texture
                    Color.black.opacity(0.5)
                }
                .ignoresSafeArea()
            )

            BottomGlassBar()
        }
        .preferredColorScheme(.dark)
    }
}