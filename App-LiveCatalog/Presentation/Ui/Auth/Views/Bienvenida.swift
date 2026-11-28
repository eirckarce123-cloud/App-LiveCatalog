import SwiftUI



struct Bienvenida: View {
    
    @State private var iniciarSesion = false

    var body: some View {



        ZStack {



            Color.appColor2

                .ignoresSafeArea()



            VStack {



                Spacer()



                // Logo + textos

                VStack(spacing: 16) {



                    Image("logo2")

                        .resizable()

                        .scaledToFit()

                        .frame(width: 100, height: 60)

                        .clipShape(Capsule())

                        .frame(maxWidth: .infinity, alignment: .leading)



                    Text("Vende cualquier producto desde tus LIVE")

                        .font(.system(size: 40, weight: .bold, design: .rounded))

                        .foregroundColor(.black)

                        .multilineTextAlignment(.leading)



                    Text("Ropa, juguetes, comida, tecnología o lo que vendas — crea tu catálogo y recibe pedidos por WhatsApp.")

                        .font(.system(size: 20, weight: .medium))

                        .foregroundColor(.gray.opacity(0.8))

                        .multilineTextAlignment(.leading)

                }

                .padding(.horizontal, 30)



                // Botón

                PrimaryButton(title: "Iniciar sesion") {
                    
                    print("Boton presionado ")

                    iniciarSesion = true

                }

                SecundaryButton(title: "Explorar") {

                    print()

                }





                Spacer()

            }

            .padding()
            .fullScreenCover(isPresented:$iniciarSesion){
                LoginSheetView()
            }

        }

    }

}



#Preview {

    Bienvenida()

} 


