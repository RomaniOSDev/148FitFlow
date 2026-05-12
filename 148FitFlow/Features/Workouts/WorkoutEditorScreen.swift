import SwiftUI

struct WorkoutEditorScreen: View {
    @EnvironmentObject private var store: FitFlowStore
    @Environment(\.dismiss) private var dismiss

    /// `nil` means create a new workout.
    let editingPlanId: UUID?

    @State private var name = ""
    @State private var duration = ""
    @State private var calories = ""
    @State private var level = "Medium"
    @State private var category = "Cardio"
    @State private var notes = ""
    @State private var equipment = ""
    @State private var focus = ""
    @State private var exercises: [WorkoutExercise] = []

    private let levels = ["Easy", "Medium", "Hard"]
    private let categories = ["Cardio", "Strength", "Recovery"]

    var body: some View {
        Form {
            Section("Workout") {
                TextField("Name", text: $name)
                TextField("Duration", text: $duration)
                    .textContentType(.none)
                TextField("Calories", text: $calories)
                Picker("Level", selection: $level) {
                    ForEach(levels, id: \.self) { Text($0).tag($0) }
                }
                Picker("Category", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0).tag($0) }
                }
            }

            Section {
                TextField("Target focus (e.g. Legs, Core)", text: $focus)
                TextField("Equipment", text: $equipment)
            } header: {
                Text("Focus & equipment")
            }

            Section {
                TextField("Notes for this workout", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            } header: {
                Text("Notes")
            }

            Section {
                ForEach($exercises) { $ex in
                    Group {
                        TextField("Exercise name", text: $ex.name)
                        HStack {
                            TextField("Sets", text: $ex.sets)
                            TextField("Reps / time", text: $ex.reps)
                        }
                        HStack {
                            TextField("Weight", text: $ex.weight)
                            TextField("Rest (sec)", text: $ex.restSeconds)
                        }
                        TextField("Exercise notes", text: $ex.notes)
                    }
                }
                .onDelete(perform: deleteExercises)

                Button {
                    exercises.append(WorkoutExercise())
                } label: {
                    Label("Add exercise", systemImage: "plus.circle.fill")
                }
            } header: {
                Text("Exercises")
            } footer: {
                Text("Add each movement with sets, reps, optional weight and rest.")
            }

            if editingPlanId != nil {
                Section {
                    Button("Delete workout", role: .destructive) {
                        if let id = editingPlanId {
                            store.deleteWorkout(id: id)
                            dismiss()
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground)
        .navigationTitle(editingPlanId == nil ? "New workout" : "Edit workout")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .onAppear(perform: loadDraft)
    }

    private func deleteExercises(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
    }

    private func loadDraft() {
        guard let id = editingPlanId,
              let p = store.plans.first(where: { $0.id == id }) else {
            if exercises.isEmpty {
                exercises = [WorkoutExercise()]
            }
            return
        }
        name = p.name
        duration = p.duration
        calories = p.calories
        level = p.level
        category = p.category
        notes = p.notes
        equipment = p.equipment
        focus = p.focus
        exercises = p.exercises.isEmpty ? [WorkoutExercise()] : p.exercises
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let finalExercises: [WorkoutExercise] = exercises.compactMap { ex in
            let n = ex.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !n.isEmpty else { return nil }
            var e = ex
            e.name = n
            return e
        }

        if let id = editingPlanId {
            guard var p = store.plans.first(where: { $0.id == id }) else { return }
            p.name = trimmed
            p.duration = duration
            p.calories = calories
            p.level = level
            p.category = category
            p.notes = notes
            p.equipment = equipment
            p.focus = focus
            p.exercises = finalExercises
            store.updateWorkout(p)
        } else {
            let plan = WorkoutPlan(
                id: UUID(),
                name: trimmed,
                duration: duration.isEmpty ? "—" : duration,
                calories: calories.isEmpty ? "—" : calories,
                level: level,
                category: category,
                notes: notes,
                equipment: equipment,
                focus: focus,
                exercises: finalExercises
            )
            store.addWorkout(plan)
        }
        dismiss()
    }
}
