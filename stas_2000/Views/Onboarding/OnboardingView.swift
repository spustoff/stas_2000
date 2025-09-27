//
//  OnboardingView.swift
//  TaskBoost Road
//
//  Created by TaskBoost Team on 9/27/25.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var showingPersonalization = false
    @Binding var hasCompletedOnboarding: Bool
    
    private let pages = OnboardingPage.allPages
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "#3e4464") ?? .blue,
                    Color(hex: "#3e4464")?.opacity(0.8) ?? .blue.opacity(0.8)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if showingPersonalization {
                PersonalizationView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            } else {
                VStack(spacing: 0) {
                    // Page content
                    TabView(selection: $currentPage) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            OnboardingPageView(page: pages[index])
                                .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .animation(.easeInOut(duration: 0.5), value: currentPage)
                    
                    // Bottom controls
                    VStack(spacing: 24) {
                        // Page indicators
                        HStack(spacing: 8) {
                            ForEach(0..<pages.count, id: \.self) { index in
                                Circle()
                                    .fill(index == currentPage ? Color(hex: "#fcc418") ?? .yellow : Color.white.opacity(0.3))
                                    .frame(width: 8, height: 8)
                                    .scaleEffect(index == currentPage ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.3), value: currentPage)
                            }
                        }
                        
                        // Navigation buttons
                        HStack(spacing: 16) {
                            if currentPage > 0 {
                                Button("Back") {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        currentPage -= 1
                                    }
                                }
                                .foregroundColor(.white.opacity(0.8))
                                .font(.system(size: 16, weight: .medium))
                            }
                            
                            Spacer()
                            
                            Button(currentPage == pages.count - 1 ? "Get Started" : "Next") {
                                if currentPage == pages.count - 1 {
                                    withAnimation(.easeInOut(duration: 0.5)) {
                                        showingPersonalization = true
                                    }
                                } else {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        currentPage += 1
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
                        }
                        .padding(.horizontal, 32)
                        
                        // Skip button
                        if currentPage < pages.count - 1 {
                            Button("Skip") {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    showingPersonalization = true
                                }
                            }
                            .foregroundColor(.white.opacity(0.6))
                            .font(.system(size: 14, weight: .medium))
                        }
                    }
                    .padding(.bottom, 50)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var animateContent = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Illustration
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .scaleEffect(animateContent ? 1.0 : 0.8)
                    .opacity(animateContent ? 1.0 : 0.0)
                
                Image(systemName: page.iconName)
                    .font(.system(size: 80, weight: .light))
                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    .scaleEffect(animateContent ? 1.0 : 0.5)
                    .opacity(animateContent ? 1.0 : 0.0)
            }
            .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2), value: animateContent)
            
            VStack(spacing: 16) {
                // Title
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.4), value: animateContent)
                
                // Description
                Text(page.description)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 32)
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.6), value: animateContent)
            }
            
            // Interactive demo area
            if let demoView = page.demoView {
                VStack {
                    demoView
                }
                .opacity(animateContent ? 1.0 : 0.0)
                .offset(y: animateContent ? 0 : 30)
                .animation(.easeOut(duration: 0.8).delay(0.8), value: animateContent)
            }
            
            Spacer()
        }
        .onAppear {
            animateContent = true
        }
        .onDisappear {
            animateContent = false
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let iconName: String
    let demoView: AnyView?
    
    init(title: String, description: String, iconName: String, demoView: AnyView? = nil) {
        self.title = title
        self.description = description
        self.iconName = iconName
        self.demoView = demoView
    }
    
    static let allPages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to TaskBoost Road",
            description: "The ultimate task management and team collaboration platform designed for business professionals who value efficiency and innovation.",
            iconName: "rocket.fill"
        ),
        
        OnboardingPage(
            title: "Organize & Prioritize",
            description: "Create projects, manage tasks with smart priorities, and track progress with intuitive visual tools that keep your team aligned.",
            iconName: "list.clipboard.fill",
            demoView: AnyView(TaskDemoView())
        ),
        
        OnboardingPage(
            title: "Collaborate Seamlessly",
            description: "Connect with your team through integrated chat, share updates in real-time, and work together more effectively than ever before.",
            iconName: "person.3.fill",
            demoView: AnyView(TeamDemoView())
        ),
        
        OnboardingPage(
            title: "Build Better Habits",
            description: "Develop productivity habits that stick. Track your progress, maintain streaks, and achieve your professional goals with gamified motivation.",
            iconName: "chart.line.uptrend.xyaxis",
            demoView: AnyView(HabitDemoView())
        ),
        
        OnboardingPage(
            title: "Smart Insights",
            description: "Get intelligent suggestions for task delegation, deadline adjustments, and team collaboration opportunities powered by advanced analytics.",
            iconName: "brain.head.profile",
            demoView: AnyView(SmartSuggestionsDemoView())
        )
    ]
}

// MARK: - Demo Views

struct TaskDemoView: View {
    @State private var tasks = ["Design mockups", "Review code", "Team meeting"]
    @State private var completedTasks: Set<String> = []
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(tasks, id: \.self) { task in
                HStack {
                    Button(action: {
                        if completedTasks.contains(task) {
                            completedTasks.remove(task)
                        } else {
                            completedTasks.insert(task)
                        }
                    }) {
                        Image(systemName: completedTasks.contains(task) ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(completedTasks.contains(task) ? Color(hex: "#3cc45b") ?? .green : .white.opacity(0.6))
                            .font(.system(size: 20))
                    }
                    
                    Text(task)
                        .foregroundColor(.white)
                        .strikethrough(completedTasks.contains(task))
                        .opacity(completedTasks.contains(task) ? 0.6 : 1.0)
                    
                    Spacer()
                    
                    Circle()
                        .fill(Color(hex: "#fcc418") ?? .yellow)
                        .frame(width: 8, height: 8)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .padding(.horizontal, 32)
    }
}

struct TeamDemoView: View {
    @State private var messages = ["Great progress on the project!", "Let's sync up tomorrow", "New designs look amazing! 🎨"]
    
    var body: some View {
        VStack(spacing: 8) {
            ForEach(messages, id: \.self) { message in
                HStack {
                    Circle()
                        .fill(Color(hex: "#fcc418") ?? .yellow)
                        .frame(width: 32, height: 32)
                        .overlay(
                            Text("👤")
                                .font(.system(size: 16))
                        )
                    
                    Text(message)
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(16)
                    
                    Spacer()
                }
                .padding(.horizontal, 32)
            }
        }
    }
}

struct HabitDemoView: View {
    @State private var habits = [
        ("Daily Standup", 5),
        ("Code Review", 3),
        ("Learning", 7)
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(habits, id: \.0) { habit in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(habit.0)
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .medium))
                        
                        HStack(spacing: 2) {
                            ForEach(0..<7) { day in
                                Circle()
                                    .fill(day < habit.1 ? Color(hex: "#3cc45b") ?? .green : Color.white.opacity(0.3))
                                    .frame(width: 8, height: 8)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Text("\(habit.1) day streak")
                        .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                        .font(.system(size: 12, weight: .semibold))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .padding(.horizontal, 32)
    }
}

struct SmartSuggestionsDemoView: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Color(hex: "#fcc418") ?? .yellow)
                    .font(.system(size: 16))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Smart Suggestion")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .semibold))
                    
                    Text("Consider delegating the 'API Integration' task to reduce your workload")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.system(size: 12))
                        .lineLimit(2)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
        }
        .padding(.horizontal, 32)
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
