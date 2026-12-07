import SwiftUI

/// Animated launch overlay matching the app's maroon-and-gold identity.
struct SplashOverlay: View {
    let onBeginFade: () -> Void
    let onFinished: () -> Void

    @State private var iconShown = false
    @State private var dividerShown = false
    @State private var titleShown = false
    @State private var taglineShown = false
    @State private var isVisible = true

    var body: some View {
        ZStack {
            Brand.maroon
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Image("SplashIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .scaleEffect(iconShown ? 1 : 0.6)
                    .opacity(iconShown ? 1 : 0)
                    .padding(.bottom, 20)

                RoundedRectangle(cornerRadius: 1, style: .continuous)
                    .fill(Brand.gold)
                    .frame(width: 48, height: 2)
                    .scaleEffect(x: dividerShown ? 1 : 0.01, y: 1)
                    .opacity(dividerShown ? 1 : 0)
                    .padding(.bottom, 20)

                Text("Catholic Prayer Warrior")
                    .appFont(size: 24, weight: .semibold, relativeTo: .title2)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .opacity(titleShown ? 1 : 0)
                    .offset(y: titleShown ? 0 : 8)
                    .padding(.bottom, 8)

                Text("Pray without ceasing".uppercased())
                    .appFont(size: 12, weight: .semibold, relativeTo: .caption)
                    .tracking(2)
                    .foregroundStyle(Brand.gold)
                    .opacity(taglineShown ? 1 : 0)
                    .offset(y: taglineShown ? 0 : 8)
            }
            .padding(.horizontal, 32)
        }
        .opacity(isVisible ? 1 : 0)
        .task {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75)) {
                iconShown = true
            }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeOut(duration: 0.4)) {
                dividerShown = true
            }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeOut(duration: 0.4)) {
                titleShown = true
            }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeOut(duration: 0.4)) {
                taglineShown = true
            }
            try? await Task.sleep(for: .milliseconds(500))
            onBeginFade()
            withAnimation(.easeInOut(duration: 0.6)) {
                isVisible = false
            }
            try? await Task.sleep(for: .milliseconds(600))
            onFinished()
        }
    }
}
