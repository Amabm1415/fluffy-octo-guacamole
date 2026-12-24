import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: TrackerStore
    @State private var showingAdd = false
    @State private var editingEntry: Entry?

    private var sortedEntries: [Entry] {
        store.entries.sorted(by: { $0.date > $1.date })
    }

    private var latest: Entry? { sortedEntries.first }

    var body: some View {
        NavigationStack {
            List {
                Section("Weekly Development") {
                    Text("CRM: 11 → 5 (-54.5%)").font(.headline)
                    Text("Sales: 167,906.96 → 199,865.22 SAR (+19.0%)")
                    Text("Large Meals: 1,435 → 1,909 (+33.0%)")
                    Text("Extra Cheese: 983 → 1,161 (+18.1%)")
                    Text("Snacking: 627 → 821 (+30.9%)")
                    Text("Condiments: 1.13% → 1.12% (target below 1.12%)")
                }

                if let latest {
                    Section("Latest Shift vs Target") {
                        Text("Sales \(latest.sales, specifier: "%.2f") / 15,000 SAR")
                            .font(.headline)
                        ProgressView(value: min(latest.sales / 15000, 1))
                        Text(latest.sales >= 15000
                             ? "Above shift target by \(latest.sales - 15000, specifier: "%.2f") SAR"
                             : "Below shift target by \(15000 - latest.sales, specifier: "%.2f") SAR")
                        Text("Condiments \(latest.condimentsPercent, specifier: "%.2f")% · CRM \(latest.crm) · Accuracy 100%")
                    }
                }

                Section("Daily Entries") {
                    if sortedEntries.isEmpty {
                        Text("No entries yet. Tap + to add your shift.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(sortedEntries) { entry in
                        Button { editingEntry = entry } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.date, style: .date).font(.headline)
                                Text("Sales \(entry.sales, specifier: "%.2f") / Projected \(entry.projectedSales, specifier: "%.0f") (\(entry.salesVariancePercent, specifier: "%.1f")%)")
                                Text("Guests \(entry.guests) · Large Meals \(entry.largeMeals) · X Cheese \(entry.extraCheese) · Snacking \(entry.snacking)")
                                Text("Condiments \(entry.condimentsPercent, specifier: "%.2f")% · CRM \(entry.crm)")
                            }
                            .foregroundStyle(.primary)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            store.entries.removeAll { $0.id == sortedEntries[index].id }
                        }
                    }
                }
            }
            .navigationTitle("Product Tracker")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ShareLink(item: store.weeklySummary) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAdd) { EntryFormView(entry: Entry()) }
            .sheet(item: $editingEntry) { entry in EntryFormView(entry: entry) }
        }
    }
}

struct EntryFormView: View {
    @EnvironmentObject var store: TrackerStore
    @Environment(\.dismiss) var dismiss
    @State var entry: Entry

    private var isNew: Bool {
        !store.entries.contains { $0.id == entry.id }
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $entry.date, displayedComponents: .date)
                TextField("Projected Sales", value: $entry.projectedSales, format: .number)
                    .keyboardType(.decimalPad)
                TextField("Sales", value: $entry.sales, format: .number)
                    .keyboardType(.decimalPad)
                TextField("Projected Guests", value: $entry.projectedGuests, format: .number)
                    .keyboardType(.numberPad)
                TextField("Guests", value: $entry.guests, format: .number)
                    .keyboardType(.numberPad)
                TextField("Large Meals", value: $entry.largeMeals, format: .number)
                    .keyboardType(.numberPad)
                TextField("Extra Cheese", value: $entry.extraCheese, format: .number)
                    .keyboardType(.numberPad)
                TextField("Snacking", value: $entry.snacking, format: .number)
                    .keyboardType(.numberPad)
                TextField("Condiments Cost SAR", value: $entry.condimentsCost, format: .number)
                    .keyboardType(.decimalPad)
                TextField("CRM", value: $entry.crm, format: .number)
                    .keyboardType(.numberPad)
                if entry.sales > 0 {
                    Text("Condiments: \(entry.condimentsPercent, specifier: "%.2f")% (target below 1.12%)")
                        .foregroundStyle(entry.condimentsPercent < 1.12 ? .green : .orange)
                }
            }
            .navigationTitle(isNew ? "Add Entry" : "Edit Entry")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let index = store.entries.firstIndex(where: { $0.id == entry.id }) {
                            store.entries[index] = entry
                        } else {
                            store.entries.append(entry)
                        }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
