//
//  SubjectsVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 29.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import SQLite
class SubjectsVC: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var subjectsTableView: UITableView!
    var examName = ""
    var subjectType = ""
    var subjectId = 0
    var optionNumber = 0
    let tblSubjects = Table("subjects")
    let tblTasks = Table("tasks")
    let tblTasksStatistics = Table("tasks_statistics")
    let dbId = Expression<Int>("id")

    let dbSubjectId = Expression<Int>("subject_id")
    let dbExamName = Expression<String>("exam_name")
    let dbPriority = Expression<Int>("priority")
    let dbOptionNumber = Expression<Int>("option_number")
    let dbTasksCount = Expression<Int>("tasks_count")
    let dbRigthAnswersCount = Expression<Int>("rigth_answers_count")
    let dbSubjectType = Expression<String>("subject_type")
    let dbName = Expression<String>("name")

    let dbBody = Expression<Data>("body")
    let dbComment = Expression<Data?>("comment")
    let dbAnswerBody = Expression<Data?>("answer_body")
    let dbVideoLink = Expression<String>("video_link")
    let dbAnswer = Expression<String>("answer")
    let dbAnswerType = Expression<String>("answer_type")
    var db: Connection?
    var subjectsArray = [subjectStruct]()
    var tasksStatisticsArray = [tasksStatisticsStruct]()
    
    override func viewDidLoad() {
          super.viewDidLoad()
            print("examName \(examName), subjectType \(subjectType)")
      }

      override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        subjectsArray.removeAll()
        if subjectType == ""{
            getSubjects()
        }else{
            getOptions()
            if !DataStoreManager().numberOfTasksInOptionsHasBeenUpdated{
                getTasksStatistics()
                DataStoreManager().numberOfTasksInOptionsHasBeenUpdated = true
            }
        }
        
      }


    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return subjectsArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "subjectCell", for: indexPath) as! SubjectsTableViewCell
        let item = subjectsArray[indexPath.row]
        cell.nameLabel.text = item.name

        if subjectType == ""{
            //            cell.tasksCountLabel.text = ""
            cell.tasksCountLabel.isHidden = true
        }else{
            
            cell.tasksCountLabel.text = getOptionStatistics(optionNumber: item.priority)
            
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let indexpath = subjectsArray[indexPath.row]
        if subjectType == ""{
            subjectId = indexpath.id
        }else{
            optionNumber = indexpath.priority
        }
        //        print("tableViewsubjectId\(subjectId)")
        performSegue(withIdentifier: "segueTasks", sender: self)

    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segueTasks" {
            let vc = segue.destination as! TasksVC
            vc.examName = examName
            vc.subjectType = subjectType
            vc.fromFavorites = false
            if subjectType == ""{
                vc.subjectId = subjectId
                vc.optionNumber = 0
            }else{
                vc.subjectId = 0
                vc.optionNumber = optionNumber
            }
        }
    }

    func getOptionStatistics(optionNumber: Int) -> String{
        var statisticsString = "0/0"
        do{
            let databaseFileName = "db.sqlite3"
            let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
            self.db = try! Connection(databaseFilePath)
            let query = tblTasksStatistics.filter(dbExamName == examName && dbSubjectType == subjectType && dbOptionNumber == optionNumber)
            let row = try self.db!.pluck(query)
            if row != nil{
               statisticsString = "\(row![dbRigthAnswersCount])/\( row![dbTasksCount])"
            }
            
        }catch{
            print("insertion failed: \(error)")
        }
        return statisticsString
    }


        func getTasksStatistics(){
            do{
                let databaseFileName = "db.sqlite3"
                let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
    //            print(databaseFilePath)
                self.db = try! Connection(databaseFilePath)
                for row in try db!.prepare(tblTasks) {
                    //выбираем сколько вариантов для каждого типа экзамена есть
                    let coincidence = self.tasksStatisticsArray.filter {
                        $0.examName == row[dbExamName] && $0.subjectType == row[dbSubjectType] && $0.optionNumber == row[dbOptionNumber]
                    }
                    if coincidence.count == 0 {
                        let tasksStatisticsItem = tasksStatisticsStruct(examName: row[dbExamName] , subjectType: row[dbSubjectType] , optionNumber: row[dbOptionNumber])
                        self.tasksStatisticsArray.append(tasksStatisticsItem)
                    }
                }
                for item in tasksStatisticsArray {
                    let query = tblTasks.filter(dbExamName == item.examName && dbOptionNumber == item.optionNumber && dbSubjectType == item.subjectType )
                    let tasksCount = try self.db!.scalar(query.count)
                    let rowid = try self.db!.run(self.tblTasksStatistics.insert(or: .replace,dbExamName <- item.examName, dbSubjectType <- item.subjectType, dbTasksCount <- tasksCount,dbRigthAnswersCount <- 0, dbOptionNumber <- item.optionNumber ))
                                                   print("tasksStatistics Row inserted successfully id: \(rowid)")
                    
                }

            }catch{
                print("insertion failed: \(error)")
            }
        }
    
    func getOptions() {
        let databaseFileName = "db.sqlite3"
        let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
      
        self.db = try! Connection(databaseFilePath)
        do{
            let query = tblSubjects.filter(dbExamName == examName)
            if let subject = try db!.pluck(query) {
                let queryTasks = tblTasks.filter(dbSubjectId == subject[dbId]  && dbSubjectType == subjectType)
                let countOptions = try self.db!.scalar(queryTasks.count)
                var a = 0
                while a < countOptions {
                    let item = subjectStruct(id: a, priority: a + 1,  name: "Вариант \(a + 1)")
                    subjectsArray.append(item)
                    a = a + 1
                }
            }
        }catch {
            print ("selection error: \(error)")
        }
        subjectsTableView.reloadData()
    }
      func getSubjects() {
          subjectsArray.removeAll()
          let databaseFileName = "db.sqlite3"
          let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
          self.db = try! Connection(databaseFilePath)
              do{
                let query = tblSubjects.filter(dbExamName == examName).order(dbPriority)
                  for row in try db!.prepare(query) {
                            let item = subjectStruct(id: row[dbId], priority: row[dbPriority],  name: row[dbName])
                        subjectsArray.append(item)
                  }
              }
              catch {
                  print ("selection error: \(error)")
              }

        subjectsTableView.reloadData()
    }
}
struct subjectStruct {
    let id: Int
    let priority: Int
    let name: String
    
}
struct tasksStatisticsStruct{
    let examName: String
    let subjectType: String
    let optionNumber: Int
}
