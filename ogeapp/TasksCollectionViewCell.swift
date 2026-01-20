//
//  TasksTableViewCell.swift
//  ogeapp
//
//  Created by Vadim Maharram on 30.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//



import Foundation
import UIKit
class TasksCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var ShowCommentButtonTopConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var TaskCommentImageViewHeightConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var TaskCommentScrollViewHeightConstraintOutlet: NSLayoutConstraint!
    
    @IBOutlet weak var TaskBodyScrollViewHeightConstraintOutlet: NSLayoutConstraint!
    @IBOutlet weak var TaskBodyImageViewHeightConstraintOutlet: NSLayoutConstraint!

    @IBOutlet weak var showCommentButtonOutlet: UIButton!
    @IBOutlet weak var taskBodyScrollView: UIScrollView!
    @IBOutlet weak var taskBodyImageView: UIImageView!
    @IBOutlet weak var taskCommentScrollView: UIScrollView!
    @IBOutlet weak var taskCommentImageView: UIImageView!
    

    @IBAction func showCommentButtonTap(_ sender: Any) {
        taskCommentImageView.isHidden = !taskCommentImageView.isHidden
        taskCommentScrollView.isHidden = !taskCommentScrollView.isHidden
        taskBodyImageView.isHidden = !taskBodyImageView.isHidden
        taskBodyScrollView.isHidden = !taskBodyScrollView.isHidden

        if !taskCommentImageView.isHidden{
            showCommentButtonOutlet.setTitle("Спрятать", for: .normal)
            let diferents = TaskBodyScrollViewHeightConstraintOutlet.constant - TaskCommentScrollViewHeightConstraintOutlet.constant

            if diferents > 0 {
                ShowCommentButtonTopConstraintOutlet.constant = diferents
            }else{
                ShowCommentButtonTopConstraintOutlet.constant = -diferents
            }
            

            
        }else{
            showCommentButtonOutlet.setTitle("Показать", for: .normal)
            ShowCommentButtonTopConstraintOutlet.constant = 5
        }
    }
}
