//
//  Theory.swift
//  ogeapp
//
//  Created by Vadim Maharram on 19.08.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import UIKit

class TheoryVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    var theoryArray = [theoryStruct]()
    var currentTopic = theoryStruct(name: "", pdfName: "")
    @IBOutlet weak var theoryTableView: UITableView!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
  override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    theoryArray.removeAll()
    theoryArray.append(theoryStruct(name: "Свойство степеней", pdfName: "1a"))
    theoryArray.append(theoryStruct(name: "Корень n-ой степени", pdfName: "2a"))
    theoryArray.append(theoryStruct(name: "Формулы сокращенного умножения", pdfName: "3a"))
    theoryArray.append(theoryStruct(name: "Квадратные уравнения", pdfName: "4a"))
    theoryArray.append(theoryStruct(name: "Теорема Виета", pdfName: "5a"))
    theoryArray.append(theoryStruct(name: "Арифметическая прогрессия", pdfName: "6a"))
    theoryArray.append(theoryStruct(name: "Геометрическая прогрессия", pdfName: "7a"))
    theoryArray.append(theoryStruct(name: "Модуль числа", pdfName: "8a"))
    theoryArray.append(theoryStruct(name: "Таблица квадратов", pdfName: "9a"))

    theoryArray.append(theoryStruct(name: "Смежные и вертикальные углы", pdfName: "1g"))
    theoryArray.append(theoryStruct(name: "Углы при параллельных прямых", pdfName: "2g"))
    theoryArray.append(theoryStruct(name: "Треугольник - общие сведения", pdfName: "3g"))
    theoryArray.append(theoryStruct(name: "Признаки равенства треугольников", pdfName: "4g"))
    theoryArray.append(theoryStruct(name: "Подобные треугольники", pdfName: "5g"))
    theoryArray.append(theoryStruct(name: "Теорема косинусов", pdfName: "6g"))
    theoryArray.append(theoryStruct(name: "Теорема синусов", pdfName: "7g"))
    theoryArray.append(theoryStruct(name: "Прямоугольные треугольники", pdfName: "8g"))
    theoryArray.append(theoryStruct(name: "Синус, косинус и тангенс", pdfName: "9g"))
    theoryArray.append(theoryStruct(name: "Площадь треугольника", pdfName: "10g"))
    theoryArray.append(theoryStruct(name: "Параллелограмм", pdfName: "11g"))
    theoryArray.append(theoryStruct(name: "Ромб", pdfName: "12g"))
    theoryArray.append(theoryStruct(name: "Прямоугольник", pdfName: "13g"))
    theoryArray.append(theoryStruct(name: "Квадрат", pdfName: "14g"))
    theoryArray.append(theoryStruct(name: "Трапеция", pdfName: "15g"))
    theoryArray.append(theoryStruct(name: "Окружность", pdfName: "16g"))


    theoryTableView.reloadData()
        
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "segueShowWebWiew" {
            let vc = segue.destination as! TheoryWebViewVC
            vc.pdfName = currentTopic.pdfName
         
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        currentTopic = theoryArray[indexPath.row]

        performSegue(withIdentifier: "segueShowWebWiew", sender: self)
        
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return theoryArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "theoryCell", for: indexPath) as! TheoryTableViewCell
        let item = theoryArray[indexPath.row]
        cell.nameLabelOutlet.text = item.name
        
        return cell
    }
}



struct theoryStruct{
    let name: String
    let pdfName: String

}
