
import SwiftUI
import SwiftData

struct AgregarProductoView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Categoria.nombre)
    private var todasLasCategorias: [Categoria]

    private var categoriasDeTienda: [Categoria] {
        todasLasCategorias.filter {
            $0.tienda === tienda
        }
    }

    @State private var nombre = ""
    @State private var precio = ""
    @State private var descripcion = ""
    @State private var categoriaSeleccionada: Categoria?
    @State private var stock = "0"

    @State private var mostrarAviso = false
    
    
    @Environment(\.modelContext) private var modelContext
    @AppStorage("tokenUsuario") private var tokenUsuario = ""
    
    @State private var  guardando = false
    @State private var mensajeAviso = ""
    @State private var productoGuardado = false

    private let colorPrincipal = Color(hex: "#5856D6")
   

    var body: some View {
        VStack(spacing: 0) {

            encabezado

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    // Fotografía
                    seccionFotografia

                    // Nombre
                    campoTexto(
                        titulo: "NOMBRE DEL PRODUCTO",
                        placeholder: "Ej. Torta de chocolate, Funda iPhone...",
                        texto: $nombre
                    )

                    // Precio
                    campoTexto(
                        titulo: "PRECIO (S/)",
                        placeholder: "0.00",
                        texto: $precio,
                        teclado: .decimalPad
                    )

                    // Descripción
                    campoDescripcion

                    // Categoría
                    seccionCategoria

                    // Stock
                    campoTexto(
                        titulo: "STOCK",
                        placeholder: "0",
                        texto: $stock,
                        teclado: .numberPad
                    )
                }
                .padding(20)
            }
            .background(Color(hex: "#FAFAFC"))

            botonGuardar
        }
        .background(.white)
        .navigationBarBackButtonHidden(true)
        .alert("Agregar producto", isPresented: $mostrarAviso) {
            Button("Entendido", role: .cancel) {
                if productoGuardado {
                    dismiss()
                }
            }
        } message: {
            Text(mensajeAviso)
        }
    }

    // MARK: - Encabezado

    private var encabezado: some View {
        HStack(spacing: 15) {

            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.primary)
            }

            Text("Agregar producto")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.white)
    }

    // MARK: - Fotografía

    private var seccionFotografia: some View {
        VStack(alignment: .leading, spacing: 10) {

            Text("FOTOGRAFÍA")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    style: StrokeStyle(
                        lineWidth: 1.5,
                        dash: [7, 5]
                    )
                )
                .foregroundStyle(Color.gray.opacity(0.4))
                .frame(height: 155)
                .overlay {
                    VStack(spacing: 10) {
                        Image(systemName: "camera")
                            .font(.system(size: 30))
                            .foregroundStyle(.gray)

                        Text("Agregar fotografía")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
        }
    }

    // MARK: - Campo de texto

    private func campoTexto(
        titulo: String,
        placeholder: String,
        texto: Binding<String>,
        teclado: UIKeyboardType = .default
    ) -> some View {

        VStack(alignment: .leading, spacing: 9) {

            Text(titulo)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            TextField(placeholder, text: texto)
                .keyboardType(teclado)
                .padding(15)
                .background(Color(hex: "#F2F2F5"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Descripción

    private var campoDescripcion: some View {
        VStack(alignment: .leading, spacing: 9) {

            Text("DESCRIPCIÓN")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            ZStack(alignment: .topLeading) {

                if descripcion.isEmpty {
                    Text("Describe el producto...")
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 15)
                }

                TextEditor(text: $descripcion)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(height: 110)
                    .background(.clear)
            }
            .background(Color(hex: "#F2F2F5"))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Categoría

    private var seccionCategoria: some View {
        VStack(alignment: .leading, spacing: 9) {

            Text("CATEGORÍA")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            Menu {
                ForEach(categoriasDeTienda) { categoria in
                    Button {
                        categoriaSeleccionada = categoria
                    } label: {
                        Text(categoria.nombre)
                    }
                }
            } label: {
                HStack {
                    Text(
                        categoriaSeleccionada?.nombre
                        ?? "Seleccionar categoría"
                    )
                    .foregroundStyle(
                        categoriaSeleccionada == nil
                        ? .secondary : .primary
                    )

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(15)
                .background(Color(hex: "#F2F2F5"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            if categoriasDeTienda.isEmpty {
                Text("Primero debes crear una categoría en tu tienda.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Guardar producto

    private func guardarProducto() {
        let nombreLimpio = nombre.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !nombreLimpio.isEmpty,
              let precioNumerico = Double(
                precio.replacingOccurrences(of: ",", with: ".")
              ),
              precioNumerico > 0,
              let stockNumerico = Int(stock),
              stockNumerico >= 0,
              let categoria = categoriaSeleccionada else {

            mensajeAviso = "Completa correctamente los campos y selecciona una categoría."
            mostrarAviso = true
            return
        }

        guard !tokenUsuario.isEmpty,
              let tiendaId = tienda.idServidor,
              !tiendaId.isEmpty else {

            mensajeAviso = "No se encontró la sesión o el identificador de la tienda."
            mostrarAviso = true
            return
        }

        guardando = true

        Task {
            do {
                let payload = ProductoPayload(
                    tipo: "producto",
                    tiendaId: tiendaId,
                    nombre: nombreLimpio,
                    precio: precioNumerico,
                    stock: stockNumerico,
                    descripcion: descripcion,
                    categoria: categoria.nombre,
                    nombreImagen: ""
                )

                let respuesta = try await APIService.crearProducto(
                    payload: payload,
                    token: tokenUsuario
                )

                let nuevoProducto = Producto(
                    idServidor: respuesta.id,
                    nombre: nombreLimpio,
                    precio: precioNumerico,
                    stock: stockNumerico,
                    descripcion: descripcion,
                    nombreImagen: "",
                    tienda: tienda,
                    categoria: categoria
                )

                modelContext.insert(nuevoProducto)
                try modelContext.save()
                
                productoGuardado = true
                mensajeAviso = "¡Producto guardado correctamente!"
                mostrarAviso = true

            } catch {
                mensajeAviso = "No se pudo guardar el producto: \(error.localizedDescription)"
                mostrarAviso = true
            }

            guardando = false
        }
    }
    
    // MARK: - Botón guardar

    private var botonGuardar: some View {
        PrimaryButton(
            title: "Guardar producto",
            color: colorPrincipal
        ) {
            guardarProducto()
        }
        .disabled(guardando)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.white)
    }
}

#Preview {
    let tienda = Tienda(
        nombreTienda: "Urban Style",
        descripcion: "Moda urbana para todos",
        whatsapp: "999888777"
    )

    NavigationStack {
        AgregarProductoView(tienda: tienda)
    }
    .modelContainer(
        for: [Tienda.self, Producto.self, Categoria.self],
        inMemory: true
    )
}
