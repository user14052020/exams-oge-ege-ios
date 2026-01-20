//
//  MainVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 29.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//


import Foundation
import UIKit
import Alamofire
import SQLite

class OGEMenuVC: UIViewController {
    @IBAction func skypeButtonTap(_ sender: Any) {
        let email = "ogeapp2021@gmail.com"
        let subject = "Репетитор по Skype"
        let body = "Здравствуйте. Я хочу записаться к Вам на занятие"
        let subjectEncoded = subject.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed)!
        let bodyEncoded = body.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed)!
        if let url = URL(string: "mailto:\(email)?subject=\(subjectEncoded)&body=\(bodyEncoded)") {
          if #available(iOS 10.0, *) {
            UIApplication.shared.open(url)
          } else {
            UIApplication.shared.openURL(url)
          }
        }
    }
    @IBOutlet weak var skypeButtonOutlet: UIButton!
    @IBOutlet weak var theoryButtonOutlet: UIButton!
    
    @IBOutlet weak var favoritesButtonOutlet: UIButton!
    @IBOutlet weak var errorsButtonOutlet: UIButton!
    @IBOutlet weak var byTasksButtonOutlet: UIButton!
    @IBOutlet weak var larinButtonOutlet: UIButton!
    
    @IBOutlet weak var fipiButtonOutlet: UIButton!
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segueOgeFipiOptions" {
           let vc = segue.destination as! SubjectsVC
            vc.examName = "oge"
            vc.subjectType = "fipi"
        }
            
         if  segue.identifier == "segueLarinSubjects" {
            let vc = segue.destination as! SubjectsVC
            vc.examName = "oge"
                vc.subjectType = "larin"
        }
         if  segue.identifier == "segueOgeSubjects" {
            let vc = segue.destination as! SubjectsVC
            vc.examName = "oge"
            vc.subjectType = ""
        }
        
             if segue.identifier == "segueOgeFavoritesTasks" {
                 let vc = segue.destination as! TasksVC
                     vc.fromFavorites = true
                     vc.examName = "oge"
        
             }
        if segue.identifier == "segueOgeErrorsTasks" {
            let vc = segue.destination as! TasksVC
            vc.fromErrors = true
            vc.examName = "oge"
            
        }
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.barTintColor = UIColor(red:242/255, green:245/255, blue:245/255, alpha:1.00)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00)]
        
        skypeButtonOutlet.layer.cornerRadius = 5
         skypeButtonOutlet.layer.shadowRadius = 8
         skypeButtonOutlet.layer.shadowOffset = .zero
         skypeButtonOutlet.layer.shadowOpacity = 1
         skypeButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
         theoryButtonOutlet.layer.cornerRadius = 5
         theoryButtonOutlet.layer.shadowRadius = 8
         theoryButtonOutlet.layer.shadowOffset = .zero
         theoryButtonOutlet.layer.shadowOpacity = 1
         theoryButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
        
        favoritesButtonOutlet.layer.cornerRadius = 5
          favoritesButtonOutlet.layer.shadowRadius = 8
          favoritesButtonOutlet.layer.shadowOffset = .zero
          favoritesButtonOutlet.layer.shadowOpacity = 1
          favoritesButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
          errorsButtonOutlet.layer.cornerRadius = 5
          errorsButtonOutlet.layer.shadowRadius = 8
          errorsButtonOutlet.layer.shadowOffset = .zero
          errorsButtonOutlet.layer.shadowOpacity = 1
          errorsButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
        
        byTasksButtonOutlet.layer.cornerRadius = 5
          byTasksButtonOutlet.layer.shadowRadius = 8
          byTasksButtonOutlet.layer.shadowOffset = .zero
          byTasksButtonOutlet.layer.shadowOpacity = 1
          byTasksButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
          larinButtonOutlet.layer.cornerRadius = 5
          larinButtonOutlet.layer.shadowRadius = 8
          larinButtonOutlet.layer.shadowOffset = .zero
          larinButtonOutlet.layer.shadowOpacity = 1
          larinButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
        
        fipiButtonOutlet.layer.cornerRadius = 5
        fipiButtonOutlet.layer.shadowRadius = 8
        fipiButtonOutlet.layer.shadowOffset = .zero
        fipiButtonOutlet.layer.shadowOpacity = 1
        fipiButtonOutlet.layer.shadowColor = UIColor(red:73/255, green:171/255, blue:189/255, alpha:1.00).cgColor
    }
    
  override func viewWillAppear(_ animated: Bool) {


     }

}

