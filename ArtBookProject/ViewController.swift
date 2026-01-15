//
//  ViewController.swift
//  ArtBookProject
//
//  Created by Cansu Köse on 30.10.2025.
//

import UIKit
import CoreData

class ViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    
    @IBOutlet weak var tableView: UITableView!
    var nameArray = [String]()  //coredata dan sadece isim ve id yi çekmemiz yeterli kalanını details e gidince görücez zaten (tableview de name görünüyor)
    var idArray = [UUID]()    // şu an isim ve id tutan 2 array tanımladık id array i uuid cinsinden çünkü onu öyle tanımlamıştık otomatik oluşturulsun her seferinde biz manuel uğraşmayalım diye
    var selectedPainting = ""
    var selectedPaintingId: UUID?
    
    
    override func viewDidLoad() {  // sadece bir kere çağırılıyordu (uygulama ilk çalıştığında)
        super.viewDidLoad()
        
        tableView.delegate = self
        tableView.dataSource = self
        
        navigationController?.navigationBar.topItem?.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addButtonClicked))   // tableview olan controllerımızın üstündeki boşluğun sağına add ikonu koyar
        
        // Do any additional setup after loading the view.
        
        getData() // fonksiyonu viewDidLoad içinde yazdım çağırılması için
    }
    
    override func viewWillAppear(_ animated: Bool) {  // her viewController açıldığında çağırılır
        NotificationCenter.default.addObserver(self, selector: #selector(getData), name: NSNotification.Name(rawValue: "newData"), object: nil)
        // selector-> bu mesajı alırsam ne yapayım (getData fonksiyonunu çalıştır)                            // newData diğer kısımda nasıl yazıldıyss burda da aynı yazılmalı
    }
    
    
    
    @objc func getData(){  // bu fonksiyon altında core data dan verilerimizi çekicez
        
        nameArray.removeAll(keepingCapacity: false)   // getdatayı birden fazla kez çağırıdğımız zamanlarda core data da her nesneden bir tane olmasına rağman tableview da birden fazla görünebilir (dizilerin içine birden fazla kez eklenmiş oluyor)
        idArray.removeAll(keepingCapacity: false)
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate   // burası data yı oluşturma kısmıyla aynı detailsvc deki
        let context = appDelegate.persistentContainer.viewContext
        
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName:"Paintings")
        fetchRequest.returnsObjectsAsFaults = false // cache kullanımıyla alakalı bir ayar
        
        do{
            let results = try context.fetch(fetchRequest)  // results bir dizi oluyor (fetchrequest sonuçlarını içinde barındıran, nasmanagedobject şeklinde)
            if results.count > 0{
                for result in results as! [NSManagedObject]{ // nsmanagedobject -> coredata model objesi, olarak sonuçları ele alırız
                    if let name = result.value(forKey: "name") as? String {
                        self.nameArray.append(name) //namearray dizisine bu değeri append ederiz
                    }
                    if let id = result.value(forKey: "id") as? UUID {
                        self.idArray.append(id)
                    }
                    self.tableView.reloadData() // yeni bir veri geldi kendini güncelle demek
                }
            }
            
        }catch{
            print("Error")
        }
        
        
    }
    
    @objc func addButtonClicked(){
        
        selectedPainting = ""   // artı butonuna tıkladığında, diğer tarafa boş olarak gider
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {  // kaç tane row olacak
        return nameArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.textLabel?.text = nameArray[indexPath.row]
        return cell
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {   // prepare for segue
        if segue.identifier == "toDetailsVC" {
            let destinationVC = segue.destination as! DetailsVC
            destinationVC.chosenPainting = selectedPainting     // seçilen paintingin adı ve id sini diğer tarafa aktarmış olduk
            destinationVC.chosenPaintingId = selectedPaintingId
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {   //didselect -> bir şeye tıklandığında segue
        selectedPainting = nameArray[indexPath.row]   // resme tıklandığında
        selectedPaintingId = idArray[indexPath.row]
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }
    
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appDelegate.persistentContainer.viewContext
            
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Paintings")
            
            fetchRequest.predicate = NSPredicate(format: "id == %@", idArray[indexPath.row] as CVarArg)

            fetchRequest.returnsObjectsAsFaults = false
            
            do{
                let results = try context.fetch(fetchRequest)
                if results.count > 0{
                    for result in results as! [NSManagedObject]{
                        if let id = result.value(forKey: "id") as? UUID{
                            if id == idArray[indexPath.row]{
                                context.delete(result)
                                nameArray.remove(at: indexPath.row)
                                idArray.remove(at: indexPath.row)
                                self.tableView.reloadData()
                                
                                do{
                                    try context.save()
                                } catch {
                                    print("Error")
                                }
                                break
                                
                            }
                        }
                    }
                }
            } catch{
                print("Error")
            }
            
            
            
            
            
            
        }
    }}
