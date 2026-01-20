//
//  TheoryWebViewVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 19.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import UIKit
import WebKit
class TheoryWebViewVC: UIViewController {
var pdfName = ""
    @IBOutlet weak var webViewOutlet: WKWebView!
    override func viewDidLoad() {
        super.viewDidLoad()
        if let asset = NSDataAsset(name: pdfName) {
              let url = Bundle.main.bundleURL

              webViewOutlet.load(asset.data, mimeType: "application/pdf", characterEncodingName:"", baseURL:url)

         }
    }
    

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

    }
}
