//
//  OrderCardView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//


import SwiftUI

struct OrderCardView: View {

    let pedido: Order

    let colorPrincipal: Color
    
    var onCambiarEstado: (OrderStatus) -> Void

    var body: some View {

        VStack(alignment: .leading, spacing: 14) {

            // MARK: - Encabezado

            HStack {

                VStack(alignment: .leading, spacing: 4) {

                    Text(pedido.numero)
                        .font(.headline.bold())
                        .foregroundStyle(.primary)

                    Text(pedido.fecha)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                
                Menu {
                    ForEach(OrderStatus.allCases.filter { $0 != .all }) { estado in

                        Button {
                            onCambiarEstado(estado)
                        } label: {
                            if estado == pedido.estado {
                                Label(estado.rawValue, systemImage: "checkmark")
                            } else {
                                Text(estado.rawValue)
                            }
                        }
                    }

                } label: {

                    HStack(spacing: 5) {
                        Text(pedido.estado.rawValue)

                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(colorFondoEstado)
                    .foregroundStyle(colorTextoEstado)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

            }

            // MARK: - Cliente

            Text(pedido.cliente)
                .font(.subheadline)
                .foregroundStyle(Color(hex: "#6E6E77"))

            Divider()

            // MARK: - Productos

            VStack(spacing: 10) {

                ForEach(pedido.productos) { producto in

                    HStack {

                        Text("\(producto.nombre) × \(producto.cantidad)")
                            .font(.subheadline)
                            .foregroundStyle(.primary)

                        Spacer(minLength: 8)

                        Text("S/\(producto.subtotal, specifier: "%.0f")")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                }
            }

            Divider()

            // MARK: - Total

            HStack {

                Text("Total")
                    .font(.headline.bold())
                    .foregroundStyle(.primary)

                Spacer()

                Text("S/\(pedido.total, specifier: "%.0f")")
                    .font(.headline.bold())
                    .foregroundStyle(colorPrincipal)
            }
        }
        .padding(18)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(
            color: .black.opacity(0.05),
            radius: 8,
            x: 0,
            y: 3
        )
    }

   
    private var colorFondoEstado: Color {
        switch pedido.estado {
        case .pending:
            return Color(hex: "#FFF6CC")
        case .contacted:
            return Color(hex: "#DCEBFF")
        case .deliveryPending:
            return Color(hex: "#FCE4D6")
        case .completed:
            return Color(hex: "#D8F5E3")
        case .all:
            return Color(hex: "#F2F2F5")
        }
    }

    private var colorTextoEstado: Color {
        switch pedido.estado {
        case .pending:
            return Color(hex: "#9A7415")
        case .contacted:
            return Color(hex: "#1D5FD6")
        case .deliveryPending:
            return Color(hex: "#B85C22")
        case .completed:
            return Color(hex: "#167947")
        case .all:
            return .secondary
        }
    }

}
