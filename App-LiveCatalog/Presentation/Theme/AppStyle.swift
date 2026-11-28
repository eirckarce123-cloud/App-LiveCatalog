//
//  AppStyle.swift
//  App-LiveCatalog
//
//  Created by Alumno on 19/09/26.
//
import SwiftUI



struct PrimaryButton: View {
    
    
    
    let title: String
    
    var color: Color = .appColor
    
    let action: () -> Void
    
    
    
    var body: some View {
        
        Button(action: action){
            Text(title)
            
                .foregroundColor(.white)
            
                .font(.headline)
            
                .frame(maxWidth: .infinity)
            
                .padding(.vertical, 20)
            
                .background(color)
            
                .cornerRadius(10)
            
                .padding(.horizontal, 30)
            
        }
        
        
    }
}
    
    struct SecundaryButton: View {
        
        
        
        let title: String
        
        var color: Color = .appColor3
        
        let action: () -> Void
        
        
        
        var body: some View {
            
            Button(action:action){
                
                Text(title)
                
                    .foregroundColor(.white)
                
                    .font(.headline)
                
                    .frame(maxWidth: .infinity)
                
                    .padding(.vertical, 20)
                
                    .background(color)
                
                    .cornerRadius(10)
                
                    .padding(.horizontal, 30)
                
            }
            
        }
        
    }

        #Preview {
            
            PrimaryButton(title: "Iniciar Sesion") {
                
                print("Primary Button tapped")
                
            }
            
            
            
            SecundaryButton(title: "Crear Cuenta") {
                
                print("Secundary Button tapped")
                
            }
            
        }
        

