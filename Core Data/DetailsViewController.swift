
import UIKit
import CoreData

class DetailsViewController: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var stringTextField: UITextField!
    @IBOutlet weak var intTextField: UITextField!
    
    // Veri aktarma işlemleri için aktarılan verilenin tutulacağı değişkenleri tanımlıyoruz
    var gelenMetin = ""
    var gelenId : UUID?
    
    
    // Kaydet butonunu belirli koşullarda aktif, belirli koşullarda gizli haline getirmek için önce butonu IBOutlet olarak da bağlamamız gerekiyor (IBAction fonksiyonu olarak önceden bağlamış olmamız engel değil)
    @IBOutlet weak var saveButton: UIButton! // '.isEnabled' ve '.isHidden' özelliklerini 'true-false' yaparak gizleyebiliriz veya etkileşime kapatabiliriz
    
    override func viewDidLoad() {
        super.viewDidLoad()

        if gelenMetin != "" {
        
            saveButton.isHidden = true // Eğer Core Data'dan veri çekiliyorsa kaydet butonunu gizliyoruz.
            
            // Core Data'dan sadece seçilen verilerin gösterilmesi için seçilen uuid'ye erişiyoruz
            // UUID bize Any optional değer döndürüyor, uuid'yi string olarak kullanmamız gerekecek o yüzden if let ile string bir edeğişkene atıyoruz
            if let uuidString = gelenId?.uuidString  {
                
                // Core Data'ya erişebilmek için appDelegate ve context tanımlıyoruz
                let appDelegate = UIApplication.shared.delegate as! AppDelegate
                let context = appDelegate.persistentContainer.viewContext
                
                // Verileri çekebilmek için gene Fetch Request'e ihtiyacımız var
                let fetchRequset = NSFetchRequest<NSFetchRequestResult>(entityName: "Veriler")
                fetchRequset.predicate = NSPredicate(format: "id = %@", uuidString) // Daha önceki veri çekme örneklerimizden farklı olarak filtrelenmiş verileri çekebilmek için NSPredicate özelliğini kullanıyoruz
                fetchRequset.returnsObjectsAsFaults = false
                
                do {
                    // Gene do try catch ile veri çekme işlemi yapacağız
                    let sonuclar = try context.fetch(fetchRequset)
                    
                    if sonuclar.count > 0 {
                    // sonuclar.count bize 1 döndürüyor o da çekmek istediğimiz verileri içeriyor
                        
                        for sonuc in sonuclar as! [NSManagedObject] {
                            // istediğimiz değerler sonuc içerisne alınıyor
                            
                            // String değeri if let ile değişken oluşturarak stringTextField.text'in içerisine atıyoruz
                            if let metin = sonuc.value(forKey: "metin") as? String {
                                stringTextField.text = metin
                            }
                            
                            // Int değeri if let ile intTextField.text içerisine atıyoruz ama string değer istediği için stringe dönüştürüyoruz
                            if let tamSayi = sonuc.value(forKey: "tamsayi") as? Int {
                                intTextField.text = String(tamSayi)
                            }
                            
                            // Data değeri if let ile önce UIImage'a çevireceğimiz gorselData içine alıyoruz
                            if let gorselData = sonuc.value(forKey: "gorsel") as? Data {
                                let image = UIImage(data: gorselData) // Görsel için kaydettiğimiz data değeri önce UIImage'a çevireceğiz
                                imageView.image = image // UIImage'a çevirdiğimiz değeri imageView.image'a atıyoruz
                            }
                            
                        }
                    }
                    
                } catch {
                        print("Detay VC'de veri çekerken hata oluştu")
                }
                
            }
            
            
        } else {
            saveButton.isHidden = false // Artı butonu ile gelindiğinde kaydet butonunun görünmesini istiyoruz ama ...
            saveButton.isEnabled = false // ... kaydet butonu görsel seçilmeden etkileşime açılmaması için ilk açılışta etkileşimini kapatıyoruz ...
            
            
            // gelenMetin içine atılan diğer ViewCotroller içindeki seçilenMetin boş olduğunda  bu kodlar çalışacak, boş olduğundan emin olmak için 'artı butonu' ile tıklandığında segue yapmadan önce bu değere boş string atayacağız
            stringTextField.text = ""
            intTextField.text = ""
        }
        
        // Ekrana dokunulduğunda klavyenin kapanabilmesi için jest algılayıcısı oluşturuyoruz
        let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(closeKeyboard))
        // Ekranda herhangi bir yere dokunulduğund işlemin gerçekleşmesi için view'a ekliyoruz
        view.addGestureRecognizer(gestureRecognizer)
        
        // ------
        
        // Görsel seçebilmek için imageView'u etkinleştririyoruz
        imageView.isUserInteractionEnabled = true
        // Galeriye gidebilmek için jest algılayıcıyı ekliyoruz
        let imageGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(chooseImage))
        imageView.addGestureRecognizer(imageGestureRecognizer) // image'a gesture ekliyoruz
    }
    
    @objc func chooseImage() {
        // Görsel seçimi için selektör içerisine verilecek objc fonksiyonunu oluşturuyoruz.
        
        // UIImagePickerController nesnesi bu fonksiyon içinde oluşturlacak.
        
        // Görsel seçimi için UIImagePickerController nesnesi oluşturuyoruz.
        let picker = UIImagePickerController()
        picker.delegate = self // Sonuçları ViewController'ın karşılamasını sağlar.
        picker.allowsEditing = true // Kullanıcı görselde düzenleme yapabilsin mi der.
        present(picker, animated: true, completion: nil) // Picker ekranını açar ve gösterir.
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        // Kullanıcı görseli seçtikten sonra gerçekleşecek işlemleri bu fonksiyonda yazıyoruz.
        
        imageView.image = info[.originalImage] as? UIImage // info Dictionary'sinden .originalImage anahtar kelimesine erişiyoruz. aslında yazdığımız: UIImagePickerController.InfoKey.originalImage 'a ulaşmak. Kullanıcı görselde düzenleme yapabilsin mi özelliğine 'true' demiştik, burada orjinal'i seçtiğimiz için düzenleme geçersiz olacak ama düzenleme ekranı true olduğu için açılır, ikisi farklı şeyler.
        
        saveButton.isEnabled = true // ... Görsel seçilip, görsel seçme ekranı kapanmadan hemen önce kaydet butonunun etkileşimini açıyoruz.
        
        self.dismiss(animated: true) // present ile açtığımız picker ekranını kapatır.
            // Mevcut ViewController nesnesine, sunduğu ekranı kapatmasını söylüyoruz.
        
        // picker.dismiss(animated: true) alternatif kullanım şekli.
            // Picker nesnesine, kendisini kapatmasını söylüyoruz.
    }
    
    
    
    
    
    
    
    @IBAction func saveButtonClicked(_ sender: Any) {
        // Kaydet butonu tıklandığında veriler Core Data'ya kaydedilsin istiyoruz
        
        // İlk olarak appDelegate'ına ve context'ine erişiyoruz
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        
        // 'Veriler' olarak tanımladığımız entity'ye verilerin kaydedilmesini istediğimizi belirtiyoruz, NSEntityDescription.insertNewObject ile yeni obje oluşturmuş oluyoruz
        let veriler = NSEntityDescription.insertNewObject(forEntityName: "Veriler", into: context)
        
        /* örnek için diğer nesne oluşturma yöntemi eklenip açıklanabilir */
        
        // * 'NSEntityDescription.insertNewObject' ile oluşturduğumuz 'veriler' nesnesine dört farklı veri tipini '.setValue' özelliği ile kaydedeceğiz. sırasıyla id, string, int ve data (görselleri data olarak kaydediyoruz)
        
        veriler.setValue(UUID(), forKey: "id") // UUID'den gelen değeri 'id' isimli UUID atribute'una kaydedeceğiz
        
        veriler.setValue(stringTextField.text, forKey: "metin") // String gelen değeri 'metin' isimli string atribute'una kaydedeceğiz
        
        if let tamsayi = Int(intTextField.text!) {
            // Int olarak istedeiğimiz değer kullanıcıdan değer alırken intTextField.text'e girilen strign değerdenden gele veri Int'e çevrilebilirse kaydedilmesini istediğimiz için if let ile tamsayi adında tanımladığımız sabite atıyoruz
            veriler.setValue(tamsayi, forKey: "tamsayi") // 'tamsayi'dan gelen değeri 'tamsayi' isimli Int atribute'una kaydedeceğiz
        }
        
        let data = imageView.image!.jpegData(compressionQuality: 0.5) // Data olarak kaydedeceğimi görsel dataya '.jpegData(compressionQuality: 0.5)' çevrilip (0.5 ölçeği küçültmek için float değer girmemizi istediği için) oluşturduğumuz 'data' isimli sabite atanıyor
        veriler.setValue(data, forKey: "gorsel") // 'data'dan gelen değeri 'gorsel' isimli 'Binaty Data' isimli atribute'una kaydedeceğiz
        
        // Hangi verileri hangi 'atribute'a kaydedeceğimiz anahtar kelimelerle belirledikten sonra do, try, catch kontrolü ile kaydedilicek
        
        do {
            try context.save() // ile kaydediyoruz
            print("Veriler Kaydedildi.") // Kayıt başarılımı diye kontrol ettik
        } catch {
            print("Veriler Kaydedilemedi") // kayıt başarısız olursa burası çalışacak
        }
        
        // +++
        
        // Kaydet butonu tıklandığında TableView'un bulunduğu ekrana gitmiyor ve o ekran açıldığında kaydedilen veriler view kontroller ekranında görünmüyor (uygulamayı tekrar kapatıp açınca görünüyor, biz o ekrana buton tıklanınca gidip güncel verilerin table view'da gösterilmesini istiyoruz.), bunu düzeltmek için buton tıklandı fonksiyonu içinde
        NotificationCenter.default.post(name: NSNotification.Name("VerilerKaydedildi"), object: nil) // NotificationCenter, uygulamanın farklı bölümlerinin birbirlerine belirli olaylar hakkında haber vermesini sağlayan bir mekanizmadır, Gönderdiğimiz bildirime bir isim veriyoruz, burada "VerilerKaydedildi" bizim belirlediğimiz isim. Swift'in önceden tanımladığı özel bir kelime değil, böylece bildirimi dinleyen taraf hangi olayın gerçekleştiğini anlayabilir.
        
        self.navigationController?.popViewController(animated: true) // Mevcut ekranı kapatıp Navigation Controller içerisindeki bir önceki ekrana dönmek
        
    }
    
    @objc func closeKeyboard() {
        // Klavye kapatmak için selektör içerisine verilecek objc fonksiyonunu oluşturuyoruz
        view.endEditing(true) // view.endEditing(true) ile klavyeyi kapatıyoruz
    }

}

