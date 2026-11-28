//
//  PersonalizarTiendaView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 10/10/26.
//


import SwiftUI
import SwiftData


struct PersonalizarTiendaView: View {
    @Bindable var tienda: Tienda
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var onCerrarSesion: () -> Void = {}
    
    @AppStorage("tokenUsuario") private var tokenUsuario = ""

    @State private var guardando = false
    @State private var mensajeError = ""
    @State private var mostrarError = false

    @State private var filtroSeleccionado = "Todos"
    @State private var mostrarColores = false
    @State private var irAlDashboard = false
    
    private let paletasHex: [String: String] = [
        "Minimal": "#5C50F6",
        "Elegante": "#252525",
        "Vibrante": "#F43F76",
        "Pastel": "#B58BEF",
        "Oscuro": "#30205F",
        "Natural": "#43865A"
    ]

    private let columnas = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private let paletas: [PaletaTienda] = [
        PaletaTienda(
            nombre: "Minimal",
            icono: "🌸",
            colores: [.indigo, .purple, .purple.opacity(0.6), .purple.opacity(0.2)],
            principal: Color(hex: "#5C50F6")
        ),
        PaletaTienda(
            nombre: "Elegante",
            icono: "🖤",
            colores: [.black, .gray, .yellow.opacity(0.7), .brown.opacity(0.3)],
            principal: Color(hex: "#252525")
        ),
        PaletaTienda(
            nombre: "Vibrante",
            icono: "🌈",
            colores: [.pink, .red, .orange, .pink.opacity(0.4)],
            principal: Color(hex: "#F43F76")
        ),
        PaletaTienda(
            nombre: "Pastel",
            icono: "🌸",
            colores: [.purple.opacity(0.7), .pink, .pink.opacity(0.4), .indigo.opacity(0.3)],
            principal: Color(hex: "#B58BEF")
        ),
        PaletaTienda(
            nombre: "Oscuro",
            icono: "🌙",
            colores: [.purple, .black, .indigo, .gray],
            principal: Color(hex: "#30205F")
        ),
        PaletaTienda(
            nombre: "Natural",
            icono: "🌿",
            colores: [.green, .green.opacity(0.7), .mint, .green.opacity(0.2)],
            principal: Color(hex: "#43865A")
        )
    ]

    private let productos: [ProductoPreview] = [
        ProductoPreview(
            nombre: "Polo Oversize Negro",
            precio: "S/ 59.90",
            icono: "tshirt"
        ),
        ProductoPreview(
            nombre: "Set LEGO Classic 500 pzs",
            precio: "S/ 89.90",
            icono: "shippingbox"
        ),
        ProductoPreview(
            nombre: "Zapatillas Urbanas",
            precio: "S/ 129.90",
            icono: "shoe"
        ),
        ProductoPreview(
            nombre: "Mochila Negra",
            precio: "S/ 79.90",
            icono: "backpack"
        )
    ]

    private var paletaActual: PaletaTienda {
        let paletaBase = paletas.first {
            $0.nombre == tienda.paletaSeleccionada
        } ?? paletas[0]

        return PaletaTienda(
            nombre: paletaBase.nombre,
            icono: paletaBase.icono,
            colores: paletaBase.colores,
            principal: Color(hex: tienda.colorPrincipalHex)
        )
    }

    var body: some View {
        VStack(spacing: 0) {

            // Contenido desplazable
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    encabezado

                    VistaPreviaTiendaView(
                        nombreTienda: tienda.nombreTienda,
                        descripcion: tienda.descripcion,
                        colorPrincipal: paletaActual.principal,
                        filtroSeleccionado: $filtroSeleccionado,
                        productos: productos
                    )
                    seccionPaletas

                    botonPersonalizarColores

                    seccionEstiloBotones
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Color(hex: "#FAFAFC"))

            // Botón inferior
            botonGuardar
        }
        .background(Color(hex: "#FAFAFC"))
        .alert("Aviso", isPresented: $mostrarError) {
            Button("Aceptar", role: .cancel) { }
        } message: {
            Text(mensajeError)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $irAlDashboard) {
            DashboardView(
                tienda: tienda,
                onCerrarSesion: onCerrarSesion
            )
        }
        
        .sheet(isPresented: $mostrarColores) {
            PersonalizarColoresView(
                colorSeleccionado: Binding(
                    get: {
                        Color(hex: tienda.colorPrincipalHex)
                    },
                    set: { nuevoColor in
                        tienda.paletaSeleccionada = "Personalizada"
                        tienda.colorPrincipalHex = nuevoColor.toHex()
                    }
                )
            )
        }
    }

    // MARK: - Encabezado

    private var encabezado: some View {
        HStack(spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color(hex: "#5C50F6"))
            }

            Text("Personalizar tienda")
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(Color(hex: "#17152D"))

            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Paletas

    private var seccionPaletas: some View {
        VStack(alignment: .leading, spacing: 14) {

            Text("PALETAS PREDISEÑADAS")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color(hex: "#55536F"))

            LazyVGrid(columns: columnas, spacing: 12) {
                ForEach(paletas) { paleta in
                    TarjetaPaletaView(
                        paleta: paleta,
                        seleccionada: tienda.paletaSeleccionada == paleta.nombre
                    ) {
                        tienda.paletaSeleccionada = paleta.nombre
                        if let colorHex = paletasHex[paleta.nombre] {
                                tienda.colorPrincipalHex = colorHex
                            }
                        
                    }
                }
            }
        }
    }

    // MARK: - Personalizar colores

    private var botonPersonalizarColores: some View {
        Button {
            mostrarColores = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(Color(hex: "#5C50F6"))

                Text("Personalizar colores")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(hex: "#17152D"))

                Spacer()

                Text("Abrir")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(hex: "#5C50F6"))

                Image(systemName: "chevron.right")
                    .foregroundStyle(Color(hex: "#5C50F6"))
            }
            .padding(18)
            .background(Color(hex: "#F0F1F8"))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Estilo de botones

    private var seccionEstiloBotones: some View {
        VStack(alignment: .leading, spacing: 14) {

            Text("ESTILO DE BOTONES")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color(hex: "#55536F"))

            HStack(spacing: 10) {
                ForEach(
                    ["Redondeado", "Cuadrado", "Píldora"],
                    id: \.self
                ) { estilo in

                    Button {
                        tienda.estiloBoton = estilo
                    } label: {
                        Text(estilo)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(
                                tienda.estiloBoton == estilo
                                ? Color(hex: "#5C50F6")
                                : Color(hex: "#17152D")
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(.white)
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: radioParaEstilo(estilo)
                                )
                            )
                            .overlay {
                                RoundedRectangle(
                                    cornerRadius: radioParaEstilo(estilo)
                                )
                                .stroke(
                                    tienda.estiloBoton == estilo
                                    ? Color(hex: "#5C50F6")
                                    : Color(hex: "#DCE1EE"),
                                    lineWidth: tienda.estiloBoton == estilo ? 2 : 1
                                )
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Guardar diseño

   
    private var botonGuardar: some View {
        Button {
            Task {
                await guardarDiseno()
            }
        } label: {
            HStack {
                if guardando {
                    ProgressView()
                        .tint(.white)
                }

                Text(guardando ? "Guardando..." : "Guardar diseño")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 19)
            .background(paletaActual.principal)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(guardando)
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color(hex: "#FAFAFC"))
    }
    
    @MainActor
    private func guardarDiseno() async {

        guard !tokenUsuario.isEmpty else {
            mensajeError = "No se encontró el token del usuario. Inicia sesión nuevamente."
            mostrarError = true
            return
        }

        guard let id = tienda.idServidor, !id.isEmpty else {
            mensajeError = "No se encontró el ID de la tienda en el servidor."
            mostrarError = true
            return
        }

        guardando = true

        let payload = TiendaPayload(
            nombreTienda: tienda.nombreTienda,
            descripcion: tienda.descripcion,
            whatsapp: tienda.whatsapp,
            paletaSeleccionada: tienda.paletaSeleccionada,
            colorPrincipalHex: tienda.colorPrincipalHex,
            estiloBoton: tienda.estiloBoton
        )

        do {
            let respuesta = try await APIService.actualizarTienda(
                id: id,
                payload: payload,
                token: tokenUsuario
            )

            try modelContext.save()

            print("Tienda actualizada correctamente")
            print("ID: \(respuesta.id)")

            irAlDashboard = true

        } catch {
            mensajeError = error.localizedDescription
            mostrarError = true

            print("Error al actualizar tienda: \(error.localizedDescription)")
        }

        guardando = false
    }

    private func radioParaEstilo(_ estilo: String) -> CGFloat {
        switch estilo {
        case "Cuadrado": return 8
        case "Píldora": return 30
        default: return 16
        }
    }
}

// MARK: - Modelo de paleta

struct PaletaTienda: Identifiable {
    let id = UUID()
    let nombre: String
    let icono: String
    let colores: [Color]
    let principal: Color
}

// MARK: - Modelo de producto de ejemplo

struct ProductoPreview: Identifiable {
    let id = UUID()
    let nombre: String
    let precio: String
    let icono: String
}

// MARK: - Tarjeta de paleta

struct TarjetaPaletaView: View {
    let paleta: PaletaTienda
    let seleccionada: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            VStack(alignment: .leading, spacing: 12) {

                HStack(spacing: 8) {
                    Text(paleta.icono)
                        .font(.system(size: 23))

                    ForEach(
                        Array(paleta.colores.enumerated()),
                        id: \.offset
                    ) { _, color in
                        Circle()
                            .fill(color)
                            .frame(width: 17, height: 17)
                    }

                    Spacer(minLength: 0)

                    if seleccionada {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color(hex: "#5C50F6"))
                    }
                }

                Text(paleta.nombre)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(hex: "#17152D"))
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 86, alignment: .leading)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        seleccionada
                        ? Color(hex: "#5C50F6")
                        : Color(hex: "#E3E7F1"),
                        lineWidth: seleccionada ? 2 : 1
                    )
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Vista previa

struct VistaPreviaTiendaView: View {
    
    let nombreTienda: String
    let descripcion: String
    let colorPrincipal: Color
    @Binding var filtroSeleccionado: String
    let productos: [ProductoPreview]

    private var productosFiltrados: [ProductoPreview] {
        switch filtroSeleccionado {
        case "Nuevos":
            return Array(productos.prefix(2))
        case "Ofertas":
            return Array(productos.suffix(2))
        default:
            return productos
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {

            HStack(spacing: 14) {
                Text("MI")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(.white.opacity(0.22))
                    .clipShape(Circle())
                    .overlay {
                        Circle().stroke(.white.opacity(0.4), lineWidth: 2)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(nombreTienda)
                        .font(.system(size: 22, weight: .bold))

                    Text(descripcion.isEmpty ? "Tu descripción aquí" : descripcion)
                        .font(.system(size: 14))
                        .lineLimit(2)
                }

                Spacer(minLength: 0)
            }
            .foregroundStyle(.white)

            HStack(spacing: 4) {
                ForEach(["Todos", "Nuevos", "Ofertas"], id: \.self) { filtro in
                    Button {
                        filtroSeleccionado = filtro
                    } label: {
                        Text(filtro)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(
                                filtroSeleccionado == filtro
                                ? colorPrincipal
                                : .white
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background {
                                if filtroSeleccionado == filtro {
                                    Capsule().fill(.white)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(.black.opacity(0.12))
            .clipShape(Capsule())

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(productosFiltrados) { producto in
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: producto.icono)
                                .font(.system(size: 34))
                                .foregroundStyle(colorPrincipal)
                                .frame(width: 108, height: 90)
                                .background(Color(hex: "#F3F4F8"))
                                .clipShape(RoundedRectangle(cornerRadius: 9))

                            Text(producto.nombre)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Color(hex: "#17152D"))
                                .lineLimit(2)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Text(producto.precio)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color(hex: "#55536F"))
                        }
                        .padding(7)
                        .frame(width: 124)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(16)
        .background(colorPrincipal)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .animation(.easeInOut(duration: 0.2), value: colorPrincipal)
    }
}

// MARK: - Selector de color

struct PersonalizarColoresView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var colorSeleccionado: Color

    var body: some View {
        NavigationStack {
            Form {
                ColorPicker(
                    "Color principal",
                    selection: $colorSeleccionado,
                    supportsOpacity: false
                )
            }
            .navigationTitle("Personalizar colores")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Color hexadecimal


import UIKit

extension Color {
    init(hex: String) {
        let codigo = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        let valor = UInt64(codigo, radix: 16) ?? 0

        self.init(
            .sRGB,
            red: Double((valor >> 16) & 0xFF) / 255,
            green: Double((valor >> 8) & 0xFF) / 255,
            blue: Double(valor & 0xFF) / 255,
            opacity: 1
        )
    }

    // Convierte el color a formato hexadecimal
    func toHex() -> String {
        var rojo: CGFloat = 0
        var verde: CGFloat = 0
        var azul: CGFloat = 0
        var alfa: CGFloat = 0

        UIColor(self).getRed(
            &rojo,
            green: &verde,
            blue: &azul,
            alpha: &alfa
        )

        return String(
            format: "#%02X%02X%02X",
            Int(rojo * 255),
            Int(verde * 255),
            Int(azul * 255)
        )
    }
}


#Preview {
    NavigationStack {
        PersonalizarTiendaView(
            tienda: Tienda(
                nombreTienda: "Mi Tienda",
                descripcion: "Mi tienda de prueba",
                whatsapp: "999888777"
            )
        )
    }
}
