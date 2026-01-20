//
//  VideoVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 15.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
import WebKit

class VideoVC: UIViewController {

    var videoLink = ""
    @IBOutlet weak var webView: WKWebView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        print(videoLink)
        
        let parsed = videoLink.replacingOccurrences(of: "https://youtu.be/", with: "https://youtube.com/embed/")
        if let url = URL(string: parsed){
        let request = URLRequest(url:url)
            webView.load(request)
            webView.scrollView.bounces = false
        }else{
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        webView.reload();
    }


}
