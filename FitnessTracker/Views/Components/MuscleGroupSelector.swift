import SwiftUI

/// Selectable muscle group component for routine building
struct MuscleGroupSelector: View {
    let muscle: MuscleGroup
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(muscle.displayName)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(8)
                .scaleEffect(isSelected ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// Equipment selector component for routine building
struct EquipmentSelector: View {
    @Binding var selectedEquipment: [String]
    let onChange: () -> Void
    
    @State private var showingEquipmentPicker = false
    
    private let commonEquipment = [
        "Dumbbells", "Barbell", "Pull-up Bar", "Bench", "Resistance Bands",
        "Kettlebell", "Cable Machine", "Exercise Ball", "Foam Roller", "Mat"
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Available Equipment")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Button("Select") {
                    showingEquipmentPicker = true
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            if selectedEquipment.isEmpty {
                Text("No equipment selected (bodyweight exercises only)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 6) {
                    ForEach(selectedEquipment, id: \.self) { equipment in
                        HStack {
                            Text(equipment)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .cornerRadius(6)
                            
                            Spacer()
                            
                            Button(action: {
                                selectedEquipment.removeAll { $0 == equipment }
                                onChange()
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.red)
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingEquipmentPicker) {
            EquipmentPickerSheet(
                selectedEquipment: $selectedEquipment,
                availableEquipment: commonEquipment,
                onChange: onChange
            )
        }
    }
}

/// Equipment picker sheet
struct EquipmentPickerSheet: View {
    @Binding var selectedEquipment: [String]
    let availableEquipment: [String]
    let onChange: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var customEquipment = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Add custom equipment
                VStack(alignment: .leading, spacing: 8) {
                    Text("Add Custom Equipment")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    HStack {
                        TextField("Equipment name", text: $customEquipment)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Button("Add") {
                            let trimmed = customEquipment.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !trimmed.isEmpty && !selectedEquipment.contains(trimmed) {
                                selectedEquipment.append(trimmed)
                                customEquipment = ""
                                onChange()
                            }
                        }
                        .disabled(customEquipment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
                .background(Color(.systemGray6))
                
                // Common equipment list
                List {
                    Section("Common Equipment") {
                        ForEach(availableEquipment, id: \.self) { equipment in
                            HStack {
                                Text(equipment)
                                
                                Spacer()
                                
                                if selectedEquipment.contains(equipment) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedEquipment.contains(equipment) {
                                    selectedEquipment.removeAll { $0 == equipment }
                                } else {
                                    selectedEquipment.append(equipment)
                                }
                                onChange()
                            }
                        }
                    }
                    
                    if !selectedEquipment.filter({ !availableEquipment.contains($0) }).isEmpty {
                        Section("Custom Equipment") {
                            ForEach(selectedEquipment.filter({ !availableEquipment.contains($0) }), id: \.self) { equipment in
                                HStack {
                                    Text(equipment)
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        selectedEquipment.removeAll { $0 == equipment }
                                        onChange()
                                    }) {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Equipment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        MuscleGroupSelector(
            muscle: .chest,
            isSelected: true,
            onTap: {}
        )
        
        MuscleGroupSelector(
            muscle: .shoulders,
            isSelected: false,
            onTap: {}
        )
        
        EquipmentSelector(
            selectedEquipment: .constant(["Dumbbells", "Bench"]),
            onChange: {}
        )
    }
    .padding()
}
