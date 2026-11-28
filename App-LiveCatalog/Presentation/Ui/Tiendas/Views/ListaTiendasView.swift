//
//  ListaTiendasView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 10/10/26.
//


import SwiftUI
import SwiftData


struct ListaTiendasView: View {

    @Query private var tiendas: [Tienda]
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            
            List {
                ForEach(tiendas) { tienda in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(tienda.nombreTienda)
                            .font(.headline)

                        Text(tienda.descripcion)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text("WhatsApp: \(tienda.whatsapp)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        modelContext.delete(tiendas[index])
                    }
                }
            }
            .navigationTitle("Mis tiendas")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(tiendas.count)")
                }
            }
            .overlay {
                if tiendas.isEmpty {
                    ContentUnavailableView(
                        "No hay tiendas guardadas",
                        systemImage: "storefront",
                        description: Text("Crea una tienda para verla aquí.")
                    )
                }
            }
        }
    }
}

#Preview {
    ListaTiendasView()
        .modelContainer(for: Tienda.self)
}
