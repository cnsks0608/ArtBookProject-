//
//  DetailsVC.swift
//  ArtBookProject
//
//  Created by Cansu Köse on 30.10.2025.
//

import UIKit
import CoreData

class DetailsVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var nameText: UITextField!
    @IBOutlet weak var artistText: UITextField!
    @IBOutlet weak var yearText: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    
    
    var chosenPainting = ""
    var chosenPaintingId : UUID?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if chosenPainting != ""{
            
            saveButton.isHidden = true  // Bir painting e tıklayıp onun sayfasına gittiğimiz zaman save butonunu görmek istemiyoruz
            
            
            //Core Data   -> seçilen resim boş değilse coredata dan çekicez
            /*let stringUUID = chosenPaintingId!.uuidString // seçriğimiz paintingin id sini stringe çevirir
            print(stringUUID)*/
            
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appDelegate.persistentContainer.viewContext
            
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Paintings")
            
            let idString = chosenPaintingId?.uuidString
            fetchRequest.predicate = NSPredicate(format: "id = %@", idString!)    // filtreleme yapmak için
            // id si buradaki argümana eşit olan painting i bana bul. Eğer name için yapmak isteseydik -> (format: "name = %@", self.chosenPainting) derdik, ama id ile yapmak daha mantıklı çünkü tek birsonuç döneceğinden eminiz (id ler unique)
            fetchRequest.returnsObjectsAsFaults = false
            
            do {
                let results = try context.fetch(fetchRequest)
                if results.count > 0{
                    for result in results as! [NSManagedObject]{ // normalde zaten bir değer döneceği için (id den) for loopa gerek yok  gibi görünebilir ancak bu sonuç kaç tane olursa olsun NSManagedObject dizisi olarak verileceği için her halükarda dizi geliyor
                        if let name = result.value(forKey: "name") as? String{
                            nameText.text = name
                        }
                        if let artist = result.value(forKey: "artist") as? String{
                            artistText.text = artist
                        }
                        if let year = result.value(forKey: "year") as? Int{
                            yearText.text = String(year)
                        }
                        if let imageData = result.value(forKey: "image") as? Data{   // image lar binary data olarak kaydedilmişti
                            let image = UIImage(data: imageData)
                            imageView.image = image
                        }
                    }
                        
                    }
            } catch {
                print("Error")
            }
            
            
            
        } else {
            saveButton.isHidden = false
            saveButton.isEnabled = false   // save button görünür oluyor ama tıklanılamıyor
            nameText.text = ""   // Bunları da yazammaıza gerek yoktu zaten boş geliyor
            artistText.text = ""
            yearText.text = ""
        }
        
        
        // Recognizers
        let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        view.addGestureRecognizer(gestureRecognizer)  // gesturerecognizer ı view e ekledik. klavye dışında ekranda herhangi bir yere bastığımız zaman klavye gider
        
        imageView.isUserInteractionEnabled = true  // kullanıcı görsele tıklayabilir
        let imageTapRecognizer = UITapGestureRecognizer(target: self, action: #selector(selectImage))
        imageView.addGestureRecognizer(imageTapRecognizer)
    }
    
    @objc func selectImage() {
        let picker = UIImagePickerController()   // fotoğraflara erişmek için picker kullanırız
        picker.delegate = self // tableview için yaptığımız şeyleri bunda da yapmalıyız, en başa da ekledik
        picker.sourceType = .photoLibrary // fotoğrafı galeriden mi kameradan mı almak için
        picker.allowsEditing = true // kullanıcı seçtiği görseli editleyebilir
        present(picker, animated: true, completion: nil)  // picker ı göstermek için alert lerde de yapmıştık
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {  // görselle işimiz bittiğinde yani seçtiğimizde
        imageView.image = info[.editedImage] as? UIImage
        saveButton.isEnabled = true  // görsel ekleyince save butonunu kullanılabiliyoruz 
        self.dismiss(animated: true) // pickerı kapatmak için
    }
    
    
    
    @objc func hideKeyboard() {  //yazdığımız şeyleri yazdıktan sonra save butonuna basabilmemiz için klavyenin gitmesi gerekiyor
        view.endEditing(true)
    }
    
    
    @IBAction func saveButtonClicked(_ sender: Any) {
        
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        
        let newPainting = NSEntityDescription.insertNewObject(forEntityName: "Paintings", into: context)   // yeni painting objesinin paintings (entity min adı aynı olmak zorunda) adı altında context yoluna kaydediyoruz
        
        // Attributes
        newPainting.setValue(nameText.text!, forKey:"name")
        newPainting.setValue(artistText.text!,forKey:"artist")
        
        if let year = Int(yearText.text!) {
            newPainting.setValue(year, forKey:"year")
        }
        
        newPainting.setValue(UUID(),forKey:"id") // id leme işlemi otomatik yapılır
        
        let data = imageView.image!.jpegData(compressionQuality: 0.5) // image data olarak saklanır
        
        newPainting.setValue(data, forKey:"image")
        
        do{
            try context.save()
            print("Success")
        } catch {
            print("Error")
        }
        
        NotificationCenter.default.post(name: NSNotification.Name("newData"), object: nil) // bütün app in içinde newData adında mesaj yollar
        self.navigationController?.popViewController(animated: true) // savebutton a tıkladıktan sonra bir önceki viewcontroler a gidilir
        
    }}
