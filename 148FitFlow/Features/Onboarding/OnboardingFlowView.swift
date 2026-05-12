import SwiftUI

private enum OnboardingPage: Int, CaseIterable {
    case live
    case workouts
    case track

    var title: String {
        switch self {
        case .live: return "Live sport, real energy"
        case .workouts: return "Programs that fit you"
        case .track: return "Track the streak"
        }
    }

    var subtitle: String {
        switch self {
        case .live:
            return "Browse today’s picks, follow odds, stream highlights, and add your own events whenever you want."
        case .workouts:
            return "Build workouts with exercises, bookmark plans to your coupon, and edit routines as you grow stronger."
        case .track:
            return "Set weekly targets, review progress from the menu, and use notifications so you never miss a session."
        }
    }

    var symbolName: String {
        switch self {
        case .live: return "sportscourt.fill"
        case .workouts: return "figure.strengthtraining.traditional"
        case .track: return "chart.line.uptrend.xyaxis"
        }
    }

    var accent: Color {
        switch self {
        case .live: return FitFlowColors.primaryBlue
        case .workouts: return Color(hex: "#0891B2")
        case .track: return FitFlowColors.accentGreen
        }
    }
}

struct OnboardingFlowView: View {
    @Binding var isFinished: Bool

    @State private var page: OnboardingPage = .live

    var body: some View {
        ZStack(alignment: .topTrailing) {
            FitFlowColors.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(OnboardingPage.allCases, id: \.self) { p in
                        pageContent(p)
                            .tag(p)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .animation(.easeInOut, value: page)

                footer
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    .background(FitFlowColors.cardWhite.shadow(color: .black.opacity(0.06), radius: 12, y: -4))
            }

            Button("Skip") {
                finish()
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(FitFlowColors.secondaryText)
            .padding(.trailing, 20)
            .padding(.top, 12)
        }
    }

    private func pageContent(_ p: OnboardingPage) -> some View {
        VStack(spacing: 22) {
            Spacer(minLength: 28)

            ZStack {
                Circle()
                    .fill(p.accent.opacity(0.15))
                    .frame(width: 140, height: 140)
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [p.accent.opacity(0.35), p.accent.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 112, height: 112)
                Image(systemName: p.symbolName)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(p.accent)
                    .symbolRenderingMode(.hierarchical)
            }
            .padding(.bottom, 8)

            Text(p.title)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(FitFlowColors.primaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Text(p.subtitle)
                .font(.system(size: 16))
                .foregroundStyle(FitFlowColors.secondaryText)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 28)

            Spacer(minLength: 120)
        }
    }

    private var footer: some View {
        VStack(spacing: 12) {
            Button(action: primaryAction) {
                Text(page == .track ? "Get started" : "Continue")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(FitFlowColors.accentGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
        }
    }

    private func primaryAction() {
        switch page {
        case .live:
            page = .workouts
        case .workouts:
            page = .track
        case .track:
            finish()
        }
    }

    private func finish() {
        isFinished = true
    }
}

#Preview {
    OnboardingFlowView(isFinished: .constant(false))
}
