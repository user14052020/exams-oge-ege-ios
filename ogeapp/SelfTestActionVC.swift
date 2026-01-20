//
//  PopupActionViewController.swift
//  CustomDialogBox
//
//  Created by Shubham Singh on 01/04/20.
//  Copyright © 2020 Shubham Singh. All rights reserved.
//

import UIKit

//Protocol to inform the Parent viewController to take some action based on the dialog box
protocol PopUpProtocol {
    func handleActionForTaskTypeSelfTest(action: Bool)
}

class SelfTestActionVC: UIViewController {
    
    static let identifier = "SelfTestActionVC"
    
    var delegate: PopUpProtocol?
    var answerBody = Data()
    var hideRigthAnswerButton = false
    
    //MARK:- outlets for the view controller
    @IBOutlet weak var answerBodyImageViewOutlet: UIImageView!
    @IBOutlet weak var dialogBoxView: UIView!
    @IBOutlet weak var gotoStoreButton: UIButton!
    @IBOutlet weak var laterButton: UIButton!
    
    //MARK:- lifecyle methods for the view controller
    override func viewDidLoad() {
        super.viewDidLoad()
        gotoStoreButton.isHidden = hideRigthAnswerButton
        //adding an overlay to the view to give focus to the dialog box
//        view.backgroundColor = UIColor.black.withAlphaComponent(0.50)
//
//        //customizing the dialog box view
        dialogBoxView.layer.cornerRadius = 6.0
        dialogBoxView.layer.borderWidth = 1.2
        dialogBoxView.layer.borderColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00).cgColor
//

    }
    override func viewWillAppear(_ animated: Bool) {
        if let decodedImage:UIImage = UIImage(data: answerBody as Data) {
            answerBodyImageViewOutlet.image = decodedImage
            
        }
    }
    //MARK:- outlet functions for the viewController
    @IBAction func rigthAnswerPressed(_ sender: Any) {
        self.delegate?.handleActionForTaskTypeSelfTest(action: true)
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func XmarkButtonPressed(_ sender: Any) {
        self.delegate?.handleActionForTaskTypeSelfTest(action: false)
        self.dismiss(animated: true, completion: nil)
    }
    
    //MARK:- functions for the viewController
    static func showPopup(parentVC: UIViewController, answerBody: Data, hideRigthAnswerButton: Bool){
        //creating a reference for the dialogView controller
        if let selfTestActionVC = UIStoryboard(name: "CustomView", bundle: nil).instantiateViewController(withIdentifier: "SelfTestActionVC") as? SelfTestActionVC {
            selfTestActionVC.modalPresentationStyle = .custom
            selfTestActionVC.modalTransitionStyle = .crossDissolve
            
            //setting the delegate of the dialog box to the parent viewController
            selfTestActionVC.delegate = parentVC as? PopUpProtocol
            selfTestActionVC.answerBody = answerBody
            selfTestActionVC.hideRigthAnswerButton = hideRigthAnswerButton
            //presenting the pop up viewController from the parent viewController
            parentVC.present(selfTestActionVC, animated: true)
        }
    }
    
}
