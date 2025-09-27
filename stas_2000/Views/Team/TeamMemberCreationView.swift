//
//  TeamMemberCreationView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct TeamMemberCreationView: View {
    let onSave: (TeamMember) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var email = ""
    @State private var selectedRole: TeamMember.Role = .member
    @State private var department = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter full name", text: $name)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter email address", text: $email)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Role")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(TeamMember.Role.allCases, id: \.self) { role in
                                Button(action: {
                                    selectedRole = role
                                }) {
                                    Text(role.rawValue)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(selectedRole == role ? Color(hex: "#3e4464") ?? .blue : .white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(selectedRole == role ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                                        .cornerRadius(8)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Department")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        TextField("Enter department", text: $department)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                }
                .padding(16)
            }
            .background(Color(hex: "#3e4464") ?? .blue)
            .navigationTitle("New Team Member")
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
                        saveMember()
                    }
                    .disabled(name.isEmpty || email.isEmpty)
                    .foregroundColor((name.isEmpty || email.isEmpty) ? .white.opacity(0.4) : Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func saveMember() {
        let member = TeamMember(
            name: name,
            email: email,
            role: selectedRole,
            department: department
        )
        
        onSave(member)
        dismiss()
    }
}

#Preview {
    TeamMemberCreationView { _ in }
}
