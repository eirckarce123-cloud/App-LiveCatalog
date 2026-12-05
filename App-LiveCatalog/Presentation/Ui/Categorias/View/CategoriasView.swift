
import SwiftUI
import SwiftData

struct CategoriasView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Categoria.nombre)
    private var todasLasCategorias: [Categoria]

    @State private var mostrarNuevaCategoria = false
    @State private var nombreCategoria = ""
    @State private var mostrarAlerta = false
    @State private var mensajeAlerta = ""
    @AppStorage("tokenUsuario") private var tokenUsuario = ""
    @State private var guardando = false

    private var colorPrincipal: Color {
        Color(hex: tienda.colorPrincipalHex)
    }

    private var categoriasDeTienda: [Categoria] {
        todasLasCategorias.filter {
            $0.tienda?.idServidor == tienda.idServidor &&
            $0.tienda != nil
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            encabezado

            ScrollView {
                VStack(spacing: 14) {
                    ForEach(categoriasDeTienda) { categoria in
                        tarjetaCategoria(categoria)
                    }

                    if categoriasDeTienda.isEmpty {
                        ContentUnavailableView(
                            "No tienes categorías",
                            systemImage: "tag",
                            description: Text(
                                "Pulsa + Nueva para crear tu primera categoría."
                            )
                        )
                        .padding(.top, 40)
                    }
                }
                .padding(20)
            }
            .background(Color(hex: "#FAFAFC"))
        }
        .background(.white)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $mostrarNuevaCategoria) {
            nuevaCategoriaSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .alert("Categorías", isPresented: $mostrarAlerta) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(mensajeAlerta)
        }
    }

    // MARK: - Encabezado

    private var encabezado: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.primary)
            }

            Text("Categorías")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button {
                nombreCategoria = ""
                mostrarNuevaCategoria = true
            } label: {
                Text("+ Nueva")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(colorPrincipal)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.white)
    }

    // MARK: - Tarjeta

    private func tarjetaCategoria(_ categoria: Categoria) -> some View {
        HStack(spacing: 14) {
            Image(systemName: iconoCategoria(categoria.nombre))
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(colorIcono(categoria.nombre))
                .frame(width: 52, height: 52)
                .background(colorFondoIcono(categoria.nombre))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 5) {
                Text(categoria.nombre)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }

            Spacer()

            Text("\(categoria.productos.count) productos")
                .font(.caption)
                .foregroundStyle(.secondary)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 5, y: 2)
    }

    // MARK: - Nueva categoría

    private var nuevaCategoriaSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Nombre de la categoría")
                    .font(.headline)

                TextField(
                    "Ej. Polos, Pantalones...",
                    text: $nombreCategoria
                )
                .padding(15)
                .background(Color(hex: "#F0F0F3"))
                .clipShape(RoundedRectangle(cornerRadius: 10))

                PrimaryButton(
                    title: "Guardar categoría",
                    color: colorPrincipal
                ) {
                    guardarCategoria()
                }
                .disabled(
                    nombreCategoria.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )

                Spacer()
            }
            .padding(20)
            .navigationTitle("Nueva categoría")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancelar") {
                        mostrarNuevaCategoria = false
                    }
                }
            }
        }
    }

    // MARK: - Guardar categoría

    private func guardarCategoria() {
        let nombre = nombreCategoria.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !nombre.isEmpty else {
            return
        }

        let existe = categoriasDeTienda.contains {
            $0.nombre.localizedCaseInsensitiveCompare(nombre) == .orderedSame
        }

        guard !existe else {
            mensajeAlerta = "Ya existe una categoría con ese nombre."
            mostrarAlerta = true
            return
        }

        guard !guardando,
              !tokenUsuario.isEmpty,
              let tiendaId = tienda.idServidor else {
            return
        }

        guardando = true

        Task { @MainActor in
            defer { guardando = false }

            do {
                // 1. Primero el servidor
                let payload = CategoriaPayload(
                    tipo: "categoria",
                    tiendaId: tiendaId,
                    nombre: nombre
                )

                let respuesta = try await APIService.crearCategoria(
                    payload: payload,
                    token: tokenUsuario
                )

                // 2. Después SwiftData, con el ID del servidor
                let nuevaCategoria = Categoria(nombre: nombre)
                nuevaCategoria.idServidor = respuesta.id
                nuevaCategoria.tienda = tienda

                modelContext.insert(nuevaCategoria)
                try modelContext.save()

                nombreCategoria = ""
                mostrarNuevaCategoria = false
                mensajeAlerta = "La categoría se creó correctamente."
                mostrarAlerta = true

            } catch {
                mostrarNuevaCategoria = false
                mensajeAlerta = "No se pudo guardar la categoría: \(error.localizedDescription)"
                mostrarAlerta = true
            }
        }
    }

    // MARK: - Iconos

    private func iconoCategoria(_ nombre: String) -> String {
        switch nombre.lowercased() {
        case "polos":
            return "tshirt"
        case "pantalones":
            return "figure.stand"
        case "casacas":
            return "jacket"
        case "accesorios":
            return "bag"
        default:
            return "tag"
        }
    }

    private func colorIcono(_ nombre: String) -> Color {
        switch nombre.lowercased() {
        case "polos":
            return .blue
        case "pantalones":
            return .purple
        case "casacas":
            return .orange
        case "accesorios":
            return .pink
        default:
            return colorPrincipal
        }
    }

    private func colorFondoIcono(_ nombre: String) -> Color {
        switch nombre.lowercased() {
        case "polos":
            return Color.blue.opacity(0.12)
        case "pantalones":
            return Color.purple.opacity(0.12)
        case "casacas":
            return Color.orange.opacity(0.12)
        case "accesorios":
            return Color.pink.opacity(0.12)
        default:
            return colorPrincipal.opacity(0.12)
        }
    }
}

#Preview {
    NavigationStack {
        CategoriasView(
            tienda: Tienda(
                nombreTienda: "Urban Style",
                descripcion: "Moda urbana para todos",
                whatsapp: "999888777"
            )
        )
    }
    .modelContainer(
        for: [Tienda.self, Producto.self, Categoria.self],
        inMemory: true
    )
}

