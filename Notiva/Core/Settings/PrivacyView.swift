//
//  PrivacyView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import SwiftUI
import SafariServices

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                header

                sectionCard(
                    icon: "info.circle",
                    title: String(localized: "privacy.section.intro.title"),
                    text: String(localized: "privacy.section.intro.text")
                )

                sectionCard(
                    icon: "tray.full",
                    title: String(localized: "privacy.section.data.title"),
                    text: String(localized: "privacy.section.data.text")
                )

                sectionCard(
                    icon: "internaldrive",
                    title: String(localized: "privacy.section.storage.title"),
                    text: String(localized: "privacy.section.storage.text")
                )

                sectionCard(
                    icon: "bell",
                    title: String(localized: "privacy.section.notifications.title"),
                    text: String(localized: "privacy.section.notifications.text")
                )

                sectionCard(
                    icon: "lock.shield",
                    title: String(localized: "privacy.section.security.title"),
                    text: String(localized: "privacy.section.security.text")
                )

                sectionCard(
                    icon: "envelope",
                    title: String(localized: "privacy.section.contact.title"),
                    text: String(localized: "privacy.section.contact.text")
                )
                
                onlinePolicyCard
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(ColorConstants.appBackground)
        .navigationTitle(String(localized: "privacy.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("privacy.title")
                .font(FontConstants.title2)
                .foregroundStyle(ColorConstants.primaryText)

            Text("privacy.header.description")
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 6)
    }
    
    private func sectionCard(icon: String, title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(ColorConstants.softAccent)
                        .frame(width: 32, height: 32)

                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorConstants.accent)
                }

                Text(title)
                    .font(FontConstants.headline)
                    .foregroundStyle(ColorConstants.primaryText)
            }

            Text(text)
                .font(FontConstants.subheadline)
                .foregroundStyle(ColorConstants.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .notivaCard()
    }
    
    private var onlinePolicyCard: some View {
        Link(destination: URL(string: "https://www.termsfeed.com/live/eb1ae23c-89cd-4abd-8419-26d798f61942")!) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(ColorConstants.softAccent)
                        .frame(width: 36, height: 36)

                    Image(systemName: "safari")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ColorConstants.accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("privacy.online.title")
                        .font(FontConstants.bodyMedium)
                        .foregroundStyle(ColorConstants.primaryText)

                    Text("privacy.online.description")
                        .font(FontConstants.caption)
                        .foregroundStyle(ColorConstants.secondaryText)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(ColorConstants.tertiaryText)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .notivaCard()
        }
        .buttonStyle(.plain)
    }
}
