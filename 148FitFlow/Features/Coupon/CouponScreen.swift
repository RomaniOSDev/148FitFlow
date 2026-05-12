import SwiftUI

struct CouponScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "bookmark.circle")
                .font(.system(size: 52))
                .foregroundStyle(FitFlowColors.primaryBlue)
            Text(savedItems.isEmpty ? "No saved plans yet" : "Saved plans ready")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(FitFlowColors.primaryText)
            Text(savedItems.isEmpty ? "Add workouts to your coupon and run everything in one tap." : "You can start all selected plans right now.")
                .font(.system(size: 14))
                .foregroundStyle(FitFlowColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            if !savedItems.isEmpty {
                VStack(spacing: 8) {
                    ForEach(savedItems) { item in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.name).font(.system(size: 14, weight: .bold))
                                Text(couponSubtitle(item))
                                    .font(.system(size: 12))
                                    .foregroundStyle(FitFlowColors.secondaryText)
                            }
                            Spacer()
                            Button {
                                store.toggleSaved(item)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(FitFlowColors.hintText)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .background(FitFlowColors.cardWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal, 10)
            }
            Spacer()
            VStack(spacing: 10) {
                HStack {
                    Text("Total workouts")
                        .foregroundStyle(FitFlowColors.secondaryText)
                    Spacer()
                    Text("\(savedItems.count)")
                        .foregroundStyle(FitFlowColors.primaryText)
                        .fontWeight(.bold)
                }
                Button("Start All") {
                    store.startAllSaved()
                }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(savedItems.isEmpty ? FitFlowColors.hintText : FitFlowColors.accentGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .disabled(savedItems.isEmpty)
            }
            .padding(14)
            .background(FitFlowColors.cardWhite)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
            )
            .padding(.horizontal, 10)
            .padding(.bottom, 10)
        }
        .background(FitFlowColors.appBackground.ignoresSafeArea())
    }

    private var savedItems: [WorkoutPlan] {
        store.plans.filter { store.savedPlans.contains($0.id) }
    }

    private func couponSubtitle(_ plan: WorkoutPlan) -> String {
        var s = "\(plan.duration) • \(plan.calories)"
        if !plan.exercises.isEmpty {
            s += " • \(plan.exercises.count) exercises"
        }
        return s
    }
}
