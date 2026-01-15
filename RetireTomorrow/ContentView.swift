import SwiftUI

enum FocusedField {
    case customTarget
    case currentSavings
    case monthlyNetSavings
}

struct ContentView: View {
    @State private var selectedCity: City = .seattle
    @State private var customTarget: Double?
    @State private var currentSavings: Double?
    @State private var monthlyNetSavings: Double?
    @State private var annualReturn: Double = 5.0
    @FocusState private var focusedField: FocusedField?
    
    private var target: Double {
        if selectedCity == .custom {
            return customTarget ?? 0
        } else {
            return Double(selectedCity.target)
        }
    }
    
    private var result: RetirementResult {
        RetirementCalculator.calculate(
            currentSavings: currentSavings ?? 0,
            monthlyNetSavings: monthlyNetSavings ?? 0,
            annualReturnPercent: annualReturn,
            target: target
        )
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Location") {
                    Picker("City", selection: $selectedCity) {
                        ForEach(City.allCases, id: \.self) { city in
                            Text(city.rawValue).tag(city)
                        }
                    }
                    
                    if selectedCity == .custom {
                        TextField("Target ($)", value: $customTarget, format: .number)
                            .keyboardType(.numberPad)
                            .focused($focusedField, equals: .customTarget)
                    }
                }
                
                Section("Savings") {
                    TextField("Current Savings ($)", value: $currentSavings, format: .number)
                        .keyboardType(.decimalPad)
                        .focused($focusedField, equals: .currentSavings)
                    
                    TextField("Monthly Net Savings ($)", value: $monthlyNetSavings, format: .number)
                        .keyboardType(.decimalPad)
                        .focused($focusedField, equals: .monthlyNetSavings)
                }
                
                Section("Returns") {
                    VStack(alignment: .leading) {
                        Text("Annual Return: \(annualReturn, specifier: "%.1f")%")
                        Slider(value: $annualReturn, in: 0...20, step: 0.1)
                    }
                }
                
                Section("Result") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("You can retire on")
                            .font(.headline)
                        
                        if let retirementDate = result.retirementDate {
                            Text(retirementDate, style: .date)
                                .font(.title2)
                                .fontWeight(.bold)
                        } else {
                            Text("Not calculated")
                                .font(.title2)
                                .foregroundColor(.secondary)
                        }
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("$\(Int(result.currentSavings)) / $\(Int(result.target))")
                                    .font(.subheadline)
                                Spacer()
                            }
                            
                            if result.target > 0 {
                                ProgressView(value: min(result.currentSavings, result.target), total: result.target)
                            } else {
                                ProgressView(value: 0, total: 1)
                                    .opacity(0.3)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Retire Tomorrow?")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}
