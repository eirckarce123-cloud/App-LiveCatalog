
import SwiftUI
import SwiftData

struct DashboardView: View {
    let tienda: Tienda
    var onCerrarSesion: () -> Void

    @Query(sort: \Producto.nombre)
    private var productos: [Producto]

    private var productosDeTienda: [Producto] {
        productos.filter { $0.tienda === tienda }
    }

    private var productosRecientes: [Producto] {
        Array(productosDeTienda.prefix(3))
    }

    @State private var pestañaSeleccionada = "Inicio"
    @State private var mostrarCategorias = false
    @State private var mostrarAgregarProducto = false
    @State private var mostrarPersonalizar = false
    @State private var mostrarEditarInformacion = false
    @State private var mostrarCompartirCatalogo = false

    
    var body: some View {
        
        VStack(spacing: 0) {
            
            // Contenido según la pestaña seleccionada
            contenidoSeleccionado
            
            // Barra inferior compartida
            barraInferior
        }
        .background(.white)
        .fullScreenCover(isPresented: $mostrarCategorias) {
            NavigationStack {
                CategoriasView(tienda: tienda)
            }
        }
        .fullScreenCover(isPresented: $mostrarAgregarProducto) {
            NavigationStack {
                AgregarProductoView(tienda: tienda)
            }
        }
        .fullScreenCover(isPresented: $mostrarPersonalizar) {
            PersonalizarTiendaView(
                tienda: tienda,
                onCerrarSesion: onCerrarSesion
            )
        }
        .fullScreenCover(isPresented: $mostrarEditarInformacion) {
            NavigationStack {
                EditarInformacionTiendaView(tienda: tienda)
            }
        }
        .fullScreenCover(isPresented: $mostrarCompartirCatalogo) {
            CompartirCatalogoView(tienda: tienda)
        }
        
    }
    @ViewBuilder
    private var contenidoSeleccionado: some View {

        switch pestañaSeleccionada {

        case "Inicio":
            vistaInicio

        case "Productos":
            MisProductosView(
                tienda: tienda,
                onAdministrarCategorias: {
                    mostrarCategorias = true
                },
                onAgregarProducto: {
                    mostrarAgregarProducto = true
                }
            )

        case "Pedidos":
            PedidosView (tienda: tienda)
            

        case "Config.":
            ConfiguracionView(
                tienda: tienda,
                onEditarInformacion: {
                    mostrarEditarInformacion = true
                },
                onPersonalizar: {
                    mostrarPersonalizar = true
                },
                onCompartirCatalogo: {
                    mostrarCompartirCatalogo = true
                },
                onCerrarSesion: onCerrarSesion
            )

        default:
            vistaInicio
        }
    }
    
    
    private var vistaInicio: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                encabezado
                estadisticas
                accesosRapidos
                listaProductos

            }
            .padding(20)
        }
        .background(Color(hex: "#FAFAFC"))
    }


    // MARK: - Encabezado

    private var encabezado: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Hola 👋")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(tienda.nombreTienda)
                    .font(.title.bold())
                    .foregroundStyle(.black)
            }

            Spacer()

            Text(iniciales)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(Color(hex: tienda.colorPrincipalHex))
                .clipShape(Circle())
        }
    }

    private var iniciales: String {
        let palabras = tienda.nombreTienda
            .split(separator: " ")

        return String(
            palabras.prefix(2).compactMap(\.first)
        ).uppercased()
    }

    // MARK: - Estadísticas

    private var estadisticas: some View {
        HStack(spacing: 10) {
            StatCardView(
                numero: "\(productosDeTienda.count)",
                titulo: "Productos",
                colorFondo: Color(hex: "#EEE9FF"),
                colorTexto: Color(hex: "#7155DB")
            )

            StatCardView(
                numero: "3",
                titulo: "Pedidos",
                colorFondo: Color(hex: "#E3F7EC"),
                colorTexto: Color(hex: "#24965B")
            )

            StatCardView(
                numero: "128",
                titulo: "Visitas",
                colorFondo: Color(hex: "#FFF1D9"),
                colorTexto: Color(hex: "#D88B19")
            )
        }
    }

    // MARK: - Accesos rápidos

    private var accesosRapidos: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ACCESOS RÁPIDOS")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                QuickActionButton(
                    titulo: "Agregar",
                    icono: "plus",
                    color: "#EEE9FF"
                ) {
                    pestañaSeleccionada = "Productos"
                }

                QuickActionButton(
                    titulo: "Catálogo",
                    icono: "list.bullet.rectangle",
                    color: "#E3F1FF"
                ) {
                    pestañaSeleccionada = "Productos"
                }

                QuickActionButton(
                    titulo: "Pedidos",
                    icono: "bag",
                    color: "#E3F7EC"
                ) {
                    pestañaSeleccionada = "Pedidos"
                }

                QuickActionButton(
                    titulo: "Compartir",
                    icono: "square.and.arrow.up",
                    color: "#FFF1D9"
                ) {
                    if let url = URL(string:
                        "https://wa.me/\(tienda.whatsapp.filter(\.isNumber))") {
                        // Abriremos el enlace al conectar esta acción.
                        print(url)
                    }
                }
            }
        }
    }

    // MARK: - Productos recientes

    private var listaProductos: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Productos recientes")
                    .font(.headline.bold())
                    .foregroundStyle(.black)

                Spacer()

                Button("Ver todos") {
                    pestañaSeleccionada = "Productos"
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(hex: tienda.colorPrincipalHex))
            }

            if productosRecientes.isEmpty {
                ContentUnavailableView(
                    "Todavía no hay productos",
                    systemImage: "shippingbox",
                    description: Text(
                        "Agrega productos para verlos aquí."
                    )
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else {
                ForEach(productosRecientes) { producto in
                    ProductRowView(producto: producto)
                }
            }
        }
    }

    // MARK: - Barra inferior

    private var barraInferior: some View {
        HStack {
            tabItem("Inicio", icono: "house")
            Spacer()
            tabItem("Productos", icono: "shippingbox")
            Spacer()
            tabItem("Pedidos", icono: "bag")
            Spacer()
            tabItem("Config.", icono: "gearshape")
        }
        .padding(.horizontal, 25)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(.white)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    private func tabItem(
        _ titulo: String,
        icono: String
    ) -> some View {
        Button {
            pestañaSeleccionada = titulo
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icono)
                    .font(.system(size: 20))

                Text(titulo)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(
                pestañaSeleccionada == titulo
                ? Color(hex: tienda.colorPrincipalHex)
                : Color.gray
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tarjeta de estadísticas

struct StatCardView: View {
    let numero: String
    let titulo: String
    let colorFondo: Color
    let colorTexto: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(numero)
                .font(.title2.bold())
                .foregroundStyle(colorTexto)

            Text(titulo)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(colorFondo)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Botón de acceso rápido

struct QuickActionButton: View {
    let titulo: String
    let icono: String
    let color: String
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            VStack(spacing: 9) {
                Image(systemName: icono)
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(Color(hex: "#5C50F6"))
                    .frame(width: 48, height: 48)
                    .background(Color(hex: color))
                    .clipShape(RoundedRectangle(cornerRadius: 15))

                Text(titulo)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Fila de producto

struct ProductRowView: View {
    let producto: Producto

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "photo")
                .font(.title2)
                .foregroundStyle(.gray)
                .frame(width: 68, height: 68)
                .background(Color(hex: "#F0F0F4"))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 6) {
                Text(producto.nombre)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text("S/ \(producto.precio, specifier: "%.2f")")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(hex: "#5C50F6"))

                Text(producto.stock > 0 ? "En stock" : "Agotado")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(
                        producto.stock > 0 ? .green : .red
                    )
            }

            Spacer(minLength: 0)

            Button {
                print("Editar producto: \(producto.nombre)")
            } label: {
                Image(systemName: "square.and.pencil")
                    .font(.system(size: 18))
                    .foregroundStyle(.gray)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
    
    }
        
}

#Preview {
    DashboardView(
        tienda: Tienda(
            nombreTienda: "Urban Style",
            descripcion: "Moda urbana para todos",
            whatsapp: "999888777"
        ),
        onCerrarSesion: {}
    )
    .modelContainer(
        for: [
            Tienda.self,
            Producto.self,
            Categoria.self
        ],
        inMemory: true
    )
}

