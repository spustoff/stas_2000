//
//  HabitCreationView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct HabitCreationView: View {
    let onSave: (Habit) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var description = ""
    @State private var selectedCategory: Habit.HabitCategory = .productivity
    @State private var selectedFrequency: Habit.HabitFrequency = .daily
    @State private var targetValue = 1
    @State private var unit = "times"
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Habit Title")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter habit title", text: $title)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter habit description", text: $description)
                            .textFieldStyle(CustomTextFieldStyle())
                            .lineLimit(2)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Category")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(Habit.HabitCategory.allCases, id: \.self) { category in
                                Button(action: {
                                    selectedCategory = category
                                }) {
                                    HStack {
                                        Image(systemName: category.iconName)
                                            .font(.system(size: 14))
                                        
                                        Text(category.rawValue)
                                            .font(.system(size: 12, weight: .medium))
                                            .lineLimit(1)
                                    }
                                    .foregroundColor(selectedCategory == category ? Color(hex: "#3e4464") ?? .blue : .white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(selectedCategory == category ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Frequency")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        HStack(spacing: 12) {
                            ForEach(Habit.HabitFrequency.allCases, id: \.self) { frequency in
                                Button(action: {
                                    selectedFrequency = frequency
                                }) {
                                    Text(frequency.rawValue)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(selectedFrequency == frequency ? Color(hex: "#3e4464") ?? .blue : .white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(selectedFrequency == frequency ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                                        .cornerRadius(16)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.8))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveHabit()
                    }
                    .disabled(title.isEmpty)
                    .foregroundColor(title.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func saveHabit() {
        // Create a dummy user ID - in a real app, this would be the current user
        let dummyUserId = UUID()
        
        let habit = Habit(
            title: title,
            description: description,
            category: selectedCategory,
            frequency: selectedFrequency,
            targetValue: targetValue,
            unit: unit,
            userId: dummyUserId
        )
        
        onSave(habit)
        dismiss()
    }
}

#Preview {
    HabitCreationView { _ in }
}
