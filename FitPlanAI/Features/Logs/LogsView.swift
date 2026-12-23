//
//  LogsView.swift
//  FitPlanAI
//
//  Chronological history of every completed or ended session.
//

import SwiftUI

struct LogsView: View {
    @Bindable var viewModel: LogsViewModel

    var body: some View {
        ScreenContainer() {
            VStack(alignment: .leading,spacing: 22) {
                ScreenHeader(eyebrow: "History", title: "Logs", subtitle: viewModel.subtitle)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(LogsViewModel.Filter.allCases) { filter in
                            SuggestionChip(icon: filter.icon, title: filter.rawValue,
                                           isSelected: viewModel.filter == filter) {
                                viewModel.filter = filter
                            }
                        }
                    }
                }
                if viewModel.groups.isEmpty {
                    EmptyStateCard(
                        icon: "list.bullet.rectangle.portrait.fill",
                        title: viewModel.emptyTitle,
                        message: viewModel.emptyMessage
                    )
                } else {
                    List {
                        ForEach(viewModel.groups) { group in
                            Section {
                                ForEach(group.sessions) { session in
                                    LogRow(log: session)
                                        .listRowInsets(EdgeInsets())
                                        .listRowBackground(Color.clear)
                                        .listRowSeparator(.hidden)
                                        .swipeActions {
                                            Button(role: .destructive) {
                                                viewModel.delete(session)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }.tint(.red)

                                        }
                                }
                            } header: {
                                Text(group.month, format: .dateTime.month(.wide).year())
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(Theme.textSecondary)
                                    .padding(.leading, 4)
                            }
                            .listSectionMargins(.all, 0)
                        }
                    }

                    .listRowSpacing(10)
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .scrollIndicators(.hidden)
                }
            }.padding(.horizontal, 20)
                .scrollDismissesKeyboard(.interactively)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: viewModel.filter)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: viewModel.sessions.count)
    }
}

#Preview {
    LogsView(viewModel: LogsViewModel(dependencies: .preview()))
        .preferredColorScheme(.dark)
}
