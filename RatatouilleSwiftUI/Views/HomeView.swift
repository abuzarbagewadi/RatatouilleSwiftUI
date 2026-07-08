import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [AppTheme.deepMint, AppTheme.mint],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    VStack(spacing: 10) {
                        Image(systemName: "sparkles")
                            .font(.title)
                            .foregroundStyle(AppTheme.saffron)

                        Text("Ratatouille")
                            .font(.system(size: 56, weight: .bold, design: .serif))
                            .foregroundStyle(.white)

                        Text("Turn pantry ingredients into Indian recipes")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24)

                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.14))
                            .frame(width: 156, height: 156)

                        Image(systemName: "fork.knife.circle.fill")
                            .font(.system(size: 92, weight: .semibold))
                            .foregroundStyle(.white, AppTheme.saffron)
                    }
                    .accessibilityHidden(true)

                    HStack(spacing: 10) {
                        FeaturePill(icon: "wifi.slash", text: "Offline")
                        FeaturePill(icon: "indianrupeesign.circle", text: "Free")
                        FeaturePill(icon: "leaf", text: "Fresh")
                    }
                    .padding(.horizontal, 18)

                    NavigationLink {
                        PantryView()
                    } label: {
                        Label("Start Cooking", systemImage: "fork.knife")
                            .font(.headline)
                            .foregroundStyle(AppTheme.ink)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
    }
}

private struct FeaturePill: View {
    let icon: String
    let text: String

    var body: some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.white.opacity(0.16))
            .clipShape(Capsule())
    }
}
