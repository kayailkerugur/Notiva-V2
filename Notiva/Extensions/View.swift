//
//  View.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 28.04.2026.
//

import SwiftUI
import Combine

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
    
    func getRect() -> CGRect {
        return UIScreen.main.bounds
    }
}

struct RoundedCorner: Shape {

    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

extension View {
    func alertWithManager(manager: AlertManager) -> some View {
        self.alert(isPresented: Binding<Bool>(
            get: { manager.isPresented },
            set: { newValue in
                manager.isPresented = newValue
            })
        ) {
            manager.alert ?? Alert(title: Text("Error"), message: Text("Unknown Error"), dismissButton: .default(Text("OK")))
        }
    }
}

extension View {
    func mailTextFieldStyleStyled() -> some View {
        self
            .padding()
            .background(Color(.systemGray6).opacity(0.6))
            .cornerRadius(10)
    }

    func buttonStyleGreen() -> some View {
        self
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(12)
    }
}

extension View {
    func textFieldStyleStyled() -> some View {
        self
            .textFieldStyle(PlainTextFieldStyle())
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
    }
}

extension View {
    func keyboardAwarePadding() -> some View {
        self
            .padding(.bottom, KeyboardResponder.shared.currentHeight)
            .animation(.easeOut(duration: 0.25), value: KeyboardResponder.shared.currentHeight)
    }
}

// Keyboard responder
class KeyboardResponder: ObservableObject {
    static let shared = KeyboardResponder()
    @Published var currentHeight: CGFloat = 0
    
    private var cancellable: AnyCancellable?
    
    init() {
        cancellable = NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)
            .merge(with: NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification))
            .sink { notification in
                guard let userInfo = notification.userInfo else { return }
                let endFrame = (userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect) ?? .zero
                if endFrame.origin.y >= UIScreen.main.bounds.height {
                    self.currentHeight = 0
                } else {
                    self.currentHeight = endFrame.height
                }
            }
    }
}

extension View {
    
    func hideKeyboard() {
        
        UIApplication.shared.sendAction(
            
            #selector(UIResponder.resignFirstResponder),
            
            to: nil,
            
            from: nil,
            
            for: nil
            
        )
        
    }
    
}
