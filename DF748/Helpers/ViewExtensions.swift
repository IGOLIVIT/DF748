//
//  ViewExtensions.swift
//  DF748
//
//  View extensions and helpers
//

import SwiftUI

extension View {
    func cardStyle() -> some View {
        self
            .background(Color("MBCardDark"))
            .cornerRadius(16)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color("MBPrimaryBlue"))
            .cornerRadius(16)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color("MBCardDark"))
            .cornerRadius(16)
    }
}


