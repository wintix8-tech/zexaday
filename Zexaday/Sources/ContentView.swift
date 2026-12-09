import SwiftUI

// ZEXADAY — iOS 15+
struct ContentView: View {
    @StateObject private var store = AppStore()
    @State private var selectedTab = 0
    @State private var moneyEditor: MoneyEditorSlot?
    @State private var lessonEditor: LessonSlot?
    @State private var selectedDay = 0

    private let days = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    private let fullDays = ["Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]

    var body: some View {
        ZStack {
            Image("GreyWaves")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            Color.black.opacity(0.42).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    if selectedTab == 0 { dashboard }
                    else if selectedTab == 1 { moneyScreen }
                    else { scheduleScreen }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .sheet(item: $moneyEditor) { slot in
            TransactionEditor(income: slot.income) { title, amount, isIncome in
                store.addTransaction(title: title, amount: amount, isIncome: isIncome)
            }
        }
        .sheet(item: $lessonEditor) { slot in
            let lesson = store.lesson(day: slot.day, number: slot.number)
            return LessonEditor(day: slot.day, number: slot.number,
                                subject: lesson?.subject ?? "", time: lesson?.time ?? "") { day, number, subject, time in
                store.setLesson(day: day, number: number, subject: subject, time: time)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("ZEXADAY")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .tracking(2.4)
                    .foregroundColor(.white)
                Text(selectedTab == 2 ? "Твоё расписание" : selectedTab == 1 ? "Твои финансы" : "Твой день под контролем")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            Spacer()
            ZStack {
                Circle().fill(Color.white.opacity(0.08)).frame(width: 42, height: 42)
                Image(systemName: "moon.stars.fill").foregroundColor(.white).font(.system(size: 17))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 18)
    }

    private var dashboard: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("ОСТАТОК ЗА МЕСЯЦ").font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundColor(.gray)
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text(store.balance, format: .number.precision(.fractionLength(2)))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("₴").font(.system(size: 20, weight: .semibold)).foregroundColor(.gray)
                    }
                    HStack(spacing: 10) {
                        miniStat(title: "Доходы", value: store.income, tint: .green)
                        miniStat(title: "Расходы", value: store.expenses, tint: Color(red: 1, green: 0.28, blue: 0.32))
                    }
                }
                .padding(20)
                .background(LinearGradient(colors: [Color(white: 0.14), Color(white: 0.075)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.08), lineWidth: 1))
                .cornerRadius(24)

                HStack {
                    sectionTitle("Быстрые действия")
                    Spacer()
                }
                HStack(spacing: 12) {
                    actionButton("Добавить доход", icon: "plus", color: .green) {
                        moneyEditor = MoneyEditorSlot(income: true)
                    }
                    actionButton("Добавить расход", icon: "minus", color: .red) {
                        moneyEditor = MoneyEditorSlot(income: false)
                    }
                }

                HStack {
                    sectionTitle("Последние операции")
                    Spacer()
                    Button("Все") { selectedTab = 1 }.font(.system(size: 12, weight: .semibold)).foregroundColor(.gray)
                }
                if store.transactions.isEmpty {
                    emptyCard("Пока нет операций", subtitle: "Добавь первый доход или расход.")
                } else {
                    VStack(spacing: 0) {
                        ForEach(store.transactions.prefix(4)) { item in
                            transactionRow(item)
                            if item.id != store.transactions.prefix(4).last?.id { Divider().overlay(Color.white.opacity(0.06)) }
                        }
                    }
                    .padding(.horizontal, 14)
                    .background(Color(white: 0.075))
                    .cornerRadius(18)
                }

                sectionTitle("Школьное расписание")
                Button { selectedTab = 2 } label: {
                    HStack {
                        Image(systemName: "calendar").font(.system(size: 19))
                            .foregroundColor(.white).frame(width: 42, height: 42)
                            .background(Color.white.opacity(0.09)).cornerRadius(13)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Мои уроки").font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                            Text("До 8 уроков в день · Понедельник — воскресенье").font(.system(size: 11)).foregroundColor(.gray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(.gray)
                    }
                    .padding(14)
                    .background(Color(white: 0.075)).cornerRadius(18)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }

    private var moneyScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Date(), format: Date.FormatStyle().month(.wide).year())
                        .font(.system(size: 13, weight: .medium)).foregroundColor(.gray)
                    Text(store.balance, format: .currency(code: "UAH"))
                        .font(.system(size: 32, weight: .bold, design: .rounded)).foregroundColor(.white)
                    HStack(spacing: 10) {
                        miniStat(title: "Получено", value: store.income, tint: .green)
                        miniStat(title: "Потрачено", value: store.expenses, tint: .red)
                    }
                }
                .padding(18).background(Color(white: 0.09)).cornerRadius(22)

                Button { moneyEditor = MoneyEditorSlot(income: true) } label: {
                    Label("Новая операция", systemImage: "plus")
                        .font(.system(size: 14, weight: .bold)).foregroundColor(.black)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Color.white).cornerRadius(15)
                }

                sectionTitle("История операций")
                if store.transactions.isEmpty {
                    emptyCard("История пока пустая", subtitle: "Все добавленные операции появятся здесь.")
                } else {
                    VStack(spacing: 0) {
                        ForEach(store.transactions) { item in
                            transactionRow(item)
                            if item.id != store.transactions.last?.id { Divider().overlay(Color.white.opacity(0.06)) }
                        }
                    }.padding(.horizontal, 14).background(Color(white: 0.075)).cornerRadius(18)
                }
            }.padding(.horizontal, 18).padding(.bottom, 24)
        }
    }

    private var scheduleScreen: some View {
        VStack(spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { day in
                        Button { selectedDay = day } label: {
                            Text(days[day])
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(selectedDay == day ? .black : .white)
                                .frame(width: 43, height: 43)
                                .background(selectedDay == day ? Color.white : Color(white: 0.12))
                                .cornerRadius(14)
                        }
                        .buttonStyle(.plain)
                    }
                }.padding(.horizontal, 18)
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(fullDays[selectedDay]).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                    Text("Максимум 8 уроков").font(.system(size: 12)).foregroundColor(.gray)
                }
                Spacer()
                Button { lessonEditor = LessonSlot(day: selectedDay, number: firstFreeNumber) } label: {
                    Image(systemName: "plus").font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black).frame(width: 40, height: 40)
                        .background(Color.white).cornerRadius(13)
                }
                .buttonStyle(.plain)
            }.padding(.horizontal, 20)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 9) {
                    ForEach(1...8, id: \.self) { number in
                        let lesson = store.lesson(day: selectedDay, number: number)
                        Button {
                            lessonEditor = LessonSlot(day: selectedDay, number: number)
                        } label: {
                            HStack(spacing: 13) {
                                Text(String(format: "%02d", number))
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(.gray).frame(width: 28)
                                RoundedRectangle(cornerRadius: 2).fill(lesson == nil ? Color.white.opacity(0.12) : Color.white)
                                    .frame(width: 3, height: 34)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lesson?.subject ?? "Свободный урок")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(lesson == nil ? .gray : .white)
                                    Text(lesson?.time.isEmpty == false ? lesson!.time : "Нажми, чтобы добавить предмет")
                                        .font(.system(size: 11)).foregroundColor(.gray)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold)).foregroundColor(.gray.opacity(0.6))
                            }
                            .padding(.horizontal, 14).padding(.vertical, 12)
                            .background(Color(white: 0.075)).cornerRadius(15)
                        }.buttonStyle(.plain)
                    }
                }.padding(.horizontal, 18).padding(.bottom, 20)
            }
        }
    }

    private var firstFreeNumber: Int {
        (1...8).first { store.lesson(day: selectedDay, number: $0) == nil } ?? 1
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            tabButton("Главная", icon: "square.grid.2x2.fill", index: 0)
            tabButton("Деньги", icon: "chart.pie.fill", index: 1)
            tabButton("Уроки", icon: "book.closed.fill", index: 2)
        }
        .padding(.top, 11).padding(.bottom, 7)
        .background(Color(white: 0.045).overlay(Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1), alignment: .top))
    }

    private func tabButton(_ title: String, icon: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .semibold))
            }
            .foregroundColor(selectedTab == index ? .white : .gray)
            .frame(maxWidth: .infinity)
        }.buttonStyle(.plain)
    }

    private func miniStat(title: String, value: Double, tint: Color) -> some View {
        HStack(spacing: 7) {
            Circle().fill(tint).frame(width: 6, height: 6)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 10, weight: .medium)).foregroundColor(.gray)
                Text(value, format: .currency(code: "UAH"))
                    .font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
        }
        .padding(10).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.22)).cornerRadius(12)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(.white)
    }

    private func actionButton(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 12, weight: .bold))
                Text(title).font(.system(size: 12, weight: .semibold))
            }.foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 15)
                .background(Color(white: 0.1)).overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.35), lineWidth: 1)).cornerRadius(14)
        }.buttonStyle(.plain)
    }

    private func emptyCard(_ title: String, subtitle: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: "tray").font(.system(size: 22)).foregroundColor(.gray)
            Text(title).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
            Text(subtitle).font(.system(size: 11)).foregroundColor(.gray)
        }.frame(maxWidth: .infinity).padding(24).background(Color(white: 0.075)).cornerRadius(18)
    }

    private func transactionRow(_ item: MoneyTransaction) -> some View {
        HStack(spacing: 11) {
            Image(systemName: item.isIncome ? "arrow.down.left" : "arrow.up.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(item.isIncome ? .green : .red)
                .frame(width: 36, height: 36).background(Color.white.opacity(0.06)).cornerRadius(12)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                Text(item.date, style: .date).font(.system(size: 10)).foregroundColor(.gray)
            }
            Spacer()
            Text("\(item.isIncome ? "+" : "−")\(item.amount, specifier: "%.2f") ₴")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(item.isIncome ? .green : .white)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .contextMenu {
            Button(role: .destructive) {
                store.removeTransaction(id: item.id)
            } label: {
                Label("Удалить", systemImage: "trash")
            }
        }
    }
}

struct MoneyTransaction: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var amount: Double
    var isIncome: Bool
    var date = Date()
}

struct Lesson: Codable, Equatable {
    var subject: String
    var time: String
}

struct MoneyEditorSlot: Identifiable {
    let id = UUID()
    var income: Bool
}

struct LessonSlot: Identifiable, Equatable {
    let id = UUID()
    var day: Int
    var number: Int
}

final class AppStore: ObservableObject {
    @Published var transactions: [MoneyTransaction] = [] { didSet { save() } }
    @Published var lessons: [String: Lesson] = [:] { didSet { save() } }

    private let txKey = "zexaday.transactions"
    private let lessonKey = "zexaday.lessons"

    init() {
        if let data = UserDefaults.standard.data(forKey: txKey),
           let decoded = try? JSONDecoder().decode([MoneyTransaction].self, from: data) { transactions = decoded }
        if let data = UserDefaults.standard.data(forKey: lessonKey),
           let decoded = try? JSONDecoder().decode([String: Lesson].self, from: data) { lessons = decoded }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(transactions) { UserDefaults.standard.set(data, forKey: txKey) }
        if let data = try? JSONEncoder().encode(lessons) { UserDefaults.standard.set(data, forKey: lessonKey) }
    }

    var monthTransactions: [MoneyTransaction] {
        let calendar = Calendar.current
        return transactions.filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) }
    }
    var income: Double { monthTransactions.filter { $0.isIncome }.reduce(0) { $0 + $1.amount } }
    var expenses: Double { monthTransactions.filter { !$0.isIncome }.reduce(0) { $0 + $1.amount } }
    var balance: Double { income - expenses }

    func addTransaction(title: String, amount: Double, isIncome: Bool) {
        transactions.insert(MoneyTransaction(title: title, amount: amount, isIncome: isIncome), at: 0)
    }
    func removeTransaction(id: UUID) {
        transactions.removeAll { $0.id == id }
    }

    private func key(day: Int, number: Int) -> String { "\(day)-\(number)" }
    func lesson(day: Int, number: Int) -> Lesson? { lessons[key(day: day, number: number)] }
    func setLesson(day: Int, number: Int, subject: String, time: String) {
        let k = key(day: day, number: number)
        if subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { lessons.removeValue(forKey: k) }
        else { lessons[k] = Lesson(subject: subject, time: time) }
    }
}

struct TransactionEditor: View {
    @Environment(\.presentationMode) private var presentationMode
    @State private var title = ""
    @State private var amount = ""
    @State private var isIncome: Bool
    var onSave: (String, Double, Bool) -> Void

    init(income: Bool, onSave: @escaping (String, Double, Bool) -> Void) {
        _isIncome = State(initialValue: income)
        self.onSave = onSave
    }

    private var parsedAmount: Double? {
        Double(amount.replacingOccurrences(of: ",", with: "."))
    }
    private var canSave: Bool {
        (parsedAmount ?? 0) > 0 && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Тип операции")) {
                    Picker("Операция", selection: $isIncome) {
                        Text("Расход").tag(false)
                        Text("Доход").tag(true)
                    }.pickerStyle(SegmentedPickerStyle())
                }
                Section(header: Text("Детали")) {
                    TextField("Например, карманные деньги", text: $title)
                    TextField("Сумма в гривнах", text: $amount).keyboardType(.decimalPad)
                }
                Section {
                    Button("Сохранить") {
                        guard let value = parsedAmount, canSave else { return }
                        onSave(title.trimmingCharacters(in: .whitespacesAndNewlines), value, isIncome)
                        presentationMode.wrappedValue.dismiss()
                    }.disabled(!canSave)
                }
            }
            .navigationTitle("Новая операция")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Закрыть") { presentationMode.wrappedValue.dismiss() })
        }
        .navigationViewStyle(.stack)
        .preferredColorScheme(.dark)
    }
}

struct LessonEditor: View {
    @Environment(\.presentationMode) private var presentationMode
    @State private var number: Int
    @State private var subject: String
    @State private var time: String
    var day: Int
    var onSave: (Int, Int, String, String) -> Void

    init(day: Int, number: Int, subject: String, time: String,
         onSave: @escaping (Int, Int, String, String) -> Void) {
        self.day = day
        _number = State(initialValue: number)
        _subject = State(initialValue: subject)
        _time = State(initialValue: time)
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Номер урока")) {
                    Picker("Урок", selection: $number) {
                        ForEach(1...8, id: \.self) { Text("\($0)-й урок").tag($0) }
                    }
                }
                Section(header: Text("Предмет")) {
                    TextField("Например, математика", text: $subject)
                    TextField("Время, например 08:30–09:15", text: $time)
                }
                Section {
                    Button("Сохранить") {
                        onSave(day, number, subject, time)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    Button("Удалить предмет", role: .destructive) {
                        onSave(day, number, "", "")
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("Редактор урока")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Готово") { presentationMode.wrappedValue.dismiss() })
        }
        .navigationViewStyle(.stack)
        .preferredColorScheme(.dark)
    }
}
