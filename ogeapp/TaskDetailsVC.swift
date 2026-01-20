//
//  TaskDetailsVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 30.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import SQLite
class TaskDetailsVC: UIViewController {
    @IBOutlet weak var bodyImageViewOutlet: UIImageView!
    var id: Int = 0
    var subjectId: Int = 0
    var body: Data = Data()
    var comment:Data = Data()
    var answer: String = ""
    var answerType: String = ""
    var videoLink: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        print(body)
//        let dataBody : Data = Data(base64Encoded: itm["body"] as! String, options: .ignoreUnknownCharacters)!
//        let dataDecoded:NSData = NSData(base64Encoded: body, options: NSData.Base64DecodingOptions(rawValue: 0))!
        let decodedimage:UIImage = UIImage(data: body as Data)!
        bodyImageViewOutlet.image = decodedimage
        
    }
}
