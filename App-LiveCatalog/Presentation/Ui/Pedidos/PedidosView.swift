//
//  PedidosView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//


import SwiftUI

struct PedidosView: View {

    let tienda: Tienda

    @State private var filtroSeleccionado: OrderStatus = .all

    // Color principal de la tienda
    private var colorPrincipal: Color {
        Color(hex: tienda.colorPrincipalHex)
    }

    // Pedidos de prueba
    @State private var pedidosDePrueba: [Order] = [

        Order(
            numero: "#001",
            fecha: "12 Sep 2026",
            cliente: "María García",
            estado: .pending,
            productos: [
                OrderItem(nombre: "Polo Oversize Negro", cantidad: 2, subtotal: 80),
                OrderItem(nombre: "Set LEGO Classic 500 pzs", cantidad: 1, subtotal: 89)
            ]
        ),

        Order(
            numero: "#002",
            fecha: "11 Sep 2026",
            cliente: "Luis Torres",
            estado: .contacted,
            productos: [
                OrderItem(nombre: "Torta de Chocolate Artesanal", cantidad: 1, subtotal: 55)
            ]
        ),

        Order(
            numero: "#003",
            fecha: "10 Sep 2026",
            cliente: "Ana Ramos",
            estado: .completed,
            productos: [
                OrderItem(nombre: "Audífonos Inalámbricos", cantidad: 1, subtotal: 75),
                OrderItem(nombre: "Funda iPhone 15 Premium", cantidad: 2, subtotal: 44)
            ]
        )
    ]

    // Filtrar pedidos según el estado seleccionado
    private var pedidosFiltrados: [Order] {

        if filtroSeleccionado == .all {
            return pedidosDePrueba
        }

        return pedidosDePrueba.filter {
            $0.estado == filtroSeleccionado
        }
    }

    var body: some View {

        VStack(spacing: 0) {

            // Encabezado
            VStack(alignment: .leading, spacing: 16) {

                Text("Pedidos")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.primary)

                Divider()

                // Filtros
                ScrollView(.horizontal, showsIndicators: false) {

                    HStack(spacing: 10) {

                        ForEach(OrderStatus.allCases) { estado in

                            Button {

                                withAnimation(.easeInOut(duration: 0.2)) {
                                    filtroSeleccionado = estado
                                }

                            } label: {

                                Text(estado.rawValue)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(
                                        filtroSeleccionado == estado
                                        ? .white
                                        : Color(hex: "#7A7A86")
                                    )
                                    .padding(.horizontal, 17)
                                    .padding(.vertical, 10)
                                    .background(
                                        filtroSeleccionado == estado
                                        ? colorPrincipal
                                        : Color(hex: "#F2F2F5")
                                    )
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 18)

            // Lista de pedidos
            ScrollView {

                LazyVStack(spacing: 16) {

                    ForEach(pedidosFiltrados) { pedido in

                        OrderCardView(
                            pedido: pedido,
                            colorPrincipal: colorPrincipal,
                            onCambiarEstado: { nuevoEstado in

                                if let indice = pedidosDePrueba.firstIndex(
                                    where: { $0.id == pedido.id }
                                ) {
                                    pedidosDePrueba[indice].estado = nuevoEstado
                                }
                            }
                        )
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    if pedidosFiltrados.isEmpty {

                        ContentUnavailableView(
                            "No hay pedidos",
                            systemImage: "bag",
                            description: Text("No se encontraron pedidos en esta categoría.")
                        )
                        .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 5)
                .padding(.bottom, 20)
            }
        }
        .background(Color(hex: "#FAFAFC"))
        .animation(.easeInOut(duration: 0.2), value: filtroSeleccionado)
    }
}
#Preview {
    PedidosView(
        tienda: Tienda(
            nombreTienda: "Mi Tienda",
            descripcion: "Tienda de prueba",
            whatsapp: "999999999"
        )
    )
}
