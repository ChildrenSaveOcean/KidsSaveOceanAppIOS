//
//  LetterTrackerViewController.swift
//  KidsSaveOcean
//
//  Created by Oleg Ivaniv on 12/5/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import UIKit

final class LetterTrackerViewController: UIViewController, @MainActor Instantiatable {

    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var pickerView: UIPickerView!

    private var countriesStore: CountriesStore { AppEnvironment.current.countriesStore }
    private lazy var countriesData = countriesStore.countries.sorted(by: {$0.name < $1.name})

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViewElements()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if let nearestCountry = countriesStore.userCountry(near: AppEnvironment.current.locationStore.currentLocation),
            let indextOfCountry = countriesData.firstIndex(where: { (country) -> Bool in
                country.name == nearestCountry.name
            }) {
            pickerView.selectRow(indextOfCountry, inComponent: 0, animated: true)
        }
    }

    private func setupViewElements() {
        setupNavigationBar()
        setupSubmitButton()
    }

    private func setupNavigationBar() {
        let fontColor = UIColor.black
        let titleLalel = UILabel()

        let attributedString = NSMutableAttributedString(string: "Letter Tracker")

        let length = attributedString.length
        let range = NSRange(location: 0, length: length)
        let font =  UIFont.proRegular20

        attributedString.addAttribute(NSAttributedString.Key.font, value: font, range: range)
        attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: fontColor, range: range)

        titleLalel.attributedText = attributedString
        navigationItem.titleView = titleLalel

        navigationController?.setNavigationBarHidden(false, animated: false)
    }

    private func setupSubmitButton() {
        submitButton.layer.cornerRadius = 5
    }

    @IBAction func enterLetterInTheTracker(_ sender: Any) {
        let viewAlert = UIAlertController(title: "Are you certain you've stamped and mailed it?", message: "", preferredStyle: .alert)

        let noAction = UIAlertAction(title: "No, not yet", style: .cancel, handler: nil)
        noAction.setAppTextColor()
        viewAlert.addAction(noAction)
        
        let yesAction = UIAlertAction(title: "Yes, I've already mailed it!", style: .default, handler: { _ in
            self.updateLettersTracker()
        })
        yesAction.setAppTextColor()
        viewAlert.addAction(yesAction)
        
        self.present(viewAlert, animated: true, completion: nil)

    }

    private func updateLettersTracker() {

        let selectedCountryNum = pickerView.selectedRow(inComponent: 0)
        let selectedCountry = countriesData[selectedCountryNum]
        Task { await countriesStore.recordLetter(forCountry: selectedCountry.code) }
        
        let viewAlert = UIAlertController(title: "Your Letter Has Been Recorded", message: "Congratulations! You're one of us now. A Fatechanger.", preferredStyle: .alert)
        let action = UIAlertAction(title: "Fatechangers click here", style: .default, handler: { _ in
            AppEnvironment.current.userStore.incrementLettersWritten()
            self.gotoDashBoard()
        })
        action.setAppTextColor()
        viewAlert.addAction(action)
        self.present(viewAlert, animated: true, completion: nil)
    }

    private func gotoDashBoard() {
        tabBarController?.refreshSelectedTab()
        tabBarController?.switchToDashboardScreen()
        guard let dashboardVC: DashboardViewController = tabBarController?.getSelectedTabMainViewController() else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(10)) {
            if dashboardVC.meterPointer != nil {
                dashboardVC.switchTask2(self)
            }
        }
    }

}

// MARK: - UIPickerViewDataSource
extension LetterTrackerViewController: UIPickerViewDataSource {

    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return countriesData.count
    }
}

// MARK: - UIPickerViewDelegate
extension LetterTrackerViewController: UIPickerViewDelegate {

    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        let attributedString = NSAttributedString(string: countriesData[row].name, attributes: [NSAttributedString.Key.foregroundColor: UIColor.black])
        return attributedString
    }
}
