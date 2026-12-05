import SwiftUI
import SwiftData

struct MisProductosView: View {
    
   

    let tienda: Tienda

    @Query(sort: \Categoria.nombre)
    private var todasLasCategorias: [Categoria]

    private var categoriasDeTienda: [Categoria] {
        todasLasCategorias.filter {
            guard let tiendaCategoria = $0.tienda else {
                return false
            }

            return tiendaCategoria.idServidor == tienda.idServidor
        }
    }

    @Query(sort: \Producto.nombre)
    private var todosLosProductos: [Producto]

    // Solo los productos de esta tienda
    private var productosDeTienda: [Producto] {
        todosLosProductos.filter {
            $0.tienda?.idServidor == tienda.idServidor
        }
    }

    // Además, según la categoría elegida
    private var productosFiltrados: [Producto] {
        if categoriaSeleccionada == "Todos" {
            return productosDeTienda
        }

        return productosDeTienda.filter {
            $0.categoria?.nombre == categoriaSeleccionada
        }
    }

    var onAdministrarCategorias: () -> Void = {}
    var onAgregarProducto: () -> Void = {}

    @State private var categoriaSeleccionada = "Todos"
    @State private var productoAEditar: Producto?

    private var colorPrincipal: Color {
        Color(hex: tienda.colorPrincipalHex)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    encabezado
                    contenedorCategorias
                    productos
                }
                .padding(20)
            }
            .background(Color(hex: "#FAFAFC"))

            botonAgregar
        }
        .background(.white)
        
        .fullScreenCover(item: $productoAEditar) { producto in
            EditarProductoView(tienda: tienda, producto: producto)
        }
        .onAppear {
            diagnosticarCategorias()
        }
    }

    // MARK: - Diagnóstico

    private func diagnosticarCategorias() {
        print("========== DIAGNÓSTICO ==========")

        print("TIENDA DASHBOARD: \(tienda.nombreTienda)")
        print("ID TIENDA: \(tienda.idServidor ?? "SIN ID")")

        print("TOTAL CATEGORÍAS EN SWIFTDATA: \(todasLasCategorias.count)")

        for categoria in todasLasCategorias {
            print("CATEGORÍA: \(categoria.nombre)")

            print(
                "TIENDA ASOCIADA: \(categoria.tienda?.nombreTienda ?? "SIN TIENDA")"
            )

            print(
                "ID ASOCIADO: \(categoria.tienda?.idServidor ?? "SIN ID")"
            )
        }

        print("CATEGORÍAS FILTRADAS: \(categoriasDeTienda.count)")
        print("=================================")
    }

    // MARK: - Encabezado

    private var encabezado: some View {
        HStack {
            Text("Mis productos")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button(action: onAdministrarCategorias) {
                Image(systemName: "tag")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(colorPrincipal)
                    .frame(width: 42, height: 42)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(
                        color: .black.opacity(0.08),
                        radius: 4,
                        y: 2
                    )
            }
        }
        .padding(.top, 12)
    }

    // MARK: - Categorías

    private var contenedorCategorias: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Categorías")
                    .font(.headline)
                    .fontWeight(.semibold)

                Spacer()

                Button(action: onAdministrarCategorias) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("Nueva")
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(colorPrincipal)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    categoriaChip("Todos")

                    ForEach(categoriasDeTienda) { categoria in
                        categoriaChip(categoria.nombre)
                    }
                }
            }

            if categoriasDeTienda.isEmpty {
                Text("Todavía no tienes categorías creadas.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white)
        .shadow(
            color: .black.opacity(0.07),
            radius: 6,
            y: 3
        )
    }

    // MARK: - Chip de categoría

    private func categoriaChip(_ nombre: String) -> some View {
        let seleccionado = categoriaSeleccionada == nombre

        return Button {
            categoriaSeleccionada = nombre
        } label: {
            Text(nombre)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(
                    seleccionado ? .white : .primary
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(
                    seleccionado ? colorPrincipal : Color(hex: "#F0F0F3")
                )
                .clipShape(Capsule())
        }
    }

    // MARK: - Productos

    @ViewBuilder
    private var productos: some View {
        if productosFiltrados.isEmpty {
            ContentUnavailableView(
                "No hay productos",
                systemImage: "shippingbox",
                description: Text("Agrega un producto para verlo aquí.")
            )
        } else {
            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 16
            ) {
                ForEach(productosFiltrados) { producto in
                    tarjetaProducto(producto)
                }
            }
        }
    }

    // MARK: - Tarjeta de producto

    private func tarjetaProducto(_ producto: Producto) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Espacio para la imagen (pendiente)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.gray.opacity(0.15))
                .frame(height: 125)
                .overlay {
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }

            Text(producto.nombre)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)

            Text("S/ \(producto.precio, specifier: "%.2f")")
                .font(.subheadline)
                .foregroundStyle(colorPrincipal)

            HStack {
                Text("Stock: \(producto.stock)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button {
                    productoAEditar = producto
                } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 18))
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    // MARK: - Botón agregar

    private var botonAgregar: some View {
        PrimaryButton(
            title: "+ Agregar producto",
            color: colorPrincipal
        ) {
            onAgregarProducto()
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    let tienda = Tienda(
        nombreTienda: "Urban Style",
        descripcion: "Moda urbana para todos",
        whatsapp: "999888777"
    )

    MisProductosView(tienda: tienda)
        .modelContainer(
            for: [Tienda.self, Producto.self, Categoria.self],
            inMemory: true
        )
}
