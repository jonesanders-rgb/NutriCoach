import SwiftUI

struct FoodLoggerView: View {
    let dependencies: DependencyContainer
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMode = 0
    @State private var searchText = ""
    @State private var parsedItems: [ParsedFoodItem] = []
    @State private var searchResults: [BarcodeProductDTO] = []
    @State private var selectedMealType: MealType = .lunch
    @State private var isProcessing = false
    @State private var showCamera = false
    @State private var showBarcodeScanner = false

    var body: some View {
        VStack(spacing: 0) {
            // Meal type picker
            Picker("Meal", selection: $selectedMealType) {
                ForEach(MealType.allCases) { type in
                    Label(type.displayName, systemImage: type.icon).tag(type)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.top, Theme.Spacing.sm)

            // Input mode tabs
            Picker("Mode", selection: $selectedMode) {
                Text("Text").tag(0)
                Text("Barcode").tag(1)
                Text("Photo").tag(2)
                Text("Search").tag(3)
            }
            .pickerStyle(.segmented)
            .padding()

            switch selectedMode {
            case 0:
                TextInputView(
                    searchText: $searchText,
                    isProcessing: $isProcessing,
                    parsedItems: $parsedItems,
                    nutritionService: dependencies.nutritionService,
                    mealType: selectedMealType,
                    onSave: saveAndDismiss
                )
            case 1:
                BarcodeScannerPlaceholderView(
                    barcodeService: dependencies.barcodeService,
                    mealType: selectedMealType,
                    onSave: saveAndDismiss
                )
            case 2:
                PhotoCapturePlaceholderView(
                    photoService: dependencies.photoAnalysisService,
                    mealType: selectedMealType
                )
            case 3:
                FoodSearchView(
                    nutritionService: dependencies.nutritionService,
                    mealType: selectedMealType,
                    onSave: saveAndDismiss
                )
            default:
                EmptyView()
            }
        }
        .navigationTitle("Log Food")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
    }

    private func saveAndDismiss() {
        dismiss()
    }
}

// MARK: - Text Input

struct TextInputView: View {
    @Binding var searchText: String
    @Binding var isProcessing: Bool
    @Binding var parsedItems: [ParsedFoodItem]
    let nutritionService: NutritionService
    let mealType: MealType
    let onSave: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Describe what you ate")
                    .font(Theme.Fonts.headline)
                TextField("e.g., 2 eggs, toast with butter, coffee with milk", text: $searchText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6)

                Button {
                    Task { await parseText() }
                } label: {
                    if isProcessing {
                        ProgressView().tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    } else {
                        Label("Analyze with AI", systemImage: "sparkles")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                }
                .background(Theme.Colors.primary)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                .disabled(searchText.isEmpty || isProcessing)
            }
            .padding(.horizontal)

            // Parsed results
            if !parsedItems.isEmpty {
                List {
                    ForEach(parsedItems) { item in
                        ParsedFoodRow(item: item) {
                            Task { await saveItem(item) }
                        }
                    }
                }
                .listStyle(.plain)
            } else {
                Spacer()
                ContentUnavailableView(
                    "Describe Your Food",
                    systemImage: "text.bubble",
                    description: Text("Type what you ate and our AI will identify the foods and estimate nutrition")
                )
                Spacer()
            }
        }
    }

    private func parseText() async {
        isProcessing = true
        defer { isProcessing = false }
        if let response = try? await nutritionService.parseText(searchText, mealType: mealType) {
            parsedItems = response.items
        }
    }

    private func saveItem(_ item: ParsedFoodItem) async {
        let request = FoodEntryRequest(
            name: item.name,
            brand: nil,
            servingSize: item.servingSize,
            servingUnit: item.servingUnit,
            quantity: item.quantity ?? 1,
            calories: item.calories,
            proteinG: item.proteinG,
            carbsG: item.carbsG,
            fatG: item.fatG,
            fiberG: item.fiberG,
            sugarG: nil,
            sodiumMg: nil,
            source: "text",
            barcode: nil,
            mealType: mealType.rawValue,
            loggedAt: nil
        )
        _ = try? await nutritionService.createEntry(request)
        parsedItems.removeAll { $0.id == item.id }
        if parsedItems.isEmpty { onSave() }
    }
}

struct ParsedFoodRow: View {
    let item: ParsedFoodItem
    let onAdd: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(Theme.Fonts.body)
                HStack(spacing: 12) {
                    Text("\(Int(item.calories ?? 0)) kcal")
                        .font(Theme.Fonts.caption)
                        .bold()
                    Text("P:\(Int(item.proteinG ?? 0))g")
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(Theme.Colors.protein)
                    Text("C:\(Int(item.carbsG ?? 0))g")
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(Theme.Colors.carbs)
                    Text("F:\(Int(item.fatG ?? 0))g")
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(Theme.Colors.fat)
                }
            }
            Spacer()
            Button("Add", action: onAdd)
                .buttonStyle(.borderedProminent)
                .tint(Theme.Colors.primary)
        }
    }
}

// MARK: - Barcode Scanner Placeholder

struct BarcodeScannerPlaceholderView: View {
    let barcodeService: BarcodeService
    let mealType: MealType
    let onSave: () -> Void
    @State private var barcodeText = ""
    @State private var product: BarcodeProductDTO?
    @State private var isLoading = false
    @State private var errorMsg: String?

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "barcode.viewfinder")
                .font(.system(size: 80))
                .foregroundStyle(Theme.Colors.primary.opacity(0.5))

            Text("Camera barcode scanning available on device")
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)

            // Manual barcode entry for simulator
            HStack {
                TextField("Enter barcode manually", text: $barcodeText)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                Button("Lookup") {
                    Task { await lookupBarcode() }
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.Colors.primary)
                .disabled(barcodeText.isEmpty || isLoading)
            }
            .padding(.horizontal)

            if isLoading {
                ProgressView("Looking up product...")
            }

            if let product {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(product.name).font(Theme.Fonts.headline)
                    if let brand = product.brand { Text(brand).font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textSecondary) }
                    HStack(spacing: 16) {
                        Text("\(Int(product.calories ?? 0)) kcal").bold()
                        Text("P:\(Int(product.proteinG ?? 0))g").foregroundStyle(Theme.Colors.protein)
                        Text("C:\(Int(product.carbsG ?? 0))g").foregroundStyle(Theme.Colors.carbs)
                        Text("F:\(Int(product.fatG ?? 0))g").foregroundStyle(Theme.Colors.fat)
                    }
                    .font(Theme.Fonts.caption)
                }
                .padding()
                .background(Theme.Colors.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                .padding(.horizontal)
            }

            if let err = errorMsg {
                Text(err).font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.destructive)
            }

            Spacer()
        }
        .padding(.top, Theme.Spacing.xl)
    }

    private func lookupBarcode() async {
        isLoading = true
        errorMsg = nil
        defer { isLoading = false }
        do {
            product = try await barcodeService.lookupBarcode(barcodeText)
        } catch {
            errorMsg = "Product not found"
        }
    }
}

// MARK: - Photo Capture Placeholder

struct PhotoCapturePlaceholderView: View {
    let photoService: PhotoAnalysisService
    let mealType: MealType

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "camera.fill")
                .font(.system(size: 80))
                .foregroundStyle(Theme.Colors.primary.opacity(0.5))

            Text("Take a Photo of Your Food")
                .font(Theme.Fonts.title)

            Text("Our AI will identify the foods and estimate nutrition information")
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)

            Button {
                // Camera capture handled by CameraManager on device
            } label: {
                Label("Open Camera", systemImage: "camera.fill")
                    .font(Theme.Fonts.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .background(Theme.Colors.primary)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
            .padding(.horizontal, Theme.Spacing.xl)

            Spacer()
        }
        .padding(.top, Theme.Spacing.xl)
    }
}

// MARK: - Food Search

struct FoodSearchView: View {
    let nutritionService: NutritionService
    let mealType: MealType
    let onSave: () -> Void
    @State private var query = ""
    @State private var results: [BarcodeProductDTO] = []
    @State private var isSearching = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.Colors.textSecondary)
                TextField("Search foods...", text: $query)
                    .textFieldStyle(.plain)
                    .onSubmit { Task { await search() } }
                if isSearching {
                    ProgressView()
                }
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.Colors.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
            .padding(.horizontal)
            .padding(.top, Theme.Spacing.sm)

            if results.isEmpty && !query.isEmpty && !isSearching {
                ContentUnavailableView.search(text: query)
            } else {
                List(results, id: \.name) { food in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(food.name).font(Theme.Fonts.body)
                            if let brand = food.brand {
                                Text(brand).font(Theme.Fonts.caption).foregroundStyle(Theme.Colors.textSecondary)
                            }
                        }
                        Spacer()
                        Text("\(Int(food.calories ?? 0)) kcal")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                }
                .listStyle(.plain)
            }
        }
        .onChange(of: query) { _, newValue in
            guard newValue.count >= 2 else { results = []; return }
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                await search()
            }
        }
    }

    private func search() async {
        guard query.count >= 2 else { return }
        isSearching = true
        defer { isSearching = false }
        results = (try? await nutritionService.searchFood(query: query)) ?? []
    }
}
