//
//  ToastView.swift
//  GozPay
//
//  Reusable toast/snackbar notification system
//

import SwiftUI

// MARK: - Toast Model

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let type: ToastType
    let title: String
    var message: String? = nil
    var duration: TimeInterval = 3.0
    
    enum ToastType {
        case success, error, warning, info
        
        var icon: String {
            switch self {
            case .success: return "checkmark.circle.fill"
            case .error: return "xmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .info: return "info.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .success: return GozColors.success
            case .error: return GozColors.danger
            case .warning: return GozColors.warning
            case .info: return GozColors.info
            }
        }
    }
    
    static func == (lhs: ToastMessage, rhs: ToastMessage) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Toast Manager

@Observable
final class ToastManager {
    static let shared = ToastManager()
    
    var currentToast: ToastMessage?
    private var dismissTask: Task<Void, Never>?
    
    private init() {}
    
    func show(_ toast: ToastMessage) {
        dismissTask?.cancel()
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            currentToast = toast
        }
        
        dismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(toast.duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) {
                currentToast = nil
            }
        }
    }
    
    func success(_ title: String, message: String? = nil) {
        show(ToastMessage(type: .success, title: title, message: message))
    }
    
    func error(_ title: String, message: String? = nil) {
        show(ToastMessage(type: .error, title: title, message: message, duration: 4.0))
    }
    
    func warning(_ title: String, message: String? = nil) {
        show(ToastMessage(type: .warning, title: title, message: message))
    }
    
    func info(_ title: String, message: String? = nil) {
        show(ToastMessage(type: .info, title: title, message: message))
    }
    
    func dismiss() {
        dismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.3)) {
            currentToast = nil
        }
    }
}

// MARK: - Toast View

struct ToastView: View {
    let toast: ToastMessage
    var onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: toast.type.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(toast.type.color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(toast.title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                
                if let message = toast.message {
                    Text(message)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
            }
            
            Spacer()
            
            Button {
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(GozColors.grayLight)
                    .padding(6)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                .fill(Color.white)
                .shadow(color: toast.type.color.opacity(0.15), radius: 12, y: 4)
                .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                .stroke(toast.type.color.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }
}

// MARK: - Toast Modifier

struct ToastModifier: ViewModifier {
    @Bindable var toastManager: ToastManager
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let toast = toastManager.currentToast {
                    ToastView(toast: toast) {
                        toastManager.dismiss()
                    }
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(999)
                }
            }
    }
}

extension View {
    func gozToast(_ manager: ToastManager = .shared) -> some View {
        modifier(ToastModifier(toastManager: manager))
    }
}

#Preview {
    VStack {
        ToastView(toast: ToastMessage(type: .success, title: "Transfer sent!", message: "Your money is on its way"), onDismiss: {})
        ToastView(toast: ToastMessage(type: .error, title: "Transfer failed", message: "Please try again"), onDismiss: {})
        ToastView(toast: ToastMessage(type: .warning, title: "Rate changed", message: "Exchange rate updated"), onDismiss: {})
        ToastView(toast: ToastMessage(type: .info, title: "Settings saved"), onDismiss: {})
    }
    .padding()
}
