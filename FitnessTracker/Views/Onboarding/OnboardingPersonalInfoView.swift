import SwiftUI

/// Personal information collection view for onboarding
struct OnboardingPersonalInfoView: View {
    @State private var userName: String = ""
    @State private var age: String = ""
    @State private var selectedGender: Gender? = nil
    @State private var selectedUnits: UnitSystem = .metric
    @State private var showingNameError = false
    
    let currentName: String
    let currentAge: Int?
    let currentGender: Gender?
    let currentUnits: UnitSystem
    
    let onUpdate: (String, Int?, Gender?, UnitSystem) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void
    
    init(
        currentName: String,
        currentAge: Int?,
        currentGender: Gender?,
        currentUnits: UnitSystem,
        onUpdate: @escaping (String, Int?, Gender?, UnitSystem) -> Void,
        onContinue: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.currentName = currentName
        self.currentAge = currentAge
        self.currentGender = currentGender
        self.currentUnits = currentUnits
        self.onUpdate = onUpdate
        self.onContinue = onContinue
        self.onBack = onBack
        
        // Initialize state with current values
        _userName = State(initialValue: currentName)
        _age = State(initialValue: currentAge != nil ? String(currentAge!) : "")
        _selectedGender = State(initialValue: currentGender)
        _selectedUnits = State(initialValue: currentUnits)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "person.fill")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .padding()
                        .background(
                            Circle()
                                .fill(.blue.opacity(0.15))
                        )
                    
                    VStack(spacing: 8) {
                        Text("Tell us about yourself")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("This helps us personalize your fitness experience")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 20)
                
                // Form Fields
                VStack(spacing: 24) {
                    // Name Field (Required)
                    VStack(alignment: .leading, spacing: 8) {
                        Label("What should we call you?", systemImage: "person.crop.circle")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("Enter your name", text: $userName)
                            .textFieldStyle(OnboardingTextFieldStyle(isError: showingNameError))
                            .onChange(of: userName) { oldValue, newValue in
                                if showingNameError && !newValue.isEmpty {
                                    showingNameError = false
                                }
                                updateValues()
                            }
                        
                        if showingNameError {
                            Text("Please enter your name")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Age Field (Optional)
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Age (Optional)", systemImage: "calendar")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("Enter your age", text: $age)
                            .textFieldStyle(OnboardingTextFieldStyle())
                            .keyboardType(.numberPad)
                            .onChange(of: age) { oldValue, newValue in
                                // Limit to reasonable age range
                                if let ageInt = Int(newValue), ageInt > 120 {
                                    age = oldValue
                                } else {
                                    updateValues()
                                }
                            }
                        
                        Text("Helps us provide age-appropriate recommendations")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Gender Selection (Optional)
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Gender (Optional)", systemImage: "person.2")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(Gender.allCases, id: \.self) { gender in
                                GenderSelectionCard(
                                    gender: gender,
                                    isSelected: selectedGender == gender,
                                    onTap: {
                                        selectedGender = gender
                                        updateValues()
                                    }
                                )
                            }
                        }
                        
                        // None option
                        Button(action: {
                            selectedGender = nil
                            updateValues()
                        }) {
                            HStack {
                                Image(systemName: selectedGender == nil ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedGender == nil ? .blue : .secondary)
                                
                                Text("Prefer not to specify")
                                    .foregroundColor(.primary)
                                
                                Spacer()
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Text("Used for personalized recommendations and statistics")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Units Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Preferred Units", systemImage: "ruler")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 12) {
                            ForEach(UnitSystem.allCases, id: \.self) { units in
                                UnitSelectionCard(
                                    units: units,
                                    isSelected: selectedUnits == units,
                                    onTap: {
                                        selectedUnits = units
                                        updateValues()
                                    }
                                )
                            }
                        }
                        
                        Text("Choose your preferred measurement system")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 24)
                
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
                    
                    Button(action: handleContinue) {
                        HStack(spacing: 8) {
                            Text("Continue")
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: canContinue ? [.blue, .blue.opacity(0.8)] : [.gray, .gray.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                    .disabled(!canContinue)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private var canContinue: Bool {
        !userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func updateValues() {
        let ageInt = Int(age.trimmingCharacters(in: .whitespacesAndNewlines))
        onUpdate(userName, ageInt, selectedGender, selectedUnits)
    }
    
    private func handleContinue() {
        let trimmedName = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedName.isEmpty {
            showingNameError = true
            return
        }
        
        onContinue()
    }
}

// MARK: - Gender Selection Card

private struct GenderSelectionCard: View {
    let gender: Gender
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: iconForGender(gender))
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : .blue)
                
                Text(gender.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? .blue : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? .blue : .clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func iconForGender(_ gender: Gender) -> String {
        switch gender {
        case .male:
            return "person.fill"
        case .female:
            return "person.fill"
        case .nonBinary:
            return "person.fill"
        case .preferNotToSay:
            return "questionmark.circle.fill"
        }
    }
}

// MARK: - Unit Selection Card

private struct UnitSelectionCard: View {
    let units: UnitSystem
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .blue : .secondary)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(units.displayName)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text("Weight: \(units.weightUnit), Height: \(units.heightUnit)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? .blue : .clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Custom Text Field Style

private struct OnboardingTextFieldStyle: TextFieldStyle {
    let isError: Bool
    
    init(isError: Bool = false) {
        self.isError = isError
    }
    
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isError ? .red : .clear, lineWidth: 2)
                    )
            )
    }
}

// MARK: - Preview

#Preview {
    OnboardingPersonalInfoView(
        currentName: "",
        currentAge: nil,
        currentGender: nil,
        currentUnits: .metric,
        onUpdate: { _, _, _, _ in },
        onContinue: {},
        onBack: {}
    )
}
