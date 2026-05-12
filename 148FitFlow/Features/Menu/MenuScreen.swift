import StoreKit
import SwiftUI
import UIKit

struct MenuScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    var body: some View {
        NavigationStack {
            List {
                Section("Navigation") {
                    NavigationLink {
                        TrainingProgramsContent()
                    } label: {
                        menuRow("Workout details", icon: "figure.strengthtraining.traditional")
                    }
                    NavigationLink {
                        AppProgressScreen()
                    } label: {
                        menuRow("Progress", icon: "chart.bar.fill")
                    }
                    Toggle(isOn: $store.notificationsEnabled) {
                        Label("Notifications", systemImage: "bell.fill")
                    }
                }

                Section("Account") {
                    NavigationLink {
                        MenuWorkoutTargetEditorScreen()
                    } label: {
                        HStack {
                            Label("Workout target", systemImage: "target")
                            Spacer()
                            Text("\(store.workoutTargetPerWeek) / week")
                                .foregroundStyle(FitFlowColors.secondaryText)
                        }
                    }
                    NavigationLink {
                        MenuCaloriesTargetEditorScreen()
                    } label: {
                        HStack {
                            Label("Calories target", systemImage: "flame")
                            Spacer()
                            Text("\(store.caloriesTargetPerDay) kcal")
                                .foregroundStyle(FitFlowColors.secondaryText)
                        }
                    }
                }

                Section {
                    Button(action: rateApp) {
                        Label("Rate us", systemImage: "star.fill")
                    }
                    Button {
                        openExternalLink(.privacyPolicy)
                    } label: {
                        Label("Privacy", systemImage: "hand.raised.fill")
                    }
                    Button {
                        openExternalLink(.termsOfUse)
                    } label: {
                        Label("Terms", systemImage: "doc.text.fill")
                    }
                }
            }
            .navigationTitle("Menu")
            .scrollContentBackground(.hidden)
            .background(FitFlowColors.appBackground.ignoresSafeArea())
        }
        .tint(FitFlowColors.primaryBlue)
    }

    private func openExternalLink(_ link: FitFlowExternalURL) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func menuRow(_ title: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(FitFlowColors.hintText)
        }
    }
}

private struct MenuWorkoutTargetEditorScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    var body: some View {
        Form {
            Section {
                Stepper("Workouts per week: \(store.workoutTargetPerWeek)", value: $store.workoutTargetPerWeek, in: 1...14)
            } footer: {
                Text("This updates your weekly goal everywhere in the app.")
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Workout target")
    }
}

private struct MenuCaloriesTargetEditorScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    var body: some View {
        Form {
            Section {
                Stepper("Daily calories: \(store.caloriesTargetPerDay)", value: $store.caloriesTargetPerDay, in: 1200...6000, step: 50)
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Calories target")
    }
}
