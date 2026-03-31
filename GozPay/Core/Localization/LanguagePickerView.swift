//
//  LanguagePickerView.swift
//  GozPay
//
//  Language selection view with Amharic support
//

import SwiftUI

struct LanguagePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LocalizationManager.self) private var locManager
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(AppLanguage.allCases) { language in
                    Button {
                        locManager.setLanguage(language)
                        dismiss()
                    } label: {
                        HStack(spacing: 14) {
                            Image(language.flagAsset)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 36, height: 36)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(GozColors.border, lineWidth: 0.5))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(language.displayName)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(GozColors.dark)
                                Text(language.nativeName)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(GozColors.gray)
                            }
                            
                            Spacer()
                            
                            if locManager.currentLanguage == language {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(GozColors.primaryPurple)
                                    .font(.system(size: 22))
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            .navigationTitle(L10n.language)
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(GozColors.grayLight)
                    }
                }
            }
        }
    }
}

#Preview {
    LanguagePickerView()
        .environment(LocalizationManager.shared)
        .environment(\.locale, LocalizationManager.shared.locale)
}
