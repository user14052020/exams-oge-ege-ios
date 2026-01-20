//
//  PushNotificationManager.swift
//  ogeapp
//
//  Created by Vadim Maharram on 19.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import Firebase
import Alamofire
import FirebaseMessaging
import UIKit
import UserNotifications
class PushNotificationManager: NSObject, MessagingDelegate, UNUserNotificationCenterDelegate {
    let userID: String
    init(userID: String) {
        self.userID = userID
        super.init()
    }
    func registerForPushNotifications() {
        if #available(iOS 10.0, *) {
            // For iOS 10 display notification (sent via APNS)
            UNUserNotificationCenter.current().delegate = self
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: {_, _ in })
            // For iOS 10 data message (sent via FCM)
            Messaging.messaging().delegate = self
        } else {
            let settings: UIUserNotificationSettings =
                UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            UIApplication.shared.registerUserNotificationSettings(settings)
        }
        UIApplication.shared.registerForRemoteNotifications()
        updateFirestorePushTokenIfNeeded()
    }
    func updateFirestorePushTokenIfNeeded() {
        if let token = Messaging.messaging().fcmToken {
            saveToken(token: token)
            
//            let usersRef = Firestore.firestore().collection("users_table").document(userID)
//            usersRef.setData(["fcmToken": token], merge: true)
        }
    }
    func messaging(_ messaging: Messaging, didReceive remoteMessage: MessagingRemoteMessage) {
        print(remoteMessage.appData)
    }
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String) {
        updateFirestorePushTokenIfNeeded()
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print(response)
    }
    
    func saveToken(token:String){
        print(token)
        let urlString = "https://ogeapp.ru//admin/api/save-token.php?key=PoKznZwCStqCgyU7S8hUFkUPxJt6iXEloH8sNG9s&token=\(token)"

        var request = URLRequest(url: NSURL.init(string: urlString)! as URL)
//        request.httpBody = jsonData
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        Alamofire.request(request).responseString { response in
            if response.result.isSuccess {
                print(response)
                print("token was saved")
            }else {
                print("Ошибка при запросе данных\(String(describing: response.result.error))")
                
            }
        }
        
    }
 
}
