import SwiftUI

// ===================================
//             1. MODELS & MANAGER
// ===================================

enum ProductCategory: String, CaseIterable {
    case eyes = "Eyes"
    case lips = "Lips"
    case face = "Face"
    
    var iconName: String {
        switch self {
        case .eyes: return "eye.circle"
        case .lips: return "mouth.fill"
        case .face: return "face.smiling"
        }
    }
}

// نموذج المنتج
struct Product: Identifiable {
    let id = UUID()
    var name: String
    var category: ProductCategory
    
    var dateAdded: Date = Date()
    var paoMonths: Int?
    var expiryDate: Date?
    
    var isExpired: Bool {
        // Check 1: Expiry Date
        if let expiry = expiryDate, expiry < Date() {
            return true
        }
        
        // Check 2: PAO Limit Date
        if let pao = paoMonths {
            let paoLimitDate = Calendar.current.date(byAdding: .month, value: pao, to: dateAdded) ?? Date.distantFuture
            if paoLimitDate < Date() {
                return true
            }
        }
        
        return false
    }
    
    var statusColor: Color {
        // 1. حالة الانتهاء (أحمر)
        if isExpired {
            return .red
        }
        
        // 2. تحديد أقرب تاريخ انتهاء (PAO أو Expiry)
        var expirationCheckDate: Date? = nil
        
        if let expiry = expiryDate {
            expirationCheckDate = expiry
        }
        
        if let pao = paoMonths {
            let paoLimit = Calendar.current.date(byAdding: .month, value: pao, to: dateAdded)
            if paoLimit != nil && (expirationCheckDate == nil || paoLimit! < expirationCheckDate!) {
                expirationCheckDate = paoLimit
            }
        }
        
        // 3. تحديد اللون بناءً على المدة المتبقية (أصفر=قريب الانتهاء، أخضر=آمن)
        if let checkDate = expirationCheckDate {
            let daysRemaining = Calendar.current.dateComponents([.day], from: Date(), to: checkDate).day ?? 0
            
            if daysRemaining <= 90 { // 3 أشهر أو أقل
                return .yellow
            }
        }
        
        return .green
    }
}

// مدير المنتجات المركزي - ✅ تم تفريغ المصفوفة
class ProductManager: ObservableObject {
    @Published var products: [Product] = [] // **المنتجات الآن فارغة**
    
    func addProduct(product: Product) {
        products.append(product)
        // فرز لعرض المنتجات الأحدث أولاً
        products.sort { $0.dateAdded > $1.dateAdded }
    }
}


// ===================================
//             2. COMPONENTS
// ===================================

// عرض الخلية لاختيار التصنيف (شاشة الإضافة)
struct CategorySelectionView: View {
    let category: ProductCategory
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.pink.opacity(0.15) : Color(.systemGray5))
                    .frame(width: 60, height: 60)
                
                Image(systemName: category.iconName)
                    .font(.largeTitle)
                    .foregroundColor(isSelected ? .pink : .gray)
            }
            Text(category.rawValue)
                .font(.subheadline)
                .foregroundColor(.primary)
        }
    }
}

// مكون مساعد لزر اختيار التاريخ/PAO
struct DateTypeButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(title) {
            action()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 15)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .stroke(isSelected ? Color.pink : Color(.systemGray4), lineWidth: 2)
                .fill(isSelected ? Color.pink.opacity(0.1) : Color.white)
        )
        .foregroundColor(isSelected ? .pink : .gray)
        .font(.subheadline)
    }
}

// مكون خلية المنتج
struct ProductCellView: View {
    let product: Product
    
    var body: some View {
        VStack(spacing: 5) {
            ZStack(alignment: .topTrailing) {
                // الدائرة البيضاء الكبيرة
                Circle()
                    .fill(Color.white)
                    .frame(width: 70, height: 70)
                    .shadow(color: Color.black.opacity(0.1), radius: 5)
                
                // أيقونة التصنيف
                Image(systemName: product.category.iconName)
                    .font(.largeTitle)
                    .foregroundColor(Color(red: 0.8, green: 0.4, blue: 0.5))
                    .offset(x: -8, y: -8)
                
                // مؤشر الحالة
                Circle()
                    .fill(product.statusColor)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                    .offset(x: 5, y: 5)
            }
            .frame(width: 80, height: 80)
            
            Text(product.name)
                .font(.caption)
                .lineLimit(1)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 10)
    }
}

// مكون الرف: يدمج خط الرف مع عرض المنتجات بداخله
struct ShelfView: View {
    let products: [Product]
    let itemsPerShelf = 3 // عدد المنتجات في كل رف
    
    private let gridLayout = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // المنتجات
            LazyVGrid(columns: gridLayout, spacing: 10) {
                ForEach(products) { product in
                    ProductCellView(product: product)
                }
                // لملء الفراغ إذا كان عدد المنتجات أقل من itemsPerShelf
                ForEach(0..<(itemsPerShelf - products.count), id: \.self) { _ in
                    Spacer() // خلية فارغة
                        .frame(width: 70, height: 90)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            
            // خط الرف (Bottom Shelf Line)
            Rectangle()
                .fill(Color.white.opacity(0.9))
                .frame(height: 6)
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                .padding(.horizontal, 16)
        }
        // تحديد ارتفاع ثابت للرف
        .frame(height: 150)
        .padding(.bottom, 30) // مسافة بين الرفوف
    }
}


// ===================================
//             3. PICKER VIEWS
// ===================================

// شاشة اختيار PAO
struct PAOPickerView: View {
    @Environment(\.dismiss) var dismiss
    
    @Binding var selectedPAO: String
    @State private var workingPAO: String
    
    let paoOptions = ["6 Months", "12 Months", "18 Months", "24 Months", "36 Months"]
    
    init(selectedPAO: Binding<String>) {
        self._selectedPAO = selectedPAO
        self._workingPAO = State(initialValue: selectedPAO.wrappedValue)
    }

    var body: some View {
        VStack {
            VStack(spacing: 0) {
                ForEach(paoOptions, id: \.self) { option in
                    Text(option)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .frame(height: 40)
                        .frame(maxWidth: .infinity)
                        .background(workingPAO == option ? Color.pink.opacity(0.1) : Color.white)
                        .overlay(
                            workingPAO == option ? Image(systemName: "checkmark").padding(.leading) : nil,
                            alignment: .leading
                        )
                        .onTapGesture { workingPAO = option }
                    Divider().opacity(option == paoOptions.last ? 0 : 1)
                }
            }
            .background(Color.white)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            .padding()
            
            Button("Save") {
                selectedPAO = workingPAO
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .tint(.pink)
            .padding(.bottom, 20)
        }
    }
}

// شاشة اختيار Expiry Date
struct ExpiryDatePickerView: View {
    @Environment(\.dismiss) var dismiss
    
    @Binding var selectedDate: Date
    @State private var workingDate: Date
    
    init(selectedDate: Binding<Date>) {
        self._selectedDate = selectedDate
        self._workingDate = State(initialValue: selectedDate.wrappedValue)
    }

    var body: some View {
        VStack {
            Text("Select Expiry Date")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top)
            
            DatePicker("", selection: $workingDate, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(height: 200)
                .clipped()
            
            Button("Save") {
                selectedDate = workingDate
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .tint(.pink)
            .padding(.bottom, 20)
        }
    }
}

// ===================================
//             4. APPLICATION FLOW VIEWS
// ===================================

// 4.1. شاشة البداية
struct SplashScreenView: View {
    @State private var isActive = false
    
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.92, blue: 0.93)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // بديل مؤقت لـ image_b8d8fd
                Image(systemName: "wand.and.stars")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150)
                    .foregroundColor(Color(red: 0.8, green: 0.4, blue: 0.5))
                    .shadow(radius: 10)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    self.isActive = true
                }
            }
        }
        .fullScreenCover(isPresented: $isActive) {
            // تمرير مدير المنتجات عبر البيئة
            HomeView()
                .environmentObject(ProductManager())
        }
    }
}

// 4.2. الصفحة الرئيسية (الرفوف)
struct HomeView: View {
    @State private var showingAddProduct = false
    @EnvironmentObject var productManager: ProductManager
    @State private var searchText = ""
    
    // تقسيم المنتجات إلى مجموعات 3 لتطبيق منطق "الرف"
    private var shelfGroups: [[Product]] {
        let filteredProducts = productManager.products.filter {
            searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText)
        }
        return filteredProducts.chunked(into: 3)
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // الخلفية المتدرجة
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.pink.opacity(0.35),
                        Color.white
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // العنوان
                    Text("Hello Gorgeous,")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.3, green: 0.1, blue: 0.2))
                        .padding(.top, 20)
                    
                    // خانة البحث
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Search", text: $searchText)
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                    // منطقة الرفوف (Shelf Area)
                    ScrollView {
                        VStack(spacing: 0) {
                            if productManager.products.isEmpty && searchText.isEmpty {
                                Text("No products added yet. Tap the '+' to add one!")
                                    .foregroundColor(.gray)
                                    .padding(.top, 50)
                            } else {
                                // عرض الرفوف المملوءة بالمنتجات أو التي تحتوي على بحث
                                ForEach(shelfGroups.indices, id: \.self) { index in
                                    ShelfView(products: shelfGroups[index])
                                }
                                
                                // عرض رفوف فارغة (لتكملة 3 رفوف على الأقل)
                                ForEach(shelfGroups.count..<3, id: \.self) { _ in
                                    ShelfView(products: []) // رف فارغ
                                }
                            }
                        }
                        .padding(.top, 40)
                        
                        // مسافة إضافية في الأسفل لزر الإضافة الطافي
                        Spacer().frame(height: 100)
                    }
                }
                
                // زر الإضافة الطافي (+)
                Button(action: { showingAddProduct = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Color.pink)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                }
                .padding(.bottom, 20)
                .alignmentGuide(.bottom) { $0[.bottom] }
            }
            .sheet(isPresented: $showingAddProduct) {
                // تمرير مدير المنتجات
                ProductDetailView()
                    .environmentObject(productManager)
            }
        }
    }
}

// 4.3. شاشة إضافة المنتج
struct ProductDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var productManager: ProductManager
    
    @State private var productName: String = ""
    @State private var selectedCategory: ProductCategory = .lips
    @State private var selectedDateType: String? = nil
    
    @State private var selectedPAOString: String = "12 Months"
    @State private var selectedExpiryDate: Date = Date().addingTimeInterval(365 * 24 * 60 * 60)
    
    @State private var showPAOPicker: Bool = false
    @State private var showExpiryDatePicker: Bool = false
    
    func saveProduct() {
        let paoMonths: Int?
        let paoComponents = selectedPAOString.components(separatedBy: " ")
        if selectedDateType == "PAO" || selectedDateType == "Both" {
            paoMonths = Int(paoComponents.first ?? "0")
        } else {
            paoMonths = nil
        }
        
        let expiry: Date?
        if selectedDateType == "Expiry Date" || selectedDateType == "Both" {
            expiry = selectedExpiryDate
        } else {
            expiry = nil
        }
        
        let newProduct = Product(
            name: productName.isEmpty ? "\(selectedCategory.rawValue) Item" : productName,
            category: selectedCategory,
            dateAdded: Date(),
            paoMonths: paoMonths,
            expiryDate: expiry
        )
        
        productManager.addProduct(product: newProduct)
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.92, blue: 0.93)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                mainContentContainer
            }
        }
        .sheet(isPresented: $showPAOPicker) {
            PAOPickerView(selectedPAO: $selectedPAOString)
                .presentationDetents([.fraction(0.5)])
                .onDisappear { selectedDateType = nil }
        }
        .sheet(isPresented: $showExpiryDatePicker) {
            ExpiryDatePickerView(selectedDate: $selectedExpiryDate)
                .presentationDetents([.fraction(0.5)])
                .onDisappear { selectedDateType = nil }
        }
    }
    
    var mainContentContainer: some View {
        VStack(alignment: .leading, spacing: 25) {
            
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .font(.title3)
                }
            }
            
            // اختيار التصنيف
            VStack(alignment: .leading) {
                Text("Choose the type of your product")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                HStack {
                    ForEach(ProductCategory.allCases, id: \.self) { category in
                        CategorySelectionView(
                            category: category,
                            isSelected: selectedCategory == category
                        )
                        .onTapGesture {
                            selectedCategory = category
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            
            // اسم المنتج
            VStack(alignment: .leading) {
                Text("Product name")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                TextField("MAC Lipstick - Mehr", text: $productName)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
            
            // أزرار PAO و Expiry Date
            VStack(alignment: .leading, spacing: 10) {
                Text("you can select both for the product :")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 15) {
                    DateTypeButton(
                        title: "PAO: \(selectedPAOString)",
                        isSelected: selectedDateType == "PAO" || selectedDateType == "Both"
                    ) {
                        selectedDateType = "PAO"
                        showPAOPicker = true
                        showExpiryDatePicker = false
                    }
                    
                    DateTypeButton(
                        title: "Expiry Date: \(selectedExpiryDate.formatted(date: .numeric, time: .omitted))",
                        isSelected: selectedDateType == "Expiry Date" || selectedDateType == "Both"
                    ) {
                        selectedDateType = "Expiry Date"
                        showExpiryDatePicker = true
                        showPAOPicker = false
                    }
                }
            }
            
            Spacer()
            
            Button("Save") {
                // منطق حفظ المنتج
                saveProduct()
                dismiss()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.pink.opacity(0.8))
            .foregroundColor(.white)
            .cornerRadius(15)
            
        }
        .padding()
        .background(Color.white)
        .cornerRadius(30)
        .padding(.horizontal)
        .frame(maxHeight: .infinity)
    }
}


// ===================================
//         5. ROOT VIEW & EXTENSIONS
// ===================================

// دالة مساعدة لتقسيم القائمة إلى مجموعات (Chunking)
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}


// نقطة البداية الفعلية للتطبيق
struct ContentView: View {
    var body: some View {
        SplashScreenView()
    }
}

// معاينة (Preview)
#Preview {
    ContentView()
}
