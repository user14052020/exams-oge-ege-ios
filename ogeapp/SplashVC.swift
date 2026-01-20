//
//  SplashVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 27.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import SQLite
//import Firebase
//import FirebaseInstanceID
//import FirebaseMessaging
//import UserNotifications

class SplashVC: UIViewController {
    var currentVersionOnServer = 0
    @IBOutlet weak var ogeButtonOutlet: UIButton!
    @IBOutlet weak var egeButtonOutlet: UIButton!
    
    
    override func viewDidLoad() {
        
        
        super.viewDidLoad()
        
        //        if let token = Messaging.messaging().fcmToken {
        //            print("\n\n\n\n\n\n\n\n\n\n ====== TOKEN DCS: " + token)
        //        }
        navigationController?.navigationBar.barTintColor = UIColor(red:242/255, green:245/255, blue:245/255, alpha:1.00)
        
        ogeButtonOutlet.layer.cornerRadius = 5
        ogeButtonOutlet.layer.shadowRadius = 8
        ogeButtonOutlet.layer.shadowOffset = .zero
        ogeButtonOutlet.layer.shadowOpacity = 1
        ogeButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
        egeButtonOutlet.layer.cornerRadius = 5
        egeButtonOutlet.layer.shadowRadius = 8
        egeButtonOutlet.layer.shadowOffset = .zero
        egeButtonOutlet.layer.shadowOpacity = 1
        egeButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Hide the navigation bar on the this view controller
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // Show the navigation bar on other view controllers
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        checkIfUserIsSubscribedToProduct()
        getCurrentVersionFromServer()
        
        
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segueLoading" {
            let vc = segue.destination as! LoadingVC
            vc.currentVersionOnServer = currentVersionOnServer
        }
        
    }
    
    func checkIfUserIsSubscribedToProduct(){
        if DataStoreManager().wasPurchased{
            let receiptURL = Bundle.main.appStoreReceiptURL
            let receipt = NSData(contentsOf: receiptURL!)
            let requestContents: [String: Any] = [
                "receipt-data": receipt!.base64EncodedString(options: []),
                "password": "321a4a5e9a314e40a8acf75c0f456eb2"
            ]
            
            let appleServer = receiptURL?.lastPathComponent == "sandboxReceipt" ? "sandbox" : "buy"
            
            let stringURL = "https://\(appleServer).itunes.apple.com/verifyReceipt"
            let jsonData = try? JSONSerialization.data(withJSONObject: requestContents)
            var request = URLRequest(url: NSURL.init(string: stringURL)! as URL)
            request.httpMethod = "POST"
            request.httpBody = jsonData
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.timeoutInterval = 30
            
            Alamofire.request(request).responseJSON { response in
                    if let value = response.result.value as? NSDictionary {
                        
                        guard let receipt = value["receipt"] as? NSDictionary else {
                            DataStoreManager().wasPurchased = false
                            return
                        }
                        
                        if let arrayInApp = receipt["in_app"] as? [[String:AnyObject]]{
                           
                            guard let expiresDate = arrayInApp[0]["expires_date"]! as? String else {
                                DataStoreManager().wasPurchased = false
                                return
                            }
                            let dateFormatter = DateFormatter()
                            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
                            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss 'Etc/GMT'"
                            if let expiresTime = dateFormatter.date(from:expiresDate){
                                let currentTime = Date().timeIntervalSince1970
                                let expired = currentTime > expiresTime.timeIntervalSince1970
                                if expired {
                                    DataStoreManager().wasPurchased = false
                                }
                            }

                     }
                    
                    } else {
                        DataStoreManager().wasPurchased = false
                        print("Receiving receipt from App Store failed: \(response.result)")
                        self.showAlert()
                    }
            }
        }

    }
    
    private func getCurrentVersionFromServer(){
        
        let urlString = "https://ogeapp.ru//admin/api/get-settings.php?key=PoKznZwCStqCgyU7S8hUFkUPxJt6iXEloH8sNG9s"
        var request = URLRequest(url: NSURL.init(string: urlString)! as URL)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        Alamofire.request(request).responseJSON { response in
            if response.result.isSuccess {
                if let arrayOfItems = response.result.value as? [[String:AnyObject]] {
                    for itm in arrayOfItems {
                        if itm["name"] as! String == "current_version"{
                            self.currentVersionOnServer = Int(itm["value"]as! String) ?? 0
                            
                            print("localBaseVersion \(DataStoreManager().currentVersion) serverBaseVersion \(self.currentVersionOnServer)")
                            if self.currentVersionOnServer != DataStoreManager().currentVersion{
                                print("currentVersionOnServer != currentVersionOnLocal")
                                DataStoreManager().numberOfTasksInOptionsHasBeenUpdated = false
                                self.performSegue(withIdentifier: "segueLoading", sender: self)
                            }
                        }
                        
                
                        
                        
                    }
                    
                }else{
                    print(response.result.value!)
                    self.showAlert()
                    
                }
            }else {
                print("Ошибка при запросе данных\(String(describing: response.result.error))")
                self.showAlert()
                
            }
        }
    }
    
    func showAlert(){
        let alert = UIAlertController(title: "Ошибка", message: "Не удалось связаться с сервером. Пожалуйста проверьте соединение с интернетом и перезагрузите приложение", preferredStyle: .alert)
                                   alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                                   self.present(alert, animated: true)
    }
}
//структура для вывода на ячейки
struct settingsStruct {
    let name: String
    let value: String
    
}


