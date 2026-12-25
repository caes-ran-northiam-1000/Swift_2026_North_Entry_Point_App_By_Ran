import SwiftUI

struct CardView: View {
    @ObservedObject var viewModel: CardViewModel
    @StateObject private var themeManager = ThemeManager.shared
    @State private var showingSettings = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        SquircleBackground {
            VStack(spacing: 0) {
                // Flat header
                HStack(spacing: 12) {
                    SearchField(text: $viewModel.query, focusRequest: viewModel.focusRequest)

                    Spacer()

                    // Workspace dropdown
                    WorkspaceDropdown(viewModel: viewModel)

                    // Settings button
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.title3)
                            .foregroundStyle(themeManager.secondaryTextColor)
                    }
                    .buttonStyle(.plain)
                    .help("Settings")
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 16)
                .background(themeManager.headerBackgroundColor)

                Divider()
                    .background(themeManager.dividerColor)

                // Scrollable content
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            if let result = viewModel.calculation {
                                CalculationRowView(result: result, viewModel: viewModel)
                            }
                            PinnedSectionView(viewModel: viewModel)
                            RunningSectionView(viewModel: viewModel)
                            if viewModel.showRecents {
                                RecentsSectionView(viewModel: viewModel)
                            }
                            if viewModel.items.isEmpty && !viewModel.query.isEmpty {
                                Text("No matches for \u{201C}\(viewModel.query)\u{201D}")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.top, 40)
                            }
                        }
                        .padding(.vertical, 24)
                        .padding(.horizontal, 24)
                    }
                    .onChange(of: viewModel.selectedIndex) { _, _ in
                        if let item = viewModel.selectedItem {
                            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) {
                                proxy.scrollTo(item, anchor: .center)
                            }
                        }
                    }
                }

                Spacer(minLength: 0)
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .frame(width: 500, height: 400)
        }
        .overlay {
            if viewModel.showOnboarding {
                ZStack {
                    Color.black.opacity(0.25)
                    OnboardingView {
                        viewModel.completeOnboarding()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Constants.cardCornerRadius, style: .continuous))
            }
        }
    }
}
