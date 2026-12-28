import SwiftUI
import SuryaSiddhantaCore

struct RootTabView: View {
    @Environment(AppState.self) private var state
    @State private var selectedTab: Int = 0
    @State private var showLocationSheet = false
    @State private var showDateSheet = false

    var body: some View {
        @Bindable var bindableState = state
        let palette = state.palette

        VStack(spacing: 0) {
            // Persistent Top Observatory Header with Master Engine Toggle
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 6) {
                            Image(systemName: "sun.and.horizon.fill")
                                .foregroundStyle(palette.accentGold)
                            Text("Sūrya Siddhānta")
                                .font(.system(size: 17, weight: .bold, design: .serif))
                                .foregroundStyle(palette.textPrimary)
                        }
                        if state.showSanskrit {
                            Text("सूर्यसिद्धान्त • दृग्गणित पञ्चाङ्गम्")
                                .font(.system(size: 10))
                                .foregroundStyle(palette.textSecondary)
                        }
                    }

                    Spacer()

                    Button {
                        showLocationSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 10))
                            Text(state.selectedLocation.name)
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(palette.surfaceElevated))
                        .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))
                        .foregroundStyle(palette.textPrimary)
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            state.theme = state.theme == .observatory ? .parchment : .observatory
                        }
                    } label: {
                        Image(systemName: state.theme == .observatory ? "sun.max.fill" : "moon.stars.fill")
                            .font(.system(size: 13))
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(palette.surfaceElevated))
                            .overlay(Circle().strokeBorder(palette.border, lineWidth: 1))
                            .foregroundStyle(palette.accentGold)
                    }
                }

                HStack(spacing: 8) {
                    EngineSwitcherPill(
                        selection: $bindableState.selectedEngine,
                        palette: palette,
                        showSanskrit: state.showSanskrit
                    )

                    Button {
                        showDateSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 11))
                            Text(state.formattedDate(state.selectedDate))
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(palette.surfaceElevated))
                        .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))
                        .foregroundStyle(palette.textPrimary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
            .padding(.bottom, 10)
            .background(palette.background.opacity(0.96))
            .overlay(alignment: .bottom) {
                Divider().overlay(palette.border)
            }

            TabView(selection: $selectedTab) {
                PanchangaView()
                    .tabItem { Label("Pañcāṅga", systemImage: "moon.stars") }
                    .tag(0)

                EpicycleLabView()
                    .tabItem { Label("Epicycles", systemImage: "circle.dotted.circle") }
                    .tag(1)

                KhagolaKundaliView()
                    .tabItem { Label("Khagola", systemImage: "globe.asia.australia.fill") }
                    .tag(2)

                EclipseCompareView()
                    .tabItem { Label("Grahaṇa", systemImage: "moonphase.waning.crescent") }
                    .tag(3)

                TimeConverterView()
                    .tabItem { Label("Ghaṭī Lab", systemImage: "clock.arrow.2.circlepath") }
                    .tag(4)

                MuhurthaView()
                    .tabItem { Label(state.language == .kannada ? "ಮುಹೂರ್ತ" : "Muhūrta", systemImage: "sparkles") }
                    .tag(5)
            }
            .tint(palette.engineColor(state.selectedEngine))
        }
        .background(palette.background.ignoresSafeArea())
        .sheet(isPresented: $showLocationSheet) {
            LocationPickerSheet()
                .environment(state)
        }
        .sheet(isPresented: $showDateSheet) {
            DatePickerSheet()
                .environment(state)
        }
    }
}

struct LocationPickerSheet: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Live GPS") {
                    Button {
                        state.locationManager.requestCurrentLocation()
                    } label: {
                        HStack {
                            Label(state.locationManager.isLocating ? "Locating..." : "Use Current GPS Location", systemImage: "location.circle.fill")
                                .foregroundStyle(.orange)
                            Spacer()
                            if state.locationManager.isLocating { ProgressView() }
                        }
                    }
                    if let gps = state.locationManager.liveLocation {
                        Button("Apply \(gps.name) (\(String(format: "%.2f°, %.2f°", gps.latitude, gps.longitude)))") {
                            state.selectedLocation = gps
                            dismiss()
                        }
                        .font(.caption.bold())
                    } else {
                        Text(state.locationManager.statusMessage)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Sacred Centers & Cities") {
                    ForEach(LocationCatalog.all) { loc in
                        Button {
                            state.selectedLocation = loc
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(loc.name).font(.headline)
                                        if let sa = loc.sanskritLabel {
                                            Text(sa).font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                    Text(String(format: "%@ • %.2f°N, %.2f°E", loc.region, loc.latitude, loc.longitude))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if state.selectedLocation.id == loc.id {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.orange)
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle("Select Meridian / Place")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct DatePickerSheet: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var bindable = state
        NavigationStack {
            Form {
                DatePicker("Date & Time", selection: $bindable.selectedDate, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)

                Section("Traditional Parameters") {
                    Picker("Language / ಭಾಷೆ", selection: $bindable.language) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    Toggle("Mādhva Pañcāṅga (Amānta / Ekādaśī)", isOn: $bindable.madhvaMode)
                    Toggle("Show Sanskrit (Devanāgarī)", isOn: $bindable.showSanskrit)
                    Toggle("Apply Bīja Saṃskāra (SS)", isOn: $bindable.applyBija)
                    Toggle("Classical 24-Jyā Sine Table", isOn: $bindable.useSineTable)
                    Picker("SS Ayanāṃśa", selection: $bindable.ssAyanamsa) {
                        ForEach(AyanamsaMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    Picker("Dṛk Ayanāṃśa", selection: $bindable.drkAyanamsa) {
                        ForEach(AyanamsaMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                }

                Section("Offline Notifications (Ekādaśī / Pañcāṅga)") {
                    Toggle("Daily Morning Pañcāṅga", isOn: $bindable.notificationManager.dailyDigestEnabled)
                    Toggle("Mādhva Ekādaśī & Pāraṇa", isOn: $bindable.notificationManager.ekadashiAlertsEnabled)
                    Toggle("Rāhu Kāla (10m before)", isOn: $bindable.notificationManager.rahuKalaAlertsEnabled)
                    Toggle("Festivals & Ārādhanā", isOn: $bindable.notificationManager.festivalAlertsEnabled)
                    Button("Enable & Schedule Offline Alerts") {
                        state.notificationManager.requestPermissionAndSchedule(state: state)
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
                    Text(state.notificationManager.statusText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("Jump to Now") {
                        state.selectedDate = Date()
                    }
                }
            }
            .navigationTitle("Epoch & Parameters")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") { dismiss() }
                }
            }
        }
    }
}
