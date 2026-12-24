import Foundation

struct Entry: Identifiable, Codable {
    var id = UUID()
    var date: Date = Date()
    var projectedSales: Double = 0
    var sales: Double = 0
    var projectedGuests: Int = 0
    var guests: Int = 0
    var largeMeals: Int = 0
    var extraCheese: Int = 0
    var snacking: Int = 0
    var condimentsCost: Double = 0
    var crm: Int = 0

    var condimentsPercent: Double {
        sales > 0 ? condimentsCost / sales * 100 : 0
    }
    var salesVariancePercent: Double {
        projectedSales > 0 ? (sales - projectedSales) / projectedSales * 100 : 0
    }
}

@MainActor
final class TrackerStore: ObservableObject {
    @Published var entries: [Entry] = [] { didSet { save() } }
    private let key = "entries"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Entry].self, from: data) {
            entries = decoded
        } else {
            entries = [Entry(date: Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 19)) ?? Date(),
                             projectedSales: 21391, sales: 15578.74, guests: 431,
                             largeMeals: 161, extraCheese: 115, snacking: 68, crm: 0)]
        }
    }

    var weeklySummary: String {
        let latest = entries.sorted(by: { $0.date > $1.date }).first
        var lines = [
            "Product Tracker - Al Khaldiya 330",
            "CRM: 11 -> 5 (-54.5%)",
            "Sales: 167,906.96 -> 199,865.22 SAR (+19.0%)",
            "Large Meals: 1,435 -> 1,909 (+33.0%)",
            "Extra Cheese: 983 -> 1,161 (+18.1%)",
            "Snacking: 627 -> 821 (+30.9%)",
            "Condiments: 1.13% -> 1.12% (target below 1.12%)"
        ]
        if let latest {
            lines.append(String(format: "Latest shift sales: %.2f / 15,000 SAR, Guests %d, Large Meals %d, X Cheese %d, Snacking %d, CRM %d, Accuracy 100%%",
                                latest.sales, latest.guests, latest.largeMeals, latest.extraCheese, latest.snacking, latest.crm))
        }
        return lines.joined(separator: "\n")
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
