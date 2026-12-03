//
//  KSOAuthorization.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 5/16/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import Foundation
import FirebaseAuth

class KSOAuthorization: NSObject {

    class func anonymousAuthorization(completion: (() -> Void)?) {

        if Auth.auth().currentUser != nil { // already signed in anonymously
            print("already signed in anonymously, UID: \(Auth.auth().currentUser!.uid)")
            completion?()
            return
        }

        Auth.auth().signInAnonymously { (authResult, error) in

            guard error == nil, let userId = authResult?.user.uid else {

                print("\nThere is a problem with anonimous authorization! \n")
                return
            }

            print("Get signed in anonymously, UID: \(userId)")
            completion?()
        }
    }
}
