import Foundation

enum City: String, CaseIterable {
    case seattle = "Seattle"
    case sfBay = "SF Bay"
    case nyc = "NYC"
    case la = "LA"
    case austin = "Austin"
    case custom = "Custom"
    
    var target: Int {
        switch self {
        case .seattle: return 500_000
        case .sfBay: return 900_000
        case .nyc: return 800_000
        case .la: return 650_000
        case .austin: return 450_000
        case .custom: return 0
        }
    }
}

struct RetirementResult {
    let retirementDate: Date?
    let currentSavings: Double
    let target: Double
    let reachedTarget: Bool
}

struct RetirementCalculator {
    static func calculate(
        currentSavings: Double,
        monthlyNetSavings: Double,
        annualReturnPercent: Double,
        target: Double
    ) -> RetirementResult {
        guard target > 0 else {
            return RetirementResult(
                retirementDate: nil,
                currentSavings: currentSavings,
                target: target,
                reachedTarget: false
            )
        }
        
        var savings = currentSavings
        let monthlyReturn = annualReturnPercent / 100.0 / 12.0
        let calendar = Calendar.current
        let maxMonths = 2400
        
        for month in 0..<maxMonths {
            if savings >= target {
                let retirementDate = calendar.date(byAdding: .month, value: month, to: Date()) ?? Date()
                return RetirementResult(
                    retirementDate: retirementDate,
                    currentSavings: savings,
                    target: target,
                    reachedTarget: true
                )
            }
            
            savings = savings * (1 + monthlyReturn) + monthlyNetSavings
        }
        
        // Didn't reach target within safety cap
        return RetirementResult(
            retirementDate: nil,
            currentSavings: savings,
            target: target,
            reachedTarget: false
        )
    }
}
