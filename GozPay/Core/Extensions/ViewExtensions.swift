//
//  ViewExtensions.swift
//  GozPay
//
//  Cross-platform view extensions
//

import SwiftUI

extension View {
    /// Sets inline navigation bar display mode on iOS, no-op on macOS
    @ViewBuilder
    func inlineNavigationBar() -> some View {
        #if !os(macOS)
        self.navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
    
    /// Hides the navigation bar on iOS, no-op on macOS
    @ViewBuilder
    func hideNavigationBar() -> some View {
        #if !os(macOS)
        self.navigationBarHidden(true)
        #else
        self
        #endif
    }
    
    /// Dismisses keyboard interactively on scroll (iOS only)
    @ViewBuilder
    func dismissKeyboardOnScroll() -> some View {
        #if !os(macOS)
        self.scrollDismissesKeyboard(.interactively)
        #else
        self
        #endif
    }
    
    /// Sets dark toolbar color scheme on iOS, no-op on macOS
    @ViewBuilder
    func darkToolbar() -> some View {
        #if !os(macOS)
        self.toolbarColorScheme(.dark, for: .navigationBar)
        #else
        self
        #endif
    }
    
    /// Adds a "Done" keyboard toolbar button to dismiss keyboard
    @ViewBuilder
    func keyboardDoneButton() -> some View {
        #if !os(macOS)
        self.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(GozColors.primaryPurple)
            }
        }
        #else
        self
        #endif
    }
}
