
import SwiftUI
import SwiftData

@main
struct App_LiveCatalogApp: App {

    @State private var mostrarBienvenida = false

    var body: some Scene {

        WindowGroup {

            ZStack {

                if mostrarBienvenida {

                    Bienvenida()
                        .transition(.opacity)

                } else {

                    SplashView()

                }

            }
            .onAppear {

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {

                    withAnimation(.easeInOut(duration: 0.5)) {
                        mostrarBienvenida = true
                    }

                }

            }

        }
        .modelContainer(for: [
            Tienda.self,
            Producto.self,
            Categoria.self
        ])

    }
}

