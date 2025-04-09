//
//  String+Extensions.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/8/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import Foundation

enum LocalizableTableName: String {
    case normal = "Localizable"
}

extension String {

    func localized(_ tableName: LocalizableTableName = .normal) -> String {
        return NSLocalizedString(self, tableName: tableName.rawValue, comment: "")
    }
}
