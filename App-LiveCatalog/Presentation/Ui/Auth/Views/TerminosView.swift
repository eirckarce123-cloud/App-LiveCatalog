//
//  TerminosView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 26/09/26.
//

import SwiftUI

struct TerminosView : View {
    
    @State private var mostrarTerminos = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 20){
            
            HStack{
                
                
                Button {
                    dismiss()
                }label:{
                    Image(systemName: "chevron.left")
                        .font(.title2)
                }
                
                
                Spacer()
            }
            
            Text("Terminos y Condiciones")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    
                    Text("Al utilizar nuestra aplicación, aceptas los siguientes términos y condiciones.")
                    
                    Text("1. Uso de la aplicación")
                        .fontWeight(.bold)
                    
                    Text("La aplicación permite crear un catálogo de productos y gestionar información relacionada con tus ventas.")
                    
                    Text("2. Información del usuario")
                        .fontWeight(.bold)
                    
                    Text("El usuario es responsable de proporcionar información correcta y mantener sus datos actualizados.")
                    
                    Text("3. Productos y publicaciones")
                        .fontWeight(.bold)
                    
                    Text("El usuario es responsable de la información, imágenes y precios de los productos que publique.")
                    
                    Text("4. Responsabilidad")
                        .fontWeight(.bold)
                    
                    Text("Cada usuario es responsable del uso que haga de la aplicación y de la información que proporcione.")
                    
                    Text("5. Aceptación")
                        .fontWeight(.bold)
                    
                    Text("Al crear una cuenta, el usuario confirma que ha leído y aceptado estos términos y condiciones.")
                }
            }
            
        }
        .padding()
        .fullScreenCover(isPresented:$mostrarTerminos){
            LoginSheetView()
        }
    }
}
    #Preview{
        TerminosView()
    }

