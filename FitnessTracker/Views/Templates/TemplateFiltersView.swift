import SwiftUI

struct TemplateFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCategory: WorkoutTemplateCategory?
    @Binding var selectedDifficulty: DifficultyLevel?
    @Binding var filterOption: TemplateFilterOption
    @Binding var sortOption: TemplateSortOption
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Filter Options Section
                    filterOptionsSection
                    
                    // Category Filter Section
                    categoryFilterSection
                    
                    // Difficulty Filter Section
                    difficultyFilterSection
                    
                    // Sort Options Section
                    sortOptionsSection
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Filters & Sort")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        resetFilters()
                    }
                    .foregroundColor(.blue)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private var filterOptionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Filter By")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(TemplateFilterOption.allCases, id: \.self) { option in
                    FilterOptionRow(
                        option: option,
                        isSelected: filterOption == option,
                        action: { filterOption = option }
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var categoryFilterSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Category")
                .font(.headline)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    CategoryFilterChip(
                        title: "All Categories",
                        isSelected: selectedCategory == nil,
                        action: { selectedCategory = nil }
                    )
                    
                    ForEach(WorkoutTemplateCategory.allCases, id: \.self) { category in
                        CategoryFilterChip(
                            category: category,
                            isSelected: selectedCategory == category,
                            action: { selectedCategory = category }
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var difficultyFilterSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Difficulty Level")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                DifficultyFilterChip(
                    title: "All Levels",
                    isSelected: selectedDifficulty == nil,
                    action: { selectedDifficulty = nil }
                )
                
                ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                    DifficultyFilterChip(
                        difficulty: difficulty,
                        isSelected: selectedDifficulty == difficulty,
                        action: { selectedDifficulty = difficulty }
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var sortOptionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Sort By")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(TemplateSortOption.allCases, id: \.self) { option in
                    SortOptionRow(
                        option: option,
                        isSelected: sortOption == option,
                        action: { sortOption = option }
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private func resetFilters() {
        selectedCategory = nil
        selectedDifficulty = nil
        filterOption = .all
        sortOption = .newest
    }
}

// MARK: - Supporting Views

struct FilterOptionRow: View {
    let option: TemplateFilterOption
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: option.icon)
                    .frame(width: 24)
                    .foregroundColor(isSelected ? .blue : .secondary)
                
                Text(option.displayName)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SortOptionRow: View {
    let option: TemplateSortOption
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(option.displayName)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CategoryFilterChip: View {
    let title: String?
    let category: WorkoutTemplateCategory?
    let isSelected: Bool
    let action: () -> Void
    
    init(title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.category = nil
        self.isSelected = isSelected
        self.action = action
    }
    
    init(category: WorkoutTemplateCategory, isSelected: Bool, action: @escaping () -> Void) {
        self.title = nil
        self.category = category
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let category = category {
                    Image(systemName: category.icon)
                        .font(.caption)
                    Text(category.displayName)
                } else if let title = title {
                    Text(title)
                }
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                isSelected ? 
                (category?.color ?? .blue) : 
                Color(.systemGray6)
            )
            .cornerRadius(20)
        }
    }
}

struct DifficultyFilterChip: View {
    let title: String?
    let difficulty: DifficultyLevel?
    let isSelected: Bool
    let action: () -> Void
    
    init(title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.difficulty = nil
        self.isSelected = isSelected
        self.action = action
    }
    
    init(difficulty: DifficultyLevel, isSelected: Bool, action: @escaping () -> Void) {
        self.title = nil
        self.difficulty = difficulty
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            if let difficulty = difficulty {
                Text(difficulty.displayName)
            } else if let title = title {
                Text(title)
            }
        }
        .font(.subheadline)
        .fontWeight(.medium)
        .foregroundColor(isSelected ? .white : .primary)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            isSelected ? 
            (difficulty?.color ?? .blue) : 
            Color(.systemGray6)
        )
        .cornerRadius(20)
    }
}

#Preview {
    TemplateFiltersView(
        selectedCategory: .constant(nil),
        selectedDifficulty: .constant(nil),
        filterOption: .constant(.all),
        sortOption: .constant(.newest)
    )
}
