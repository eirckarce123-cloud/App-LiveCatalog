//
//  ContentView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 12/09/26.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            
            Color(red:0.38, green: 0.28, blue: 0.95)
                .ignoresSafeArea()
            
            
            VStack(spacing: 16) {

                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white)
                    )
                
                // Título principal
                Text("LiveCatalog")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Subtítulo
                Text("Tu catálogo, tu negocio")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // 3. Indicador de páginas (puntos en la parte inferior)
            VStack {
                Spacer()
                
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: 8, height: 8)
                    Circle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: 8, height: 8)
                }
                .padding(.bottom, 30)
            }
        }
    }
}

#Preview {
    SplashView()
}
