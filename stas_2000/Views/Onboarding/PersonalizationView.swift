//
//  PersonalizationView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct PersonalizationView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentStep = 0
    @State private var selectedRole: TeamMember.Role = .member
    @State private var selectedDepartment = ""
    @State private var selectedTaskView: UserPreferences.TaskViewStyle = .list
    @State private var selectedTheme: UserPreferences.AppTheme = .system
    @State private var enableNotifications = true
    @State private var selectedSkills: Set<String> = []
    
    private let totalSteps = 3
    private let availableSkills = [
        "Project Management", "iOS Development", "Android Development", "Web Development",
        "UI/UX Design", "Data Analysis", "Marketing", "Sales", "Customer Support",
        "DevOps", "Quality Assurance", "Business Analysis", "Product Management"
    ]
    
    private let departments = [
        "Engineering", "Product", "Design", "Marketing", "Sales", "Operations",
        "Human Resources", "Finance", "Customer Success", "Data & Analytics"
    ]
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(hex: "#3e4464") ?? .blue,
                    Color(hex: "#3e4464")?.opacity(0.8) ?? .blue.opacity(0.8)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    Text("Let's personalize your experience")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    // Progress bar
                    ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                        .progressViewStyle(LinearProgressViewStyle(tint: Color(hex: "#fcc418") ?? .yellow))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                        .padding(.horizontal, 32)
                    
                    Text("Step \(currentStep + 1) of \(totalSteps)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 60)
                .padding(.bottom, 40)
                
                // Content
                ScrollView {
                    VStack(spacing: 32) {
                        switch currentStep {
                        case 0:
                            RoleAndDepartmentStep(selectedRole: $selectedRole, selectedDepartment: $selectedDepartment, departments: departments)
                        case 1:
                            SkillsStep(selectedSkills: $selectedSkills, availableSkills: availableSkills)
                        case 2:
                            PreferencesStep(selectedTaskView: $selectedTaskView, selectedTheme: $selectedTheme, enableNotifications: $enableNotifications)
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, 32)
                }
                
                Spacer()
                
                // Navigation buttons
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        if currentStep > 0 {
                            Button("Back") {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentStep -= 1
                                }
                            }
                            .foregroundColor(.white.opacity(0.8))
                            .font(.system(size: 16, weight: .medium))
                        }
                        
                        Spacer()
                        
                        Button(currentStep == totalSteps - 1 ? "Complete Setup" : "Continue") {
                            if currentStep == totalSteps - 1 {
                                completeOnboarding()
                            } else {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentStep += 1
                                }
                            }
                        }
                        .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color(hex: "#fcc418") ?? .yellow)
                        .cornerRadius(25)
                        .shadow(color: Color(hex: "#fcc418")?.opacity(0.3) ?? .yellow.opacity(0.3), radius: 8, x: 0, y: 4)
                        .disabled(!canContinue)
                        .opacity(canContinue ? 1.0 : 0.6)
                    }
                    .padding(.horizontal, 32)
                    
                    if currentStep < totalSteps - 1 {
                        Button("Skip for now") {
                            completeOnboarding()
                        }
                        .foregroundColor(.white.opacity(0.6))
                        .font(.system(size: 14, weight: .medium))
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var canContinue: Bool {
        switch currentStep {
        case 0:
            return !selectedDepartment.isEmpty
        default:
            return true
        }
    }
    
    private func completeOnboarding() {
        // Create user profile
        let user = TeamMember(
            name: "User",
            email: "user@taskboost.com",
            role: selectedRole,
            department: selectedDepartment.isEmpty ? "General" : selectedDepartment
        )
        
        var mutableUser = user
        mutableUser.skills = Array(selectedSkills)
        mutableUser.preferences.taskViewStyle = selectedTaskView
        mutableUser.preferences.theme = selectedTheme
        mutableUser.preferences.notificationsEnabled = enableNotifications
        
        // Save user data
        Task.detached {
            do {
                let dataService = DataService.shared
                _ = try await dataService.createTeamMember(mutableUser)
                
                var appState = try await dataService.loadAppState()
                appState.currentUser = mutableUser
                appState.hasCompletedOnboarding = true
                try await dataService.saveAppState(appState)
                
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        hasCompletedOnboarding = true
                    }
                }
            } catch {
                print("Error saving user data: \(error)")
                // Still complete onboarding even if save fails
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        hasCompletedOnboarding = true
                    }
                }
            }
        }
    }
}


struct RoleAndDepartmentStep: View {
    @Binding var selectedRole: TeamMember.Role
    @Binding var selectedDepartment: String
    let departments: [String]
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 16) {
                Text("What's your role?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(TeamMember.Role.allCases, id: \.self) { role in
                        Button(action: {
                            selectedRole = role
                        }) {
                            Text(role.rawValue)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(selectedRole == role ? Color(hex: "#3e4464") ?? .blue : .white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(selectedRole == role ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                                .cornerRadius(20)
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 16) {
                Text("Which department?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(departments, id: \.self) { department in
                        Button(action: {
                            selectedDepartment = department
                        }) {
                            Text(department)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(selectedDepartment == department ? Color(hex: "#3e4464") ?? .blue : .white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(selectedDepartment == department ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                                .cornerRadius(20)
                        }
                    }
                }
            }
        }
    }
}

struct SkillsStep: View {
    @Binding var selectedSkills: Set<String>
    let availableSkills: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What are your key skills?")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text("Select up to 5 skills that best describe your expertise")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(availableSkills, id: \.self) { skill in
                    Button(action: {
                        if selectedSkills.contains(skill) {
                            selectedSkills.remove(skill)
                        } else if selectedSkills.count < 5 {
                            selectedSkills.insert(skill)
                        }
                    }) {
                        HStack {
                            Text(skill)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(selectedSkills.contains(skill) ? Color(hex: "#3e4464") ?? .blue : .white)
                            
                            if selectedSkills.contains(skill) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Color(hex: "#3e4464") ?? .blue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(selectedSkills.contains(skill) ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                        .cornerRadius(20)
                    }
                    .disabled(selectedSkills.count >= 5 && !selectedSkills.contains(skill))
                    .opacity(selectedSkills.count >= 5 && !selectedSkills.contains(skill) ? 0.5 : 1.0)
                }
            }
            
            if selectedSkills.count >= 5 {
                Text("Maximum 5 skills selected")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    .padding(.top, 8)
            }
        }
    }
}

struct PreferencesStep: View {
    @Binding var selectedTaskView: UserPreferences.TaskViewStyle
    @Binding var selectedTheme: UserPreferences.AppTheme
    @Binding var enableNotifications: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 16) {
                Text("How do you prefer to view tasks?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    ForEach(UserPreferences.TaskViewStyle.allCases, id: \.self) { style in
                        Button(action: {
                            selectedTaskView = style
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: iconForTaskView(style))
                                    .font(.system(size: 24))
                                    .foregroundColor(selectedTaskView == style ? Color(hex: "#3e4464") ?? .blue : .white)
                                
                                Text(style.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(selectedTaskView == style ? Color(hex: "#3e4464") ?? .blue : .white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(selectedTaskView == style ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 16) {
                Text("Choose your theme")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    ForEach(UserPreferences.AppTheme.allCases, id: \.self) { theme in
                        Button(action: {
                            selectedTheme = theme
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: iconForTheme(theme))
                                    .font(.system(size: 24))
                                    .foregroundColor(selectedTheme == theme ? Color(hex: "#3e4464") ?? .blue : .white)
                                
                                Text(theme.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(selectedTheme == theme ? Color(hex: "#3e4464") ?? .blue : .white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(selectedTheme == theme ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Enable notifications")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text("Get notified about task updates, deadlines, and team messages")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $enableNotifications)
                        .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#fcc418") ?? .yellow))
                }
            }
        }
    }
    
    private func iconForTaskView(_ style: UserPreferences.TaskViewStyle) -> String {
        switch style {
        case .list: return "list.bullet"
        case .kanban: return "rectangle.3.group"
        case .calendar: return "calendar"
        }
    }
    
    private func iconForTheme(_ theme: UserPreferences.AppTheme) -> String {
        switch theme {
        case .system: return "gear"
        case .light: return "sun.max"
        case .dark: return "moon"
        }
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .foregroundColor(.white)
            .font(.system(size: 16))
    }
}

#Preview {
    PersonalizationView(hasCompletedOnboarding: .constant(false))
}
