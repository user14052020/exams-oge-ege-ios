//
//  TasksVC.swift
//  ogeapp
//
//  Created by Vadim Maharram on 30.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
import SafariServices
import Alamofire
import SQLite

class TasksVC: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UITextFieldDelegate, UIGestureRecognizerDelegate, PopUpProtocol {
    
    @IBOutlet weak var tasksCollectionViewBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var buttonsViewBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var canProofItLabelOutlet: UILabel!
    @IBOutlet weak var canProofItSwitchBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var canProofItSwitchOutlet: UISwitch!
    @IBOutlet weak var answerOptionBTextBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionCTextBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionDTextBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionATextBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionCLabelBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionALabelBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionBLabelBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionDLabelBottomConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var answerOptionDTextOutlet: UITextField!
    @IBOutlet weak var answerOptionCTextOutlet: UITextField!
    @IBOutlet weak var answerOptionBTextOutlet: UITextField!
    @IBOutlet weak var answerOptionATextOutlet: UITextField!
    @IBOutlet weak var answerOptionDLabelOutlet: UILabel!
    @IBOutlet weak var answerOptionCLabelOutlet: UILabel!
    @IBOutlet weak var answerOptionBLabelOutlet: UILabel!
    @IBOutlet weak var answerOptionALabelOutlet: UILabel!
    @IBOutlet weak var videoButtonCenterXConstraintsOutlet: NSLayoutConstraint!
    @IBOutlet weak var videoButtonWidthConstraintsOutlet: NSLayoutConstraint!
    @IBOutlet weak var checkTasksButtonOutlet: UIButton!
    @IBOutlet weak var getAnswerButtonOutlet: UIButton!
    @IBOutlet weak var videoInstructionButtonOutlet: UIButton!
    @IBOutlet weak var enterAnswerTextFieldOutlet: UITextField!
    @IBOutlet weak var tasksPageControl: UIPageControl!
    @IBOutlet weak var tasksCollectionView: UICollectionView!
    var numberOfPoints = 0
    var keyboardSizeHeight = 0
    let startDate = Date()
    var fromFavorites = false
    var fromErrors = false
    var currentTask = taskStruct(id: 0, optionNumber: 0, subjectId: 0, subjectPriority: 0, body: Data(), comment: Data(), answerBody: Data(), answer: "", answerType: "", answerOptionA: "", answerOptionB: "", answerOptionC: "", answerOptionD: "", answerOptionType: "", subjectType: "", videoLink: "")
    var tasksArray = [taskStruct]()
    var answersArray = [answerStruct]()
    var rightAnswerCount = 0
    var subjectId = 0
    var optionNumber = 0
    var examName = ""
    var subjectType = ""
    var contentOffset: CGFloat = 0
    let tblSubjects = Table("subjects")
    let tblTasks = Table("tasks")
    let tblFavorites = Table("favorites")
    let dbPriority = Expression<Int>("priority")
    let tblTasksStatistics = Table("tasks_statistics")
    let tblTasksWithErrors = Table("tasks_with_errors")
    
    let dbId = Expression<Int>("id")
    let dbSubjectId = Expression<Int>("subject_id")
    let dbSubjectPriority = Expression<Int>("subject_priority")
    let dbExamName = Expression<String>("exam_name")
    let dbOptionNumber = Expression<Int>("option_number")
    let dbSubjectType = Expression<String>("subject_type")
    let dbName = Expression<String>("name")
    let dbRigthAnswersCount = Expression<Int>("rigth_answers_count")
    
    let dbBody = Expression<Data>("body")
    let dbComment = Expression<Data?>("comment")
    let dbAnswerBody = Expression<Data?>("answer_body")
    let dbVideoLink = Expression<String>("video_link")
    let dbAnswer = Expression<String?>("answer")
    let dbUserAnswer = Expression<String?>("user_answer")
    let dbAnswerType = Expression<String>("answer_type")
    
    let dbAnswerOptionA = Expression<String?>("answer_option_a")
    let dbAnswerOptionB = Expression<String?>("answer_option_b")
    let dbAnswerOptionC = Expression<String?>("answer_option_c")
    let dbAnswerOptionD = Expression<String?>("answer_option_d")
    let dbAnswerOptionType = Expression<String?>("answer_option_type")
    
    let dbUserAnswerOptionA = Expression<String?>("user_answer_option_a")
    let dbUserAnswerOptionB = Expression<String?>("user_answer_option_b")
    let dbUserAnswerOptionC = Expression<String?>("user_answer_option_c")
    let dbUserAnswerOptionD = Expression<String?>("user_answer_option_d")
    var db: Connection?
    @IBAction func videoInstructionTap(_ sender: Any) {
        print("wasPurchased \(DataStoreManager().wasPurchased)")
        if DataStoreManager().wasPurchased {

                self.performSegue(withIdentifier: "segueFromTasksToVideo", sender: self)
                
            
        }else{

                self.performSegue(withIdentifier: "segueFromTasksToSubscription", sender: self)
                
            
        }
    }
    @IBAction func canProofItTap(_ sender: Any) {
        if canProofItSwitchOutlet.isOn{
            enterAnswerTextFieldOutlet.text = "true"
            canProofItLabelOutlet.textColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00)
        }else{
            enterAnswerTextFieldOutlet.text = ""
            canProofItLabelOutlet.textColor = .gray
        }
    }
    @IBAction func getAnswerTap(_ sender: Any) {
        if currentTask.answerType == "self_test"{
            var hideRigthAnswerButton = false
            if fromFavorites || fromErrors || subjectId != 0 {
                hideRigthAnswerButton = true
            }
            SelfTestActionVC.showPopup(parentVC: self, answerBody: currentTask.answerBody, hideRigthAnswerButton: hideRigthAnswerButton)
        }else{
            var answer = currentTask.answer
            if currentTask.answerType == "options"{
                var optionA = "A"
                var optionB = "B"
                var optionC = "C"
                var optionD = "D"
                if currentTask.answerOptionType == "ru"{
                    optionA = "А"
                    optionB = "Б"
                    optionC = "В"
                    optionD = "Г"
                }
                answer = "\(optionA): \(currentTask.answerOptionA); \(optionB): \(currentTask.answerOptionB); \(optionC): \(currentTask.answerOptionC); \(optionD): \(currentTask.answerOptionD)"
            }
            let alert = UIAlertController(title: "Правильный ответ", message: "\(answer)", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            self.present(alert, animated: true)
        }
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segueStatistics" {
            let endDate = Date()
            let diffSeconds = Int(endDate.timeIntervalSince1970 - startDate.timeIntervalSince1970)
            let minutes = diffSeconds / 60
            
            saveTaskAnswer(id: currentTask.id)
            getAnswers()
            let vc = segue.destination as! StatisticsVC
            vc.examName = examName
            vc.numberOfPoints  = numberOfPoints
            vc.rightAnswerCount  = rightAnswerCount
            vc.answersArray = answersArray
            vc.timeCounter = minutes
        }
        if segue.identifier == "segueFromTasksToVideo"{
            let vc = segue.destination as! VideoVC
            vc.videoLink  = currentTask.videoLink

        }
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        applyOutletStyles()
        setupCollectionViewPage()
        setupNavBar()
        print("currentTask\(currentTask)")
        NotificationCenter.default.addObserver(self, selector: #selector(TasksVC.keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        leftSwipeAction()

    }
    
    
    
    func handleActionForTaskTypeSelfTest(action: Bool) {
        //opening a link to the app store if the user clickes on the go to app store button
        if (action) {
            enterAnswerTextFieldOutlet.text = "true"
            saveTaskAnswer(id: currentTask.id)
        }else{
            enterAnswerTextFieldOutlet.text = ""
            saveTaskAnswer(id: currentTask.id)
        }
    }
    
    
    
    @objc func keyboardWillShow(notification: NSNotification) {
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else {
            // if keyboard size is not available for some reason, dont do anything
            return
        }
        // move the root view up by the distance of keyboard height
//                self.view.frame.origin.y = 0 - keyboardSize.height
        keyboardSizeHeight = Int(keyboardSize.height)
        buttonsViewBottomConstraintOutlet.constant = CGFloat(10 + keyboardSize.height)
//        tasksCollectionViewBottomConstraintOutlet.constant = CGFloat(tasksCollectionViewBottomConstraintOutlet.constant + keyboardSize.height)
        
        
    }
    
    @objc func closeButtonAction(){
//                self.view.frame.origin.y = 0
        buttonsViewBottomConstraintOutlet.constant = 10
//        tasksCollectionViewBottomConstraintOutlet.constant = 0
        self.view.endEditing(true)
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        closeButtonAction()
        
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        closeButtonAction()
        
        
        return false
    }
    
    func setupTextFieldsToolbar(){
        let toolbar = UIToolbar(frame: CGRect(origin: .zero, size: .init(width: view.frame.size.width, height: 30)))
        toolbar.backgroundColor = .gray
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        let closeButton = UIBarButtonItem(title:"close", style: .done, target: self, action: #selector(closeButtonAction))
        toolbar.setItems([flexSpace, closeButton], animated: false)
        enterAnswerTextFieldOutlet.inputAccessoryView = toolbar
        answerOptionDTextOutlet.inputAccessoryView = toolbar
        answerOptionCTextOutlet.inputAccessoryView = toolbar
        answerOptionBTextOutlet.inputAccessoryView = toolbar
        answerOptionATextOutlet.inputAccessoryView = toolbar
    }
    
    
    override func viewWillAppear(_ animated: Bool) {

    }
    func applyOutletStyles(){
        canProofItSwitchOutlet.onTintColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00)
        checkTasksButtonOutlet.isHidden = true
        videoButtonWidthConstraintsOutlet.constant = 270
        videoButtonCenterXConstraintsOutlet.constant = 0
        answerOptionATextBottomConstraintOutlet.constant = -10
        answerOptionBTextBottomConstraintOutlet.constant = -10
        answerOptionCTextBottomConstraintOutlet.constant = -10
        answerOptionDTextBottomConstraintOutlet.constant = -10
        answerOptionALabelBottomConstraintOutlet.constant = -10
        answerOptionBLabelBottomConstraintOutlet.constant = -10
        answerOptionCLabelBottomConstraintOutlet.constant = -10
        answerOptionDLabelBottomConstraintOutlet.constant = -10
        canProofItSwitchBottomConstraintOutlet.constant = -10
        checkTasksButtonOutlet.layer.borderWidth = 1
        checkTasksButtonOutlet.layer.borderColor = UIColor(red:66/255, green:171/255, blue:191/255, alpha:1.00).cgColor
        checkTasksButtonOutlet.layer.cornerRadius = 5
        getAnswerButtonOutlet.layer.cornerRadius = 5
        videoInstructionButtonOutlet.layer.cornerRadius = 5
        
        if subjectId != 0 || fromFavorites || fromErrors {
            enterAnswerTextFieldOutlet.isHidden = true
        }else{
            setupTextFieldsToolbar()
            getAnswerButtonOutlet.isHidden = true
        }
        canProofItSwitchOutlet.isHidden = true
        canProofItLabelOutlet.isHidden = true
        
        answerOptionDTextOutlet.isHidden = true
        answerOptionCTextOutlet.isHidden = true
        answerOptionBTextOutlet.isHidden = true
        answerOptionATextOutlet.isHidden = true
        answerOptionDLabelOutlet.isHidden = true
        answerOptionCLabelOutlet.isHidden = true
        answerOptionBLabelOutlet.isHidden = true
        answerOptionALabelOutlet.isHidden = true
        
        canProofItLabelOutlet.textColor = .gray
        
        
        tasksPageControl.frame.origin.y = 80
    }
    //  start   Detect swiping in UICollectionView
    func leftSwipeAction(){
        let leftGR = UISwipeGestureRecognizer(target: self, action: #selector(self.swipeHandler_Left(gestureRecognizer:)))
        leftGR.numberOfTouchesRequired = 1
        leftGR.direction = .left
        leftGR.delegate = self
        self.view.addGestureRecognizer(leftGR)
    }
    
    @objc func swipeHandler_Left(gestureRecognizer : UISwipeGestureRecognizer!) {
        if gestureRecognizer.state == .ended {
            if subjectId == 0{
                let prevTask = currentTask
                saveTaskAnswer(id: prevTask.id)
            }
        }
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    //   end  Detect swiping in UICollectionView
    func setupNavBar(){
        
        if tasksArray.count != 0 {
            createFavoritesButton()

            if tasksPageControl.currentPage == 0{
                self.title = "Задание 1/\(tasksArray.count)"
            }
            
            
        }
        
        let nav = self.navigationController?.navigationBar
        nav?.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.black]
        
        self.navigationItem.hidesBackButton = true
        let newBackButton = UIBarButtonItem(title: "Назад", style: UIBarButtonItem.Style.plain, target: self, action: #selector(TasksVC.back(sender:)))
        self.navigationItem.leftBarButtonItem = newBackButton
    }
    @objc func back(sender: UIBarButtonItem) {
        if subjectId == 0 && !fromErrors && !fromFavorites{
            let alert = UIAlertController(title: "Вы уверены, что хотите завершить экзамен?", message: "Несохраненные данные будут утеряны.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Завершить", style: .default, handler: { action in
                self.navigationController?.popViewController(animated: true)
                
            }))
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel, handler: nil))
            
            self.present(alert, animated: true)
        }else{
            self.navigationController?.popViewController(animated: true)
            
        }
    }
    
    func setupCollectionViewPage(){
        getTasks()
        tasksCollectionView.reloadData()
        tasksPageControl.numberOfPages = tasksArray.count
        if tasksArray.count != 0 {
            if tasksPageControl.currentPage == 0{
                currentTask = tasksArray.first!
            }
        }else{
            self.title = ""
            self.navigationItem.rightBarButtonItems?.removeAll()
            checkTasksButtonOutlet.isHidden = true
            getAnswerButtonOutlet.isHidden = true
            videoInstructionButtonOutlet.isHidden = true
            enterAnswerTextFieldOutlet.isHidden = true
            canProofItSwitchOutlet.isHidden = true
            answerOptionDTextOutlet.isHidden = true
            answerOptionCTextOutlet.isHidden = true
            answerOptionBTextOutlet.isHidden = true
            answerOptionATextOutlet.isHidden = true
        }
    }
    
    @objc func insertToFavorites() {
        let databaseFileName = "db.sqlite3"
        let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
        self.db = try! Connection(databaseFilePath)
        do {
            let rowid = try self.db!.run(self.tblFavorites.insert(or: .replace, self.dbId <- currentTask.id, self.dbExamName <- examName ))
            print("task Row inserted successfully id: \(rowid)")
            
            
            
            self.navigationItem.rightBarButtonItem = self.returnFavButton(favSelect: true)
            
            
        } catch  {
            print("insertion failed: \(error)")
        }
    }
    
    
    @objc func removeFromFavorites() {
        let databaseFileName = "db.sqlite3"
        let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
        self.db = try! Connection(databaseFilePath)
        do {
            let task = tblFavorites.filter(dbId == currentTask.id)
            let rowid = try self.db!.run(task.delete())
            
            print("task Row was deleted successfully id: \(rowid)")
            
            self.navigationItem.rightBarButtonItem = self.returnFavButton(favSelect: false)
        } catch  {
            print("insertion failed: \(error)")
        }
        if fromFavorites{
            setupCollectionViewPage()
        }
    }
    func returnFavButton(favSelect: Bool) ->UIBarButtonItem {
        
        let button = UIButton(type: UIButton.ButtonType.custom)
        button.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        if favSelect{
            button.setImage(UIImage(named: "favSelect"), for: .normal)
            button.addTarget(self, action:#selector(removeFromFavorites), for: .primaryActionTriggered)
            
        }else{
            button.setImage(UIImage(named: "favDeselect"), for: .normal)
            button.addTarget(self, action:#selector(insertToFavorites), for: .primaryActionTriggered)
        }
        let barButton = UIBarButtonItem(customView: button)
        return barButton
    }
    func createFavoritesButton(){
        do{
            let databaseFileName = "db.sqlite3"
            let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
            self.db = try! Connection(databaseFilePath)
            let query = tblFavorites.filter(dbId == currentTask.id)
            let count = try self.db!.scalar(query.count)
            if count != 0 {
                self.navigationItem.rightBarButtonItem = self.returnFavButton(favSelect: true)
            }else{
                self.navigationItem.rightBarButtonItem = self.returnFavButton(favSelect: false)
            }
            
        } catch  {
            print("insertion failed: \(error)")
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return tasksArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "taskCell", for: indexPath) as! TasksCollectionViewCell
        cell.taskCommentImageView.isHidden = true
        cell.taskCommentScrollView.isHidden = true
        cell.taskBodyImageView.isHidden = false
        cell.taskBodyScrollView.isHidden = false
        cell.ShowCommentButtonTopConstraintOutlet.constant = 10
        
        let item = tasksArray[indexPath.row]
        if let decodedImage:UIImage = UIImage(data: item.body as Data) {
            let size = CGSize(
                width: cell.taskBodyScrollView.frame.size.width,
                height: decodedImage.size.height)
            print("decodedImage \(decodedImage.size) taskBodyScrollView \(cell.taskBodyScrollView.frame.size)")
            cell.taskBodyScrollView.contentSize = size
            cell.taskBodyImageView.image = decodedImage
            cell.TaskBodyImageViewHeightConstraintOutlet.constant = decodedImage.size.height
            
            if decodedImage.size.height > 300 {
                cell.taskBodyScrollView.contentInset = UIEdgeInsets(top: 70, left: 0, bottom: 0, right: 0)
                cell.taskBodyScrollView.setContentOffset(CGPoint(x: 0, y: -70), animated: true)
            }else{
                cell.taskBodyScrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
                cell.taskBodyScrollView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
            }
            
            if  decodedImage.size.height > tasksCollectionView.frame.size.height - cell.showCommentButtonOutlet.frame.size.height - 50 {
                cell.TaskBodyScrollViewHeightConstraintOutlet.constant = tasksCollectionView.frame.size.height - cell.showCommentButtonOutlet.frame.size.height - 50
            }else{

                cell.TaskBodyScrollViewHeightConstraintOutlet.constant = decodedImage.size.height
            }
            
            
        }
        else{
            cell.taskBodyImageView.image = UIImage(named: "xmark")
            
        }
        
        if let decodedCommentImage:UIImage = UIImage(data: item.comment as Data){
            cell.showCommentButtonOutlet.isHidden = false
            let sizeComment = CGSize(width: cell.taskCommentScrollView.frame.size.width,
                                     height: decodedCommentImage.size.height)
            
            
            cell.taskCommentScrollView.contentSize = sizeComment
            if decodedCommentImage.size.height > 300{
                cell.taskCommentScrollView.contentInset = UIEdgeInsets(top: 70, left: 0, bottom: 0, right: 0)
                cell.taskCommentScrollView.setContentOffset(CGPoint(x: 0, y: -70), animated: true)
            }
            print("decodedCommentImage \(decodedCommentImage.size) taskCommentScrollView \(cell.taskCommentScrollView.frame.size)")
            
            cell.taskCommentImageView.image = decodedCommentImage
            cell.showCommentButtonOutlet.setTitle("Показать", for: .normal)
            cell.TaskCommentImageViewHeightConstraintOutlet.constant = decodedCommentImage.size.height
            
            if  decodedCommentImage.size.height > tasksCollectionView.frame.size.height - cell.showCommentButtonOutlet.frame.size.height - 50 {
                cell.TaskCommentScrollViewHeightConstraintOutlet.constant = tasksCollectionView.frame.size.height - cell.showCommentButtonOutlet.frame.size.height - 50
            }else{
                
                cell.TaskCommentScrollViewHeightConstraintOutlet.constant = decodedCommentImage.size.height
            }
        }else{
            cell.showCommentButtonOutlet.isHidden = true
        }
  
        
        return cell
    }
    
    
    
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if collectionView == tasksCollectionView {
            if tasksPageControl.currentPage == indexPath.row {
                
                guard let visible = tasksCollectionView.visibleCells.first else { return }
                guard let index = tasksCollectionView.indexPath(for: visible)?.row else { return }
                
                closeButtonAction()
                if tasksArray.count != 0 {
                    videoButtonCenterXConstraintsOutlet.constant = 0
                    videoButtonWidthConstraintsOutlet.constant = 270
                    checkTasksButtonOutlet.isHidden = true
                    videoInstructionButtonOutlet.setTitle("ВИДЕОРЕШЕНИЕ", for: .normal)
                    if index + 1 == tasksArray.count && !fromFavorites && optionNumber != 0 && !fromErrors{
                        checkTasksButtonOutlet.isHidden = false
                        videoButtonCenterXConstraintsOutlet.constant = -70
                        videoButtonWidthConstraintsOutlet.constant = 130
                        videoInstructionButtonOutlet.setTitle("РЕШЕНИЕ", for: .normal)
                    }
                    tasksPageControl.currentPage = index
                    let currentPage = index + 1
                    if tasksArray.count >= currentPage{
                        self.title = "Задание \(index + 1)/\(tasksArray.count)"
                    }else{
                        self.title = "Задание \(index)/\(tasksArray.count)"
                    }
                    
                    if index < tasksArray.count - 1{
                        currentTask = tasksArray[index]
                    }else{
                        currentTask = tasksArray[tasksArray.count - 1]
                    }
                    canProofItSwitchOutlet.isOn = false
                    enterAnswerTextFieldOutlet.text = ""
                    answerOptionDTextOutlet.text = ""
                    answerOptionCTextOutlet.text = ""
                    answerOptionBTextOutlet.text = ""
                    answerOptionATextOutlet.text = ""
                    if currentTask.answerType == "options"{
                        answerOptionDTextOutlet.isHidden = false
                        answerOptionCTextOutlet.isHidden = false
                        answerOptionBTextOutlet.isHidden = false
                        answerOptionATextOutlet.isHidden = false
                        answerOptionALabelOutlet.isHidden = false
                        answerOptionBLabelOutlet.isHidden = false
                        answerOptionCLabelOutlet.isHidden = false
                        answerOptionDLabelOutlet.isHidden = false
                        enterAnswerTextFieldOutlet.isHidden = true
                        canProofItSwitchOutlet.isHidden = true
                        canProofItLabelOutlet.isHidden = true
                        if currentTask.answerOptionType == "en"{
                            answerOptionDLabelOutlet.text = "D"
                            answerOptionCLabelOutlet.text = "C"
                            answerOptionBLabelOutlet.text = "B"
                            answerOptionALabelOutlet.text = "A"
                        }
                        if currentTask.answerOptionType == "ru"{
                            answerOptionDLabelOutlet.text = "Г"
                            answerOptionCLabelOutlet.text = "В"
                            answerOptionBLabelOutlet.text = "Б"
                            answerOptionALabelOutlet.text = "А"
                        }
                    }
                    
                    if currentTask.answerType == "number" {
                        answerOptionDTextOutlet.isHidden = true
                        answerOptionCTextOutlet.isHidden = true
                        answerOptionBTextOutlet.isHidden = true
                        answerOptionATextOutlet.isHidden = true
                        answerOptionALabelOutlet.isHidden = true
                        answerOptionBLabelOutlet.isHidden = true
                        answerOptionCLabelOutlet.isHidden = true
                        answerOptionDLabelOutlet.isHidden = true
                        canProofItSwitchOutlet.isHidden = true
                        canProofItLabelOutlet.isHidden = true
                        enterAnswerTextFieldOutlet.isHidden = false
                        getAnswerButtonOutlet.isHidden = true
                        
                    }
                    
                    if currentTask.answerType == "boolean"{
                        answerOptionDTextOutlet.isHidden = true
                        answerOptionCTextOutlet.isHidden = true
                        answerOptionBTextOutlet.isHidden = true
                        answerOptionATextOutlet.isHidden = true
                        answerOptionALabelOutlet.isHidden = true
                        answerOptionBLabelOutlet.isHidden = true
                        answerOptionCLabelOutlet.isHidden = true
                        answerOptionDLabelOutlet.isHidden = true
                        canProofItSwitchOutlet.isHidden = false
                        canProofItLabelOutlet.isHidden = false
                        enterAnswerTextFieldOutlet.isHidden = true
                        getAnswerButtonOutlet.isHidden = true
                    }
                    if currentTask.answerType == "self_test"{
                        answerOptionDTextOutlet.isHidden = true
                        answerOptionCTextOutlet.isHidden = true
                        answerOptionBTextOutlet.isHidden = true
                        answerOptionATextOutlet.isHidden = true
                        answerOptionALabelOutlet.isHidden = true
                        answerOptionBLabelOutlet.isHidden = true
                        answerOptionCLabelOutlet.isHidden = true
                        answerOptionDLabelOutlet.isHidden = true
                        canProofItSwitchOutlet.isHidden = true
                        canProofItLabelOutlet.isHidden = true
                        enterAnswerTextFieldOutlet.isHidden = true
                        getAnswerButtonOutlet.isHidden = false
                        getAnswerButtonOutlet.setTitle("САМОПРОВЕРКА", for: .normal)
                    }
                    
                    if fromErrors || fromFavorites || subjectId != 0{
                        answerOptionDTextOutlet.isHidden = true
                        answerOptionCTextOutlet.isHidden = true
                        answerOptionBTextOutlet.isHidden = true
                        answerOptionATextOutlet.isHidden = true
                        answerOptionALabelOutlet.isHidden = true
                        answerOptionBLabelOutlet.isHidden = true
                        answerOptionCLabelOutlet.isHidden = true
                        answerOptionDLabelOutlet.isHidden = true
                        canProofItSwitchOutlet.isHidden = true
                        canProofItLabelOutlet.isHidden = true
                        enterAnswerTextFieldOutlet.isHidden = true
                        getAnswerButtonOutlet.isHidden = false
                        getAnswerButtonOutlet.setTitle("УЗНАТЬ ОТВЕТ", for: .normal)
                    }
                    print(currentTask)
                    createFavoritesButton()
                }
            }
            
        }
    }
    func saveTaskAnswer(id: Int){
        do{
            let databaseFileName = "db.sqlite3"
            let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
            self.db = try! Connection(databaseFilePath)
            let query = tblTasks.filter(dbId == id)
            
            let update = try db?.run(query.update(dbUserAnswer <- enterAnswerTextFieldOutlet.text!, dbUserAnswerOptionA <- answerOptionATextOutlet.text!, dbUserAnswerOptionB <- answerOptionBTextOutlet.text!, dbUserAnswerOptionC <- answerOptionCTextOutlet.text!, dbUserAnswerOptionD <- answerOptionDTextOutlet.text!))
            
            print("taskId\(id) answer was saved \(update!)")
        }catch {
            print ("selection error: \(error)")
        }
    }
    func getAnswers() {
        answersArray.removeAll()
        do{
            let databaseFileName = "db.sqlite3"
            let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
            self.db = try! Connection(databaseFilePath)
            //          start clearing the number of correct responses
            let queryStatistics = tblTasksStatistics.filter(dbExamName == examName && dbOptionNumber == optionNumber && dbSubjectType == subjectType)
            let update = try db?.run(queryStatistics.update(dbRigthAnswersCount <- 0 ))
            print("clearing the number of correct responses\(update!)")
            //           end clearing the number of correct responses
            
            let query = tblTasks.filter(dbExamName == examName && dbOptionNumber == optionNumber && dbSubjectType == subjectType).order(dbSubjectPriority)
            var isRigthAnswer = false
            
            for row in try db!.prepare(query) {
                isRigthAnswer = false
                var userAnswer = row[dbUserAnswer]
                var rightAnswer = row[dbAnswer]
                if row[dbAnswerType] == "number"{
                    if rightAnswer == userAnswer{
                        isRigthAnswer = true
                    }
                }else if row[dbAnswerType] == "boolean" || row[dbAnswerType] == "self_test" {
                    if row[dbUserAnswer] == "true"{
                        isRigthAnswer = true
                    }
                }else if row[dbAnswerType] == "several" && row[dbUserAnswer] != "" {
                    if row[dbAnswer] != row[dbUserAnswer] {
                        let answerString = row[dbAnswer]
                        let userString = row[dbUserAnswer]
                        

                        let rightAnswerWithoutSpace = answerString!.replacingOccurrences(of: " ", with: "")
                        let rightAnswerWithoutDots = rightAnswerWithoutSpace.replacingOccurrences(of: ";", with: "")
                        let userAnswerWithoutSpace = userString!.replacingOccurrences(of: " ", with: "")
                        let userAnswerWithoutDots = userAnswerWithoutSpace.replacingOccurrences(of: ";", with: "")
                        print("userAnswerWithoutDots \(userAnswerWithoutDots)")
                        print("rightAnswerWithoutDots \(rightAnswerWithoutDots)")
                        if userAnswerWithoutDots == rightAnswerWithoutDots{
                            print("userAnswerWithoutDots == rightAnswerWithoutDots")
                            isRigthAnswer = true
                            rightAnswer = row[dbUserAnswer]
                        }
                    }else{
                        isRigthAnswer = true
                        rightAnswer = row[dbUserAnswer]
                    }
                }else if (row[dbAnswerType] == "options") {
                    var optionA = "A"
                    var optionB = "B"
                    var optionC = "C"
                    var optionD = "D"
                    if row[dbAnswerOptionType] == "ru"{
                        optionA = "А"
                        optionB = "Б"
                        optionC = "В"
                        optionD = "Г"
                    }
                    rightAnswer = "\(optionA): \(row[dbAnswerOptionA] ?? ""); \(optionB): \(row[dbAnswerOptionB] ?? ""); \(optionC): \(row[dbAnswerOptionC] ?? ""); \(optionD): \(row[dbAnswerOptionD] ?? "")"
                    userAnswer = "\(optionA): \(row[dbUserAnswerOptionA] ?? ""); \(optionB): \(row[dbUserAnswerOptionB] ?? ""); \(optionC): \(row[dbUserAnswerOptionC] ?? ""); \(optionD): \(row[dbUserAnswerOptionD] ?? "")"
                    if row[dbUserAnswerOptionA] == row[dbAnswerOptionA] && row[dbUserAnswerOptionB] == row[dbAnswerOptionB] && row[dbUserAnswerOptionC] == row[dbAnswerOptionC] && row[dbUserAnswerOptionD] == row[dbAnswerOptionD]{
                        isRigthAnswer = true
                    }
                }else if row[dbAnswerType] == "one_of_several"{
                    let string = row[dbAnswer]
                    let rightAnswerWithoutSpaces = string!.replacingOccurrences(of: " ", with: "")
                    let answerArray = rightAnswerWithoutSpaces.components(separatedBy: ";")
                    if answerArray.contains(row[dbUserAnswer] ?? "") {
                        rightAnswer = row[dbUserAnswer]
                        isRigthAnswer = true
                    }
                }
                let taskNumber = answersArray.count + 1
                let item = answerStruct(taskNumber: taskNumber, userAnswer: userAnswer ?? "", rightAnswer: rightAnswer ?? "", videoLink: row[dbVideoLink], answerType: row[dbAnswerType], answerBody: row[dbAnswerBody] ?? Data(), isRigthAnswer: isRigthAnswer)
                answersArray.append(item)
                
                print("isRigthAnswer \(isRigthAnswer) \(item)")
                if isRigthAnswer {
                    
                    if examName == "oge" && taskNumber >= 21{
                        numberOfPoints = numberOfPoints + 2
                    }else{
                        numberOfPoints = numberOfPoints + 1
                    }
                    rightAnswerCount = rightAnswerCount + 1
                    //                update tasksStatistics
                    
                    let queryStatistics = tblTasksStatistics.filter(dbExamName == examName && dbOptionNumber == optionNumber && dbSubjectType == subjectType)
                    let update = try db?.run(queryStatistics.update(dbRigthAnswersCount <- rightAnswerCount ))
                    
                    print("examName\(examName) optionNumber\(optionNumber) subjectType\(subjectType) right answer statistics was updated \(update!) to \(rightAnswerCount)")
                    let queryTasksWithErrors = tblTasksWithErrors.filter(dbId == row[dbId])
                                     let countThisTaskInTasksWithErrors = try self.db!.scalar(queryTasksWithErrors.count)
                    if countThisTaskInTasksWithErrors != 0 {
                        let queryTasksWithErrors = tblTasksWithErrors.filter(dbId == row[dbId])
                        let rowid = try self.db!.run(queryTasksWithErrors.delete())
                        print("the task \(row[dbId]) was solved correctly, so we removed it from the errors\(rowid)")
                    }
                }else{
                    //update errors
                    let queryTasksWithErrors = tblTasksWithErrors.filter(dbId == row[dbId])
                    let countThisTaskInTasksWithErrors = try self.db!.scalar(queryTasksWithErrors.count)
                    if countThisTaskInTasksWithErrors == 0 {
                        let rowid = try self.db!.run(self.tblTasksWithErrors.insert(or: .replace, self.dbId <- row[dbId] , self.dbVideoLink <- row[dbVideoLink] , self.dbSubjectId <- row[dbSubjectId] , self.dbSubjectPriority <- row[dbSubjectPriority] , self.dbAnswer <- row[dbAnswer] , self.dbAnswerBody <- row[dbAnswerBody] ?? Data(), self.dbAnswerType <- row[dbAnswerType] , self.dbBody <- (row[dbBody] ) as Data, self.dbComment <- row[dbComment] ?? Data() , self.dbOptionNumber <- row[dbOptionNumber] ,self.dbSubjectType <- row[dbSubjectType] ,self.dbExamName <- row[dbExamName] ))
                        print("tblTasksWithErrors Row inserted successfully id: \(rowid)")
                    }
                    
                    
                }
            }
            //            print(answersArray)
            
            
        }catch{
            print ("selection error: \(error)")
        }
    }
    func getTasks() {
        tasksArray.removeAll()
        do{
            let databaseFileName = "db.sqlite3"
            let databaseFilePath = "\(NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0])/\(databaseFileName)"
            self.db = try! Connection(databaseFilePath)
            //            print(databaseFilePath)
            if fromErrors {
                let query = tblTasksWithErrors.filter(dbExamName == examName).order(dbSubjectPriority)
                for row in try db!.prepare(query) {
                    let item = taskStruct(id: row[dbId], optionNumber: row[dbOptionNumber], subjectId: row[dbSubjectId], subjectPriority: row[dbSubjectPriority], body: row[dbBody] , comment: row[dbComment] ?? Data(), answerBody: row[dbAnswerBody] ?? Data(), answer: row[dbAnswer] ?? "", answerType: row[dbAnswerType], answerOptionA: row[dbAnswerOptionA] ?? "", answerOptionB: row[dbAnswerOptionB] ?? "", answerOptionC: row[dbAnswerOptionC] ?? "", answerOptionD: row[dbAnswerOptionD] ?? "", answerOptionType: row[dbAnswerOptionType] ?? "", subjectType: row[dbSubjectType], videoLink: row[dbVideoLink])
                    tasksArray.append(item)
                }
            }else if fromFavorites {
                let query = tblFavorites.filter(dbExamName == examName)
                for row in try db!.prepare(query) {
                    let query = tblTasks.filter(dbId == row[dbId])
                    if let rowTask = try self.db!.pluck(query){
                        let item = taskStruct(id: rowTask[dbId], optionNumber: rowTask[dbOptionNumber], subjectId: rowTask[dbSubjectId], subjectPriority: rowTask[dbSubjectPriority], body: rowTask[dbBody], comment: rowTask[dbComment] ?? Data(), answerBody: rowTask[dbAnswerBody] ?? Data(), answer: rowTask[dbAnswer] ?? "", answerType: rowTask[dbAnswerType], answerOptionA: rowTask[dbAnswerOptionA] ?? "", answerOptionB: rowTask[dbAnswerOptionB] ?? "", answerOptionC: rowTask[dbAnswerOptionC] ?? "", answerOptionD: rowTask[dbAnswerOptionD] ?? "", answerOptionType: rowTask[dbAnswerOptionType] ?? "", subjectType: rowTask[dbSubjectType], videoLink: rowTask[dbVideoLink])
                        tasksArray.append(item)
                    }
                    
                }
            }else{
                var query = tblTasks.filter(dbSubjectId == subjectId).order(dbSubjectType,dbOptionNumber)
                if optionNumber != 0 {
                    query = tblTasks.filter(dbExamName == examName && dbOptionNumber == optionNumber && dbSubjectType == subjectType).order(dbSubjectPriority)
                }
                
                for row in try db!.prepare(query) {
                    let queryStatistics = tblTasks.filter(dbId == row[dbId])
                               let update = try db?.run(queryStatistics.update(dbUserAnswer <- "" ))
                               print("user answer was clean\(update!)")
                    
                    let item = taskStruct(id: row[dbId], optionNumber: row[dbOptionNumber], subjectId: row[dbSubjectId], subjectPriority: row[dbSubjectPriority], body: row[dbBody] , comment: row[dbComment] ?? Data(), answerBody: row[dbAnswerBody] ?? Data(), answer: row[dbAnswer] ?? "", answerType: row[dbAnswerType], answerOptionA: row[dbAnswerOptionA] ?? "", answerOptionB: row[dbAnswerOptionB] ?? "", answerOptionC: row[dbAnswerOptionC] ?? "", answerOptionD: row[dbAnswerOptionD] ?? "", answerOptionType: row[dbAnswerOptionType] ?? "", subjectType: row[dbSubjectType], videoLink: row[dbVideoLink])
                    tasksArray.append(item)
                    
                }
            }
            
        }
        catch {
            print ("selection error: \(error)")
        }
        
        
    }
}

struct taskStruct {
    let id: Int
    let optionNumber: Int
    let subjectId: Int
    let subjectPriority: Int
    let body: Data
    let comment:Data
    let answerBody: Data
    let answer: String
    let answerType: String
    let answerOptionA: String
    let answerOptionB: String
    let answerOptionC: String
    let answerOptionD: String
    let answerOptionType: String
    let subjectType: String
    let videoLink: String
    
}

struct answerStruct {
    let taskNumber: Int
    let userAnswer: String
    let rightAnswer: String
    let videoLink: String
    let answerType: String
    let answerBody: Data
    let isRigthAnswer: Bool
    
}

extension TasksVC: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
    //
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let size = tasksCollectionView.frame.size
        return CGSize(width: size.width , height: size.height )
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0.0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0.0
    }
}
