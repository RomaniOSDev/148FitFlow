import SwiftUI

struct WorkoutsScreen: View {
    var body: some View {
        NavigationStack {
            TrainingProgramsContent()
        }
        .background(FitFlowColors.appBackground.ignoresSafeArea())
    }
}

/// Shared list so Menu can push the same programs UI without nesting a second `NavigationStack`.
struct TrainingProgramsContent: View {
    @EnvironmentObject private var store: FitFlowStore
    @State private var selectedFilter = "All"
    @State private var showAddSheet = false
    @State private var planToEdit: WorkoutPlan?
    private let filters = ["All", "Cardio", "Strength", "Recovery"]

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Training Programs")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(FitFlowColors.primaryText)
                    HStack(spacing: 8) {
                        ForEach(filters, id: \.self) { filter in
                            Button {
                                selectedFilter = filter
                            } label: {
                                chip(filter, active: selectedFilter == filter)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .listRowInsets(EdgeInsets(top: 12, leading: 14, bottom: 8, trailing: 14))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            Section {
                ForEach(filteredPlans) { item in
                    WorkoutCardContainer {
                        VStack(spacing: 0) {
                            NavigationLink {
                                WorkoutDetailScreen(planId: item.id, showAddToCoupon: true)
                            } label: {
                                WorkoutCardMainContent(plan: item)
                            }
                            .buttonStyle(.plain)

                            Rectangle()
                                .fill(FitFlowColors.cardBorder.opacity(0.85))
                                .frame(height: 0.5)

                            WorkoutCardCouponStrip(isInCoupon: store.isSaved(item)) {
                                store.toggleSaved(item)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10))
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            store.deleteWorkout(id: item.id)
                        } label: {
                            Label("Delete", systemImage: "trash.fill")
                        }
                        Button {
                            planToEdit = item
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(FitFlowColors.primaryBlue)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Workouts")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                WorkoutEditorScreen(editingPlanId: nil)
                    .environmentObject(store)
            }
        }
        .sheet(item: $planToEdit) { plan in
            NavigationStack {
                WorkoutEditorScreen(editingPlanId: plan.id)
                    .environmentObject(store)
            }
        }
    }

    private func chip(_ text: String, active: Bool) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(active ? .white : FitFlowColors.primaryText)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(active ? FitFlowColors.primaryBlue : FitFlowColors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var filteredPlans: [WorkoutPlan] {
        if selectedFilter == "All" {
            return store.plans
        }
        return store.plans.filter { $0.category == selectedFilter }
    }
}
