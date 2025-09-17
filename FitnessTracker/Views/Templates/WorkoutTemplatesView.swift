import SwiftUI
import CoreData

struct WorkoutTemplatesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var templateRepository: WorkoutTemplateRepository?
    @State private var exerciseRepository: ExerciseRepository?
    @State private var searchText = ""
    @State private var selectedCategory: WorkoutTemplateCategory?
    @State private var selectedDifficulty: DifficultyLevel?
    @State private var filterOption: TemplateFilterOption = .all
    @State private var sortOption: TemplateSortOption = .newest
    @State private var showingCreateTemplate = false
    @State private var showingFilters = false
    @State private var selectedTemplate: WorkoutTemplate?
    @State private var showingTemplateDetail = false
    
    private var filteredTemplates: [WorkoutTemplate] {
        guard let repository = templateRepository else { return [] }
        
        let criteria = TemplateSearchCriteria(
            query: searchText.isEmpty ? nil : searchText,
            category: selectedCategory,
            difficultyLevel: selectedDifficulty
        )
        
        let searchResults = repository.searchTemplates(criteria: criteria)
        let filtered = repository.filterTemplates(by: filterOption, category: selectedCategory, difficulty: selectedDifficulty)
        let intersection = Array(Set(searchResults).intersection(Set(filtered)))
        return repository.sortTemplates(intersection, by: sortOption)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if let repository = templateRepository {
                    if repository.isLoading {
                        TemplateLoadingView()
                    } else {
                        templatesContent
                    }
                } else {
                    TemplateLoadingView()
                }
            }
            .navigationTitle("Workout Templates")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingFilters = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateTemplate = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search templates...")
            .sheet(isPresented: $showingCreateTemplate) {
                CreateTemplateView()
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(isPresented: $showingFilters) {
                TemplateFiltersView(
                    selectedCategory: $selectedCategory,
                    selectedDifficulty: $selectedDifficulty,
                    filterOption: $filterOption,
                    sortOption: $sortOption
                )
            }
            .sheet(item: $selectedTemplate) { template in
                TemplateDetailView(template: template)
                    .environment(\.managedObjectContext, viewContext)
            }
            .onAppear {
                setupRepositories()
            }
        }
    }
    
    private var templatesContent: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Filter Chips
                filterChipsSection
                
                // Popular Templates Section
                popularTemplatesSection
                
                // All Templates Section
                allTemplatesSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .refreshable {
            templateRepository?.fetchTemplates()
        }
    }
    
    private var filterChipsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                TemplateFilterChip(
                    title: "All",
                    isSelected: filterOption == .all,
                    action: { filterOption = .all }
                )
                
                TemplateFilterChip(
                    title: "Trending",
                    isSelected: filterOption == .trending,
                    action: { filterOption = .trending }
                )
                
                TemplateFilterChip(
                    title: "My Templates",
                    isSelected: filterOption == .myTemplates,
                    action: { filterOption = .myTemplates }
                )
                
                TemplateFilterChip(
                    title: "Recent",
                    isSelected: filterOption == .recent,
                    action: { filterOption = .recent }
                )
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var popularTemplatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Popular Templates")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(templateRepository?.getPopularTemplates(limit: 5) ?? [], id: \.id) { template in
                        PopularTemplateCard(template: template) {
                            selectedTemplate = template
                            showingTemplateDetail = true
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    private var allTemplatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("All Templates")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                
                Menu {
                    ForEach(TemplateSortOption.allCases, id: \.self) { option in
                        Button(option.displayName) {
                            sortOption = option
                        }
                    }
                } label: {
                    HStack {
                        Text(sortOption.displayName)
                        Image(systemName: "chevron.down")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            
            LazyVStack(spacing: 12) {
                ForEach(filteredTemplates, id: \.id) { template in
                    TemplateCard(template: template) {
                        selectedTemplate = template
                        showingTemplateDetail = true
                    }
                }
            }
        }
    }
    
    private func setupRepositories() {
        if templateRepository == nil {
            templateRepository = WorkoutTemplateRepository(context: viewContext)
        }
        if exerciseRepository == nil {
            exerciseRepository = ExerciseRepository(context: viewContext)
        }
    }
}

// MARK: - Template Card Components

struct TemplateCard: View {
    let template: WorkoutTemplate
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(template.safeName)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        if !template.safeDescription.isEmpty {
                            Text(template.safeDescription)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        CategoryBadge(category: template.templateCategory)
                        TemplateDifficultyBadge(difficulty: template.difficulty)
                    }
                }
                
                HStack {
                    Label("\(template.exerciseCount) exercises", systemImage: "figure.strengthtraining.traditional")
                    
                    Spacer()
                    
                    Label(template.formattedDuration, systemImage: "clock")
                    
                    if template.rating > 0 {
                        Label(template.formattedRating, systemImage: "star.fill")
                            .foregroundColor(.yellow)
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                HStack {
                    ForEach(template.primaryMuscleGroups.prefix(3), id: \.self) { muscle in
                        TemplateMuscleGroupTag(muscleGroup: muscle)
                    }
                    
                    if template.primaryMuscleGroups.count > 3 {
                        Text("+\(template.primaryMuscleGroups.count - 3)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if template.usageCount > 0 {
                        Text("\(template.usageCount) uses")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PopularTemplateCard: View {
    let template: WorkoutTemplate
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    CategoryBadge(category: template.templateCategory)
                    Spacer()
                    TemplateDifficultyBadge(difficulty: template.difficulty)
                }
                
                Text(template.safeName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                
                Text("\(template.exerciseCount) exercises • \(template.formattedDuration)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if template.rating > 0 {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(template.formattedRating)
                            .fontWeight(.medium)
                    }
                    .font(.caption)
                }
            }
            .padding(12)
            .frame(width: 160, alignment: .leading)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CategoryBadge: View {
    let category: WorkoutTemplateCategory
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: category.icon)
            Text(category.displayName)
        }
        .font(.caption2)
        .fontWeight(.medium)
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(category.color)
        .cornerRadius(6)
    }
}

struct TemplateDifficultyBadge: View {
    let difficulty: DifficultyLevel
    
    var body: some View {
        Text(difficulty.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(difficulty.color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(difficulty.color.opacity(0.1))
            .cornerRadius(6)
    }
}

struct TemplateMuscleGroupTag: View {
    let muscleGroup: MuscleGroup
    
    var body: some View {
        Text(muscleGroup.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(.blue)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(4)
    }
}

struct TemplateFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray6))
                .cornerRadius(20)
        }
    }
}

struct TemplateLoadingView: View {
    var body: some View {
        VStack {
            ProgressView()
            Text("Loading templates...")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top, 8)
        }
    }
}

#Preview {
    WorkoutTemplatesView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
