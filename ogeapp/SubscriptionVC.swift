//
//  SubscriptionVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 13.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
import StoreKit
import SafariServices

class SubscriptionVC: UIViewController,SKProductsRequestDelegate, SKPaymentTransactionObserver,SFSafariViewControllerDelegate {
    
    var myProduct: SKProduct?
    
    @IBAction func privacyTap(_ sender: Any) {
        let safariVC = SFSafariViewController(url: NSURL(string:"https://ogeapp.ru/privacy.html")! as URL)
        self.present(safariVC, animated: true, completion: nil)
        safariVC.delegate = self
    }
    @IBAction func restorePurchasesTap(_ sender: Any) {
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
    
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        // ...
        print("1")
    }


    @IBAction func oneYearButtonTap(_ sender: Any) {
        let productIdentifiers = "ogeapponeyear"
        fetchProducts(productIdentifiers: productIdentifiers)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
            guard let myProduct = self.myProduct else{
                print(" can't let myProduct = myProduct")
                return
            }
            
            if SKPaymentQueue.canMakePayments(){
                let payment = SKPayment(product: myProduct)
                SKPaymentQueue.default().add(self)
                SKPaymentQueue.default().add(payment)
            }
        })
    }
    @IBAction func conditionsButtonTap(_ sender: Any) {
        let conditions = "Оплата будет списана с вашей учётной записи Apple ID после подтверждения покупки. Подписка автоматически продлевается, если её не отменить как минимум за 24 часа до окончания оплаченного периода. При возобновлении подписки деньги с вашего аккаунта будут списаны в течение 24 часов. Вы можете управлять своими подписками и отменять их в настройках учётной записи в App Store."
        let alert = UIAlertController(title: "Условия", message: "\(conditions)", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        
        
        self.present(alert, animated: true)
    }

    @IBOutlet weak var oneYearButtonOutlet: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        DispatchQueue.main.async(execute: {
            let request = SKProductsRequest()
            request.delegate = self
            request.start()
        }
        )
    }
    
    func fetchProducts(productIdentifiers: String){
        let request = SKProductsRequest(productIdentifiers: [productIdentifiers])
        request.delegate = self
        request.start()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        oneYearButtonOutlet.layer.borderWidth = 1
        oneYearButtonOutlet.layer.borderColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00).cgColor
        oneYearButtonOutlet.layer.cornerRadius = 5
        

        

        
    }
    
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        if let product = response.products.first{
            
            myProduct = product
            //
            //
            //            print(product.productIdentifier)
            //            print(product.price)
            //            print(product.priceLocale)
            //            print(product.localizedTitle)
            //            print(product.localizedDescription)
            
        }else{
            print(" can't let product = response.products.first")
        }
        //
        
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            switch transaction.transactionState {
            case .purchasing:
                print("purchasing")
                break
            case .purchased, .restored:
                print(".purchased, .restored")
                DataStoreManager().wasPurchased = true
                SKPaymentQueue.default().finishTransaction(transaction)
                SKPaymentQueue.default().remove(self)
                performSegueToReturnBack()
                break
            case .failed, .deferred:
                print(".failed, .deferred")
                SKPaymentQueue.default().finishTransaction(transaction)
                SKPaymentQueue.default().remove(self)
                break
            default:
                print("default")
                SKPaymentQueue.default().finishTransaction(transaction)
                SKPaymentQueue.default().remove(self)
                break
            }
        }
        
    }
    func performSegueToReturnBack()  {
        if let nav = self.navigationController {
            nav.popViewController(animated: true)
        } else {
            self.dismiss(animated: true, completion: nil)
        }
    }
}
