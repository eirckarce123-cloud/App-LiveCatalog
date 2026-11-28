//
//  CrearTiendaModel.swift
//  App-LiveCatalog
//
//  Created by Alumno on 3/10/26.
//

import Foundation
import Observation

@Observable
class CrearTiendaModel {
    
    var nombreTienda: String
    var descripcion: String
    var whatsapp: String
    
    init() {
        self.nombreTienda = ""
        self.descripcion = ""
        self.whatsapp = ""
    }
}
