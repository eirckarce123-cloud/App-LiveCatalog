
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

    var onAdministrarCategorias: () -> Void = {}
    var onAgregarProducto: () -> Void = {}

    @State private var categoriaSeleccionada = "Todos"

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

    private var productos: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 16
        ) {
            ForEach(0..<4, id: \.self) { _ in
                ProductoSkeletonView()
            }
        }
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

// MARK: - Esqueleto de producto

private struct ProductoSkeletonView: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.gray.opacity(0.15))
                .frame(height: 125)

            RoundedRectangle(cornerRadius: 5)
                .fill(Color.gray.opacity(0.15))
                .frame(width: 110, height: 12)

            RoundedRectangle(cornerRadius: 5)
                .fill(Color.gray.opacity(0.15))
                .frame(width: 65, height: 12)
        }
        .padding(10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(
            color: .black.opacity(0.05),
            radius: 4,
            y: 2
        )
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

