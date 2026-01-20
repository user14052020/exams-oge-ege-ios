//
//  CheckVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 11.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//


import Foundation
import UIKit
import SafariServices
import Alamofire
import SQLite
class StatisticsVC: UIViewController, UITableViewDelegate, UITableViewDataSource,SFSafariViewControllerDelegate {
    
    @IBOutlet weak var timeCounterLabelOutlet: UILabel!
    @IBOutlet weak var tasksRightCountLabelOutlet: UILabel!
    var numberOfPoints = 0
    var mark = 2
    var timeCounter = 0
    var rightAnswerCount = 0
    var examName = ""
    var currentVideoLink = ""
    let tblSubjects = Table("subjects")
    let tblTasks = Table("tasks")
    let dbId = Expression<Int>("id")
    let dbSubjectId = Expression<Int>("subject_id")
    let dbExamName = Expression<String>("exam_name")
    let dbPriority = Expression<Int>("priority")
    let dbSubjectType = Expression<String>("subject_type")
    let dbName = Expression<String>("name")
    
    let dbBody = Expression<Data>("body")
    let dbAnswerBody = Expression<Data?>("answer_body")
    let dbComment = Expression<Data?>("comment")
    let dbVideoLink = Expression<String>("video_link")
    let dbAnswer = Expression<String>("answer")
    let dbAnswerType = Expression<String>("answer_type")
    var db: Connection?
    var answersArray = [answerStruct]()
    
    override func viewWillAppear(_ animated: Bool) {
        print(examName)
        print(numberOfPoints)
        if examName == "oge"{
            if numberOfPoints <= 7{
                mark = 2
            }
            if numberOfPoints >= 8 && numberOfPoints <= 14 {
                mark = 3
            }
            
            if numberOfPoints >= 15 && numberOfPoints <= 21 {
                mark = 4
            }
            
            if numberOfPoints >= 22 && numberOfPoints <= 33 {
                mark = 5
            }
        }else if examName == "egebase"{
            if numberOfPoints <= 6{
                mark = 2
            }
            if numberOfPoints >= 7 && numberOfPoints <= 11 {
                mark = 3
            }
            
            if numberOfPoints >= 12 && numberOfPoints <= 16 {
                mark = 4
            }
            
            if numberOfPoints >= 17 && numberOfPoints <= 20 {
                mark = 5
            }
        }

        
        tasksRightCountLabelOutlet.text = "оценка: \(mark) (\(rightAnswerCount) зад.)"
        
        timeCounterLabelOutlet.text = "\(timeCounter) мин"
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return answersArray.count
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if DataStoreManager().wasPurchased {
        let indexpath = answersArray[indexPath.row]
         currentVideoLink = indexpath.videoLink
   
            self.performSegue(withIdentifier: "segueFromStatisticsToVideo", sender: self)
            
            
        }else{
            self.performSegue(withIdentifier: "segueFromStatisticsToSubscription", sender: self)
        }
        
        
    }
    
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {

        if segue.identifier == "segueFromStatisticsToVideo"{
            let vc = segue.destination as! VideoVC
            vc.videoLink  = currentVideoLink
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "statisticsCell", for: indexPath) as! StatisticsTableViewCell
        let item = answersArray[indexPath.row]
        //        print(item)
        cell.taskNumberLabelOutlet.text = "ЗАДАНИЕ \(item.taskNumber)"
        if item.answerType == "self_test" || item.answerType == "boolean" {
            cell.taskRightAnswerLabelOutlet.text = ""
            cell.taskUserAnswerLabelOutlet.text = ""
        }else{
            cell.taskRightAnswerLabelOutlet.text = "Правильный ответ: \(item.rightAnswer)"
            cell.taskUserAnswerLabelOutlet.text = "Ваш ответ: \(item.userAnswer)"
        }
        


        if  item.isRigthAnswer{
            
            cell.taskAnswerStatusOutlet.text = "ВЕРНО"
            cell.taskHeadBackgroundLabelOutlet.backgroundColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00)
            cell.taskAnswerStatusOutlet.backgroundColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00)
            cell.taskAnswerStatusImageOutlet.image = UIImage(named:"green_checkmark")
        }else{
            cell.taskAnswerStatusOutlet.text = "НЕВЕРНО"
            cell.taskAnswerStatusImageOutlet.image = UIImage(named:"red_checkmark")
            cell.taskAnswerStatusOutlet.backgroundColor = .red
            cell.taskHeadBackgroundLabelOutlet.backgroundColor = .red
        }
        
        if let decodedAnswerBodyImage:UIImage = UIImage(data: item.answerBody as Data){
            cell.answerBodyImageView.isHidden = false
            cell.answerBodyImageView.image = decodedAnswerBodyImage
            
        }else{
            cell.answerBodyImageView.isHidden = true
        }
        
        return cell
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
//        let vc = SubjectsVC as UIViewController
        
    }
    override func viewDidLoad() {
         super.viewDidLoad()
         self.navigationItem.hidesBackButton = true
        let newBackButton = UIBarButtonItem(title: "Назад", style: UIBarButtonItem.Style.plain, target: self, action: #selector(StatisticsVC.back(sender:)))
         self.navigationItem.leftBarButtonItem = newBackButton
     }

    @objc func back(sender: UIBarButtonItem) {
               let controllers = self.navigationController?.viewControllers
          for vc in controllers! {
            if vc is SubjectsVC {
              _ = self.navigationController?.popToViewController(vc as! SubjectsVC, animated: true)
            }
         }
     }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 159
    }
}

