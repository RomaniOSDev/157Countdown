//
//  SettingsView.swift
//  157Countdown
//

import StoreKit
import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: CountdownViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(AppMarketingCopy.positioningLine)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Section {
                    NavigationLink {
                        ManageCustomTagsView(viewModel: viewModel)
                    } label: {
                        Label("Custom tags", systemImage: "tag.fill")
                            .foregroundStyle(Color.countdownAccent)
                    }
                } header: {
                    Text("Personalize")
                        .textCase(nil)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button {
                        rateApp()
                    } label: {
                        Label("Rate the app", systemImage: "star.fill")
                            .foregroundStyle(Color.countdownAccent)
                    }

                    ForEach(AppExternalLink.allCases, id: \.rawValue) { link in
                        Button {
                            openPolicy(link)
                        } label: {
                            HStack {
                                Label(link.settingsTitle, systemImage: icon(for: link))
                                    .foregroundStyle(.black)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("Support & legal")
                        .textCase(nil)
                        .foregroundStyle(.secondary)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.largeTitle.bold())
                        .foregroundStyle(
                            LinearGradient(
                                colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: Color.countdownAccent.opacity(0.22), radius: 8, y: 3)
                }
            }
        }
        .countdownScreenBackground()
    }

    private func icon(for link: AppExternalLink) -> String {
        switch link {
        case .privacyPolicy:
            return "hand.raised.fill"
        case .termsOfUse:
            return "doc.text.fill"
        }
    }

    private func openPolicy(_ link: AppExternalLink) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#if DEBUG
#Preview {
    SettingsView(viewModel: CountdownViewModel())
}
#endif
