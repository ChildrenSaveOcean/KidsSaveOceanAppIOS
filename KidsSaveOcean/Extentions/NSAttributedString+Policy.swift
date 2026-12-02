//
//  NSAttributedString+Policy.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import UIKit

extension NSAttributedString {

    /// "Policy chosen: <policy>" with the policy in semibold. Moved from
    /// `HijackPoliciesViewModel.getPolicyAttrString(for:)`.
    @MainActor
    static func policyChosen(_ policy: String) -> NSAttributedString {

        let result = NSMutableAttributedString(string: "Policy chosen: ", attributes: [.font: UIFont.proRegular15])
        result.append(NSAttributedString(string: policy, attributes: [.font: UIFont.proSemiBold15]))
        return result
    }
}
