//
//  CreateNewEnvironmentPolicyViewController.swift
//  KidsSaveOcean
//
//  Created by Neha Mittal on 9/16/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import UIKit

class CreateNewEnvironmentPolicyViewController: UIViewController, Instantiatable {

    @IBOutlet weak var tableView: UITableView!

    var cellHeight: CGFloat = UIScreen.main.bounds.size.height < 736 ? 60 : 70
    var trackTheHijackButtonHeight: CGFloat = UIScreen.main.bounds.size.height < 736 ? 95 : 104

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.backgroundColor = .backgroundWhite
        navigationController?.setStatusBarColor(UIColor.clear)
    }
}

extension CreateNewEnvironmentPolicyViewController: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row < tableView.numberOfRows(inSection: indexPath.section) - 1 {
            return cellHeight
        } else {
            return trackTheHijackButtonHeight
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        if indexPath.row == 5 {
            guard let trackCell = tableView.dequeueReusableCell(withIdentifier: "TrackTableViewCell", for: indexPath) as? TrackTableViewCell else { fatalError("Wrong cell type. There is expected TrackTableViewCell")}
            return trackCell
        }

        guard let cell = tableView.dequeueReusableCell(withIdentifier: "EnvironmentCell", for: indexPath) as? EnvironmentTableViewCell else { fatalError("Wrong cell type. There is expected EnvironmentTableViewCell") }
        
        var textTitle = ""
        var imageName = ""
        cell.environmentLabel.textColor = .white
        
        switch indexPath.row {
        case 0:
            textTitle = "How does it work?"
            imageName = "How"
            cell.playImageView.isHidden = false
        case 1:
            textTitle = "Follow these 7 Steps"
            imageName = "Follow"
        case 2:
            textTitle = "Vote now on a policy we'll push"
            imageName = "Vote"
        case 3:
            textTitle = "Sign Up and update signatures"
            imageName = "SignUp"
        case 4:
            textTitle = "Multiply your Impact"
            imageName = "Multiply"
       // case 5:
            
        default:
            textTitle = ""
            imageName = ""
        }
        
        cell.environmentLabel.text = textTitle
        cell.environmentImageView.image = UIImage(named: imageName)
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    
        let taskViewController: UIViewController
        switch indexPath.row {
        case 0:
            taskViewController = YouthInitiativeProcessViewController.instantiate()
            
        case 1:
            taskViewController = Follow7StepsViewController.instantiate()

        case 2:
            taskViewController = VoteNowViewController.instantiate()

        case 3:
            taskViewController = SignUpUpdateViewController.instantiate()

        case 4:
            taskViewController = MultiplympactViewController.instantiate()

        case 5:
            let campaignID = AppEnvironment.current.userStore.user.campaign?.id
            let liveCampaign = AppEnvironment.current.campaignStore.isLive(campaignID: campaignID)
            taskViewController = liveCampaign ? TrackTheHijackLiveCampaignViewController.instantiate() : TrackTheHijackViewController.instantiate()

        default:
            taskViewController = YouthInitiativeProcessViewController.instantiate()

        }

        taskViewController.title = ""
        navigationController?.pushViewController(taskViewController, animated: true)
    }
}
