//
//  LoadingVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 29.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//


//

import Foundation
import UIKit
import Alamofire
import SQLite



class LoadingVC: UIViewController {
    
    //DB Info
    @IBOutlet weak var progressViewPercentageLabelOutlet: UILabel!
    @IBOutlet weak var progressViewOutlet: UIProgressView!
    var db: Connection?
    var currentVersionOnServer = 0
    let tblFolders = Table("folders")
    let tblSubfolders = Table("subfolders")
    let tblSubjects = Table("subjects")
    let tblFavorites = Table("favorites")
    let tblTasks = Table("tasks")
    let tblTasksStatistics = Table("tasks_statistics")
    let tblTasksWithErrors = Table("tasks_with_errors")
    
    let dbId = Expression<Int>("id")
    let dbFolderId = Expression<Int>("folder_id")
    let dbSubjectId = Expression<Int>("subject_id")
    let dbParentId = Expression<Int>("parent_id")
    let dbPriority = Expression<Int>("priority")
    let dbSubjectPriority = Expression<Int>("subject_priority")
    let dbOptionNumber = Expression<Int>("option_number")
    let dbTasksCount = Expression<Int>("tasks_count")
    let dbRigthAnswersCount = Expression<Int>("rigth_answers_count")
    
    let dbInFolder = Expression<Int>("in_folder")
    let dbName = Expression<String>("name")
    let dbWithoutSubfolders = Expression<Int>("without_subfolders")
    let dbBody = Expression<Data>("body")
    let dbAnswerBody = Expression<Data?>("answer_body")
    let dbComment = Expression<Data?>("comment")
    let dbVideoLink = Expression<String>("video_link")
    let dbAnswer = Expression<String?>("answer")
    let dbUserAnswer = Expression<String?>("user_answer")
    let dbAnswerType = Expression<String>("answer_type")
    
    let dbAnswerOptionA = Expression<String?>("answer_option_a")
    let dbAnswerOptionB = Expression<String?>("answer_option_b")
    let dbAnswerOptionC = Expression<String?>("answer_option_c")
    let dbAnswerOptionD = Expression<String?>("answer_option_d")
    let dbUserAnswerOptionA = Expression<String?>("user_answer_option_a")
    let dbUserAnswerOptionB = Expression<String?>("user_answer_option_b")
    let dbUserAnswerOptionC = Expression<String?>("user_answer_option_c")
    let dbUserAnswerOptionD = Expression<String?>("user_answer_option_d")
    let dbAnswerOptionType = Expression<String?>("answer_option_type")
    
    let dbExamName = Expression<String>("exam_name")
    let dbSubjectType = Expression<String>("subject_type")
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        progressViewOutlet.layer.cornerRadius = 15
        progressViewOutlet.clipsToBounds = true
        
        // Hide the navigation bar on the this view controller
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        UIApplication.shared.isIdleTimerDisabled = false
        // Show the navigation bar on other view controllers
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        UIApplication.shared.isIdleTimerDisabled = true
        if currentVersionOnServer != DataStoreManager().currentVersion {
            print("currentVersionOnServer != currentVersionLocal")
            dbCleanLocalBase()
            dbSetup()
            var percentage = 0
            self.getTablesFromServer()
//            while self.progressViewOutlet.progress < 0.1{
                percentage = percentage + 10
                self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"
//            }
           


                DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {

                        percentage = percentage + 10
                        self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                        self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

                })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 6, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 8, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })

            DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 12, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 20, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 30, execute: {

                    percentage = percentage + 10
                    self.progressViewOutlet.progress = self.progressViewOutlet.progress + 0.1
                    self.progressViewPercentageLabelOutlet.text = "\(percentage) из 100%"

            })
            

            
        }else{
            dismiss(animated: true)
        }
    }
    

    
    func dbCleanLocalBase(){
        let databaseFileName = "db.sqlite3"
        let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
        //        print(databaseFilePath)
        db = try! Connection(databaseFilePath)
        do {
            try db!.run(tblSubjects.drop())
            
        }catch{
            print(error)
        }
        do{
            try db!.run(tblTasks.drop())
        }catch{
            print(error)
        }
        do{
            try db!.run(tblFavorites.drop())
        }catch{
            print(error)
        }
        
        do{
            try db!.run(tblTasksWithErrors.drop())
        }catch{
            print(error)
        }
        do{
            try db!.run(tblTasksStatistics.drop())
        }catch{
            print(error)
        }
    }
    func dbSetup()
    {
        let databaseFileName = "db.sqlite3"
        let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
        //        print(databaseFilePath)
        db = try! Connection(databaseFilePath)
        
        try! db!.run(tblSubjects.create(ifNotExists: true) { t in
            t.column(dbId)
            t.column(dbPriority)
            t.column(dbName)
            t.column(dbExamName)
        })
        try! db!.run(tblTasksWithErrors.create(ifNotExists: true) { t in
            t.column(dbId)
            t.column(dbOptionNumber)
            t.column(dbSubjectId)
            t.column(dbSubjectPriority)
            t.column(dbExamName)
            t.column(dbSubjectType)

            t.column(dbBody)
            t.column(dbComment)
            t.column(dbAnswer)
            t.column(dbAnswerBody)
            t.column(dbAnswerType)
            t.column(dbVideoLink)
            t.column(dbAnswerOptionA)
            t.column(dbAnswerOptionB)
            t.column(dbAnswerOptionC)
            t.column(dbAnswerOptionD)
            t.column(dbAnswerOptionType)
            
        })
        try! db!.run(tblTasks.create(ifNotExists: true) { t in
            t.column(dbId)
            t.column(dbOptionNumber)
            t.column(dbSubjectId)
            t.column(dbSubjectPriority)
            t.column(dbExamName)
            t.column(dbSubjectType)
            t.column(dbBody)
            t.column(dbComment)
            t.column(dbAnswer)
            t.column(dbAnswerBody)
            t.column(dbUserAnswer)
            t.column(dbAnswerType)
            t.column(dbVideoLink)
            t.column(dbAnswerOptionA)
            t.column(dbAnswerOptionB)
            t.column(dbAnswerOptionC)
            t.column(dbAnswerOptionD)
            t.column(dbAnswerOptionType)
            t.column(dbUserAnswerOptionA)
            t.column(dbUserAnswerOptionB)
            t.column(dbUserAnswerOptionC)
            t.column(dbUserAnswerOptionD)
            
        })
        try! db!.run(tblFavorites.create(ifNotExists: true) { t in
            t.column(dbId)
            t.column(dbExamName)
            
        })
        try! db!.run(tblTasksStatistics.create(ifNotExists: true) { t in
            t.column(dbExamName)
            t.column(dbSubjectType)
            t.column(dbOptionNumber)
            t.column(dbTasksCount)
            t.column(dbRigthAnswersCount)
        })
    }
    
    
    private func getTablesFromServer(){
        let urlString = "https://ogeapp.ru/admin/api/get-table.php?name=subjects&key=PoKznZwCStqCgyU7S8hUFkUPxJt6iXEloH8sNG9s"
        //        print(urlString)
        var request = URLRequest(url: NSURL.init(string: urlString)! as URL)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        Alamofire.request(request).responseJSON { response in
            if response.result.isSuccess {
                if let arrayOfSubjects = response.result.value as? [[String:AnyObject]] {
                    let databaseFileName = "db.sqlite3"
                    let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
                    self.db = try! Connection(databaseFilePath)
                    for itm in arrayOfSubjects {
                        do {
                            let rowid = try self.db!.run(self.tblSubjects.insert(or: .replace, self.dbId <- itm["id"] as! Int, self.dbName <- itm["name"] as! String, self.dbExamName <- itm["exam_name"] as! String, self.dbPriority <- itm["priority"] as! Int))
                            print("subjects Row inserted successfully id: \(rowid)")
                        }
                        catch {
                            print("insertion failed: \(error)")
                        }
                    }
                    do {
                        let countSubjects = try self.db!.scalar(self.tblSubjects.count)
                        if countSubjects == arrayOfSubjects.count {
                            print("all subjects was uploaded")
                            let urlString = "https://ogeapp.ru/admin/api/get-table.php?name=tasks&key=PoKznZwCStqCgyU7S8hUFkUPxJt6iXEloH8sNG9s"
                            var request = URLRequest(url: NSURL.init(string: urlString)! as URL)
                            request.httpMethod = "GET"
                            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                            request.timeoutInterval = 30
                            Alamofire.request(request).responseJSON { response in
                                if response.result.isSuccess {
                                    if let arrayOfTasks = response.result.value as? [[String:AnyObject]] {
                                        for itm in arrayOfTasks {
                                            do {
                                                let dataBody : Data = Data(base64Encoded: itm["body"] as! String, options: .ignoreUnknownCharacters)!
                                                var dataComment = Data()
                                                var answerBody = Data()
                                                if itm["comment"] != nil {
                                                    dataComment = Data(base64Encoded: itm["comment"] as! String, options: .ignoreUnknownCharacters)!
                                                }
//                                                let value = self.checkDataForValue(data: itm["answer_body"])
//                                                print(value)
                                                if itm["answer_body"] != nil{
                                                    answerBody = Data(base64Encoded: itm["answer_body"] as! String, options: .ignoreUnknownCharacters)!
                                                }
                                                let rowid = try self.db!.run(self.tblTasks.insert(or: .replace, self.dbId <- itm["id"] as! Int, self.dbVideoLink <- itm["video_link"] as! String, self.dbSubjectId <- itm["subject_id"] as! Int, self.dbSubjectPriority <- itm["subject_priority"] as! Int, self.dbAnswer <- itm["answer"] as? String, self.dbAnswerBody <- answerBody, self.dbAnswerType <- itm["answer_type"] as! String, self.dbBody <- dataBody, self.dbComment <- dataComment , self.dbOptionNumber <- itm["option_number"] as! Int,self.dbSubjectType <- itm["subject_type"] as! String,self.dbExamName <- itm["exam_name"] as! String, self.dbAnswerOptionA <- itm["answer_option_a"] as? String,self.dbAnswerOptionB <- itm["answer_option_b"] as? String, self.dbAnswerOptionC <- itm["answer_option_c"] as? String, self.dbAnswerOptionD <- itm["answer_option_d"] as? String, self.dbAnswerOptionType <- itm["answer_option_type"] as? String))
                                                print("tasks Row inserted successfully id: \(rowid)")
                                            }catch {
                                                print("insertion failed: \(error)")
                                                self.showAlert()
                                            }
                                        }
                                        do {
                                            let countTasks = try self.db!.scalar(self.tblTasks.count)
                                            if arrayOfTasks.count == countTasks {
                                                print("all tasks was uploaded")
                                                DataStoreManager().currentVersion = self.currentVersionOnServer
                                                self.navigationController?.popToRootViewController(animated: true)
                                            }else{
                                                self.showAlert()
                                            }
                                        }catch {
                                            print("insertion failed: \(error)")
                                            self.showAlert()
                                        }
                                    }
                                }
                            }
                        }else{
                            self.showAlert()
                        }
                    }
                    catch {
                        print("insertion failed: \(error)")
                        self.showAlert()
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
        let alert = UIAlertController(title: "Ошибка", message: "Не удалось загрузить все задачи. Пожалуйста проверьте соединение с интернетом и перезагрузите приложение", preferredStyle: .alert)
                                   alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                                   self.present(alert, animated: true)
    }
    
    private func checkDataForValue(data: Any?) -> String {
        switch data {
        case .none, .some(is NSNull):       return "-"
        case .some(let value as String):    return value == "<null>" ? "-" : value
        case .some(let value):              return "\(value)"
        }
    }
}
