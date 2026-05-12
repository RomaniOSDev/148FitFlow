import SwiftUI

enum WorkoutCardStyle {
    static func categoryAccent(_ category: String) -> Color {
        switch category {
        case "Cardio": return FitFlowColors.primaryBlue
        case "Strength": return Color(hex: "#0891B2")
        case "Recovery": return Color(hex: "#8B5CF6")
        default: return FitFlowColors.primaryBlue
        }
    }

    static func categoryIcon(_ category: String) -> String {
        switch category {
        case "Cardio": return "heart.circle.fill"
        case "Strength": return "dumbbell.fill"
        case "Recovery": return "leaf.fill"
        default: return "figure.run"
        }
    }

    static func levelColors(_ level: String) -> (foreground: Color, background: Color) {
        switch level {
        case "Easy":
            return (FitFlowColors.accentGreen, FitFlowColors.accentGreen.opacity(0.14))
        case "Hard":
            return (Color(hex: "#DC2626"), Color(hex: "#DC2626").opacity(0.12))
        default:
            return (FitFlowColors.primaryBlue, FitFlowColors.primaryBlue.opacity(0.12))
        }
    }
}

/// Tappable header of the card (use inside `NavigationLink`).
struct WorkoutCardMainContent: View {
    let plan: WorkoutPlan

    private var accent: Color { WorkoutCardStyle.categoryAccent(plan.category) }
    private var levelPair: (foreground: Color, background: Color) {
        WorkoutCardStyle.levelColors(plan.level)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            accent
                .frame(height: 3)
                .frame(maxWidth: .infinity)

            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.14))
                        .frame(width: 48, height: 48)
                    Image(systemName: WorkoutCardStyle.categoryIcon(plan.category))
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(accent)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(plan.name)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(FitFlowColors.primaryText)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                        Spacer(minLength: 8)
                        Text(plan.level)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(levelPair.foreground)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(levelPair.background)
                            .clipShape(Capsule())
                    }

                    HStack(spacing: 8) {
                        workoutStatChip(icon: "clock.fill", label: plan.duration)
                        workoutStatChip(icon: "flame.fill", label: plan.calories)
                        if !plan.exercises.isEmpty {
                            workoutStatChip(
                                icon: "list.bullet.rectangle.fill",
                                label: "\(plan.exercises.count) exercises"
                            )
                        }
                    }

                    if !plan.focus.isEmpty {
                        Text(plan.focus)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(FitFlowColors.secondaryText)
                            .lineLimit(2)
                    }

                    Text(plan.category)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(accent.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(FitFlowColors.hintText.opacity(0.9))
                    .padding(.top, 4)
            }
            .padding(14)
        }
        .background(
            ZStack {
                FitFlowColors.cardWhite
                LinearGradient(
                    colors: [
                        FitFlowColors.cardHeader.opacity(0.9),
                        FitFlowColors.cardWhite.opacity(0.35)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
    }

    private func workoutStatChip(icon: String, label: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(label)
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundStyle(FitFlowColors.secondaryText)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(FitFlowColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(FitFlowColors.cardBorder.opacity(0.6), lineWidth: 0.5)
        )
    }
}

/// Bottom action strip for coupon — place outside `NavigationLink`.
struct WorkoutCardCouponStrip: View {
    let isInCoupon: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: isInCoupon ? "bookmark.slash.fill" : "bookmark.fill")
                    .font(.system(size: 14, weight: .semibold))
                Text(isInCoupon ? "Remove from Coupon" : "Add to Coupon")
                    .font(.system(size: 13, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(isInCoupon ? FitFlowColors.hintText : FitFlowColors.accentGreen)
        }
        .buttonStyle(.plain)
    }
}

/// Full card wrapper: rounded rect, hairline border, soft shadow.
struct WorkoutCardContainer<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 5)
    }
}
