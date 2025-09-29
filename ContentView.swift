import SwiftUI

// ===================================
//              1. MODELS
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

// ===================================
//             2. COMPONENTS
// ===================================

// عرض الخلية لاختيار التصنيف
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

// ===================================
//            3. PICKER VIEWS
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
                        .onTapGesture {
                            workingPAO = option
                        }
                    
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
//            4. APPLICATION FLOW VIEWS
// ===================================

// 4.1. شاشة البداية (Splash Screen) - تم تحديثها باللوجو
struct SplashScreenView: View {
    @State private var isActive = false
    
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.92, blue: 0.93)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // ✅ استخدام اللوجو الجديد (يجب إضافة الصورة باسم "cosmetic_logo" في Assets)
                Image("cosmetic_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150)
                    .foregroundColor(Color(red: 0.8, green: 0.4, blue: 0.5)) // لتلوين الأيقونة إن كانت PNG شفافة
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
            HomeView()
        }
    }
}

// 4.2. الصفحة الرئيسية (الرفوف)
struct HomeView: View {
    @State private var showingAddProduct = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(red: 0.95, green: 0.92, blue: 0.93)
                    .edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    // شريط العنوان والبحث
                    HStack {
                        Text("Hello Gorgeous,")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.3, green: 0.1, blue: 0.2))
                        
                        Image(systemName: "pencil.circle.fill")
                            .foregroundColor(.pink)
                        
                        Spacer()
                    }
                    .padding(.top, 20)
                    .padding(.horizontal)
                    
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Search", text: .constant(""))
                        Spacer()
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.8))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    
                    // منطقة الرفوف (Shelf Area)
                    ScrollView {
                        ForEach(1..<4) { index in
                            ShelfPlaceholderView(title: "Shelf \(index)")
                        }
                        // مسافة إضافية في الأسفل لزر الإضافة الطافي
                        Spacer().frame(height: 100)
                    }
                }
                
                // زر الإضافة الطافي (+)
                Button {
                    showingAddProduct = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.largeTitle)
                        .padding(15)
                        .foregroundColor(.white)
                        .background(Color.pink.opacity(0.8))
                        .clipShape(Circle())
                        .shadow(radius: 5)
                }
                .padding(.bottom, 30)
            }
            .sheet(isPresented: $showingAddProduct) {
                ProductDetailView()
            }
        }
    }
}

// محاكاة للرفوف
struct ShelfPlaceholderView: View {
    let title: String
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.title3)
                .fontWeight(.medium)
                .padding(.horizontal)
                .padding(.top, 10)
            
            Color.white
                .frame(height: 150)
                .cornerRadius(15)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 5)
                .padding([.horizontal, .bottom])
        }
    }
}

// 4.3. شاشة إضافة المنتج (الشاشة التي عملنا عليها)
struct ProductDetailView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var productName: String = "MAC Lipstick - Mehr"
    @State private var selectedCategory: ProductCategory = .lips
    @State private var selectedDateType: String? = nil
    
    @State private var selectedPAO: String = "24 Months"
    @State private var selectedExpiryDate: Date = Calendar.current.date(from: DateComponents(year: 2024, month: 9, day: 17))!
    
    @State private var showPAOPicker: Bool = false
    @State private var showExpiryDatePicker: Bool = false
    
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.92, blue: 0.93)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // الهيدر وشريط البحث داخل الـ Modal (كما في تصميمك)
                HStack {
                    Text("Hello Gorgeous,")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.3, green: 0.1, blue: 0.2))
                    
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(.pink)
                    
                    Spacer()
                }
                .padding(.top, 20)
                .padding(.horizontal)
                
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search", text: .constant(""))
                    Image(systemName: "mic.fill")
                }
                .padding(10)
                .background(Color.white.opacity(0.8))
                .cornerRadius(10)
                .padding(.horizontal)
                
                // محتوى البطاقة البيضاء
                mainContentContainer
            }
        }
        .sheet(isPresented: $showPAOPicker) {
            PAOPickerView(selectedPAO: $selectedPAO)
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
        VStack(spacing: 25) {
            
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
                        title: "PAO: \(selectedPAO)",
                        isSelected: selectedDateType == "PAO"
                    ) {
                        selectedDateType = "PAO"
                        showPAOPicker = true
                        showExpiryDatePicker = false
                    }
                    
                    DateTypeButton(
                        title: "Expiry Date: \(selectedExpiryDate.formatted(date: .numeric, time: .omitted))",
                        isSelected: selectedDateType == "Expiry Date"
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
//         5. ROOT VIEW
// ===================================

// نقطة البداية الفعلية للتطبيق
struct ContentView: View {
    var body: some View {
        // يبدأ التطبيق بشاشة البداية
        SplashScreenView()
    }
}

// معاينة (Preview)
#Preview {
    ContentView()
}
