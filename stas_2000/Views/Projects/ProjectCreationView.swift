//
//  ProjectCreationView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct ProjectCreationView: View {
    let onSave: (Project) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedColor = "#fcc418"
    @State private var endDate = Date()
    @State private var hasEndDate = false
    
    private let colorOptions = ["#fcc418", "#3cc45b", "#007aff", "#af52de", "#ff9500", "#ff3b30"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Project Name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter project name", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter project description", text: $description)
                            .textFieldStyle(CustomTextFieldStyle())
                            .lineLimit(3)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Color")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        HStack(spacing: 12) {
                            ForEach(colorOptions, id: \.self) { color in
                                Button(action: {
                                    selectedColor = color
                                }) {
                                    Circle()
                                        .fill(Color(hex: color) ?? .blue)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: selectedColor == color ? 2 : 0)
                                        )
                                }
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("End Date")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                            
                            Spacer()
                            
                            Toggle("", isOn: $hasEndDate)
                                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#fcc418") ?? .yellow))
                        }
                        
                        if hasEndDate {
                            DatePicker("Select end date", selection: $endDate, displayedComponents: .date)
                                .datePickerStyle(CompactDatePickerStyle())
                                .colorScheme(.dark)
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("New Project")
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
                        saveProject()
                    }
                    .disabled(name.isEmpty)
                    .foregroundColor(name.isEmpty ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func saveProject() {
        // Create a dummy owner ID - in a real app, this would be the current user
        let dummyOwnerId = UUID()
        
        var project = Project(name: name, ownerId: dummyOwnerId)
        project.description = description
        project.color = selectedColor
        if hasEndDate {
            project.endDate = endDate
        }
        
        onSave(project)
        dismiss()
    }
}

#Preview {
    ProjectCreationView { _ in }
}
