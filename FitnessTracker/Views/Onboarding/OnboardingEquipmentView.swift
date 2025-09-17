import SwiftUI

/// Equipment selection view for onboarding
struct OnboardingEquipmentView: View {
    @State private var selectedEquipment: Set<String> = []
    @State private var searchText = ""
    @State private var showingCustomEquipment = false
    @State private var customEquipmentName = ""
    
    let currentEquipment: [String]
    let userGoals: [UserGoal]
    
    let onUpdate: ([String]) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void
    
    init(
        currentEquipment: [String],
        userGoals: [UserGoal],
        onUpdate: @escaping ([String]) -> Void,
        onContinue: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.currentEquipment = currentEquipment
        self.userGoals = userGoals
        self.onUpdate = onUpdate
        self.onContinue = onContinue
        self.onBack = onBack
        
        _selectedEquipment = State(initialValue: Set(currentEquipment))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "dumbbell.fill")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .padding()
                        .background(
                            Circle()
                                .fill(.blue.opacity(0.15))
                        )
                    
                    VStack(spacing: 8) {
                        Text("What equipment do you have?")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("Select your available equipment to get personalized workout recommendations")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 20)
                
                // Recommended Equipment (based on goals)
                if !recommendedEquipment.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(.yellow)
                            
                            Text("Recommended for Your Goals")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(recommendedEquipment, id: \.id) { equipment in
                                EquipmentCard(
                                    equipment: equipment,
                                    isSelected: selectedEquipment.contains(equipment.name),
                                    isRecommended: true,
                                    onTap: {
                                        toggleEquipment(equipment.name)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                
                // Search Bar
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search equipment", text: $searchText)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .padding(.horizontal, 24)
                }
                
                // Equipment Categories
                VStack(spacing: 24) {
                    ForEach(EquipmentCategory.allCases, id: \.self) { category in
                        let categoryEquipment = filteredEquipment(for: category)
                        
                        if !categoryEquipment.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Text(category.displayName)
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                    
                                    Spacer()
                                    
                                    // Category selection count
                                    let categorySelectedCount = categoryEquipment.filter { selectedEquipment.contains($0.name) }.count
                                    if categorySelectedCount > 0 {
                                        Text("\(categorySelectedCount) selected")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(
                                                Capsule()
                                                    .fill(.blue.opacity(0.15))
                                            )
                                    }
                                }
                                .padding(.horizontal, 24)
                                
                                LazyVGrid(columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ], spacing: 12) {
                                    ForEach(categoryEquipment, id: \.id) { equipment in
                                        EquipmentCard(
                                            equipment: equipment,
                                            isSelected: selectedEquipment.contains(equipment.name),
                                            isRecommended: false,
                                            onTap: {
                                                toggleEquipment(equipment.name)
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal, 24)
                            }
                        }
                    }
                }
                
                // Add Custom Equipment
                VStack(alignment: .leading, spacing: 12) {
                    Button(action: {
                        showingCustomEquipment = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                            
                            Text("Add Custom Equipment")
                                .font(.headline)
                                .fontWeight(.medium)
                                .foregroundColor(.blue)
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue, lineWidth: 2)
                        )
                    }
                    .padding(.horizontal, 24)
                }
                
                // Selected Equipment Summary
                if !selectedEquipment.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            
                            Text("Selected Equipment (\(selectedEquipment.count))")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                        }
                        
                        FlowLayout(spacing: 8) {
                            ForEach(Array(selectedEquipment), id: \.self) { equipmentName in
                                HStack(spacing: 6) {
                                    Text(equipmentName)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                    
                                    Button(action: {
                                        toggleEquipment(equipmentName)
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(.blue.opacity(0.2))
                                )
                                .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .padding(.horizontal, 24)
                }
                
                // Navigation Buttons
                HStack(spacing: 16) {
                    Button(action: onBack) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                            Text("Back")
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue, lineWidth: 2)
                        )
                    }
                    
                    Button(action: onContinue) {
                        HStack(spacing: 8) {
                            Text("Continue")
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .searchable(text: $searchText, prompt: "Search equipment")
        .sheet(isPresented: $showingCustomEquipment) {
            CustomEquipmentSheet(
                equipmentName: $customEquipmentName,
                onAdd: { name in
                    if !name.isEmpty && !selectedEquipment.contains(name) {
                        selectedEquipment.insert(name)
                        onUpdate(Array(selectedEquipment))
                    }
                    customEquipmentName = ""
                    showingCustomEquipment = false
                }
            )
        }
    }
    
    // MARK: - Helper Methods
    
    private var recommendedEquipment: [EquipmentOption] {
        var recommendations: [EquipmentOption] = []
        
        // Always recommend bodyweight
        recommendations.append(contentsOf: PredefinedEquipment.equipmentByCategory(.bodyweight))
        
        // Add based on goals
        if userGoals.contains(.gainMuscle) || userGoals.contains(.increaseStrength) {
            recommendations.append(contentsOf: [
                EquipmentOption(name: "Dumbbells", iconName: "dumbbell.fill", category: .free_weights),
                EquipmentOption(name: "Barbell", iconName: "barbell", category: .free_weights)
            ])
        }
        
        if userGoals.contains(.loseWeight) || userGoals.contains(.improveEndurance) {
            recommendations.append(contentsOf: Array(PredefinedEquipment.equipmentByCategory(.cardio).prefix(2)))
        }
        
        if userGoals.contains(.improveFlexibility) || userGoals.contains(.stressRelief) {
            recommendations.append(contentsOf: [
                EquipmentOption(name: "Yoga Mat", iconName: "rectangle", category: .accessories)
            ])
        }
        
        return Array(Set(recommendations)) // Remove duplicates
    }
    
    private func filteredEquipment(for category: EquipmentCategory) -> [EquipmentOption] {
        let categoryEquipment = PredefinedEquipment.equipmentByCategory(category)
        
        if searchText.isEmpty {
            return categoryEquipment
        } else {
            return categoryEquipment.filter { 
                $0.name.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private func toggleEquipment(_ equipmentName: String) {
        if selectedEquipment.contains(equipmentName) {
            selectedEquipment.remove(equipmentName)
        } else {
            selectedEquipment.insert(equipmentName)
        }
        onUpdate(Array(selectedEquipment))
    }
}

// MARK: - Equipment Card

private struct EquipmentCard: View {
    let equipment: EquipmentOption
    let isSelected: Bool
    let isRecommended: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // Icon with selection indicator
                ZStack {
                    Circle()
                        .fill(isSelected ? .blue : .blue.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: equipment.iconName)
                        .font(.title2)
                        .foregroundColor(isSelected ? .white : .blue)
                    
                    // Recommended badge
                    if isRecommended && !isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                            }
                            Spacer()
                        }
                        .frame(width: 50, height: 50)
                    }
                    
                    // Selection checkmark
                    if isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .background(
                                        Circle()
                                            .fill(.blue)
                                            .frame(width: 16, height: 16)
                                    )
                            }
                            Spacer()
                        }
                        .frame(width: 50, height: 50)
                        .offset(x: 8, y: -8)
                    }
                }
                
                // Title
                Text(equipment.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSelected ? .white : .primary)
                    .lineLimit(2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 120)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? .blue : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? .blue : (isRecommended ? .yellow.opacity(0.5) : .clear), lineWidth: 2)
                    )
                    .shadow(
                        color: isSelected ? .blue.opacity(0.3) : .black.opacity(0.05),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: 2
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Custom Equipment Sheet

private struct CustomEquipmentSheet: View {
    @Binding var equipmentName: String
    @Environment(\.dismiss) private var dismiss
    
    let onAdd: (String) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: "plus.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                    
                    Text("Add Custom Equipment")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Enter the name of equipment not in our list")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Equipment Name")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("e.g., Resistance Bands", text: $equipmentName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.blue, lineWidth: 2)
                    )
                    .foregroundColor(.blue)
                    
                    Button("Add Equipment") {
                        onAdd(equipmentName.trimmingCharacters(in: .whitespacesAndNewlines))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: canAdd ? [.blue, .blue.opacity(0.8)] : [.gray, .gray.opacity(0.8)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(!canAdd)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .navigationTitle("Custom Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var canAdd: Bool {
        !equipmentName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}


// MARK: - Preview

#Preview {
    OnboardingEquipmentView(
        currentEquipment: ["Dumbbells"],
        userGoals: [.gainMuscle, .increaseStrength],
        onUpdate: { _ in },
        onContinue: {},
        onBack: {}
    )
}
