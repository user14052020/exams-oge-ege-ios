//
//  CheckTableViewCell.swift
//  ogeapp
//
//  Created by Vadim Maharram on 11.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation
import UIKit
class StatisticsTableViewCell: UITableViewCell {
    @IBOutlet weak var answerBodyImageView: UIImageView!
    @IBOutlet weak var taskNumberLabelOutlet: UILabel!
    
    @IBOutlet weak var taskVideoLinkImageOutlet: UIImageView!
    @IBOutlet weak var taskRightAnswerLabelOutlet: UILabel!
    @IBOutlet weak var taskUserAnswerLabelOutlet: UILabel!
    @IBOutlet weak var taskAnswerStatusImageOutlet: UIImageView!
    @IBOutlet weak var taskAnswerStatusOutlet: UILabel!
    @IBOutlet weak var taskHeadBackgroundLabelOutlet: UILabel!
}
