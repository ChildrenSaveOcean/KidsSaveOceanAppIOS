//
//  TrackTheHijackLiveCampaignViewController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/6/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import UIKit

class TrackTheHijackLiveCampaignViewController: UIViewController, Instantiatable {
    
    @IBOutlet weak var policyChosenLabel: UILabel!
    @IBOutlet weak var campaignLocation: UILabel!
    @IBOutlet weak var signatureRequiredLabel: UILabel!
    @IBOutlet weak var deadlineLabel: UILabel!
    @IBOutlet weak var totalCollectedSignaturesLabel: UILabel!
    @IBOutlet weak var userPlannedSignatures: UILabel!
    @IBOutlet weak var userCollectedSignatures: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let user = AppEnvironment.current.userStore.user
        let campaignStore = AppEnvironment.current.campaignStore
        guard let userCampaign = user.campaign,
              let campaign = campaignStore.campaign(id: userCampaign.id), campaign.live
            else { return }

        let policyStore = AppEnvironment.current.policyStore
        if let policy = policyStore.policy(id: campaign.hijackPolicy) {
            policyChosenLabel.attributedText = .policyChosen(policy.description)
        }

        let location = policyStore.location(id: campaign.locationId)?.location ?? ""
        campaignLocation.text = "Campaign location: " + location
        
        signatureRequiredLabel.text = "Signatures required: " + String( campaign.signaturesRequired)
        totalCollectedSignaturesLabel.text = "Total collected so far: " + String(campaign.signaturesCollected)
        deadlineLabel.text = "--"
        
        userPlannedSignatures.text = "Your planned signatures: " + String(user.signaturesPledged)
        userCollectedSignatures.text = "Your collected signatures: " + String(userCampaign.signaturesCollected)
        
    }
    
    @IBAction func spreadAction(_ sender: Any) {
        ShareKidsSaveOcean.share(target: self)
    }
    
    @IBAction func updateAction(_ sender: Any) {
        let signUpViewController = SignUpUpdateViewController.instantiate()
        self.navigationController?.pushViewController(signUpViewController, animated: true)
    }
    
    @IBAction func moreInfoAction(_ sender: Any) {
    }
    
}
