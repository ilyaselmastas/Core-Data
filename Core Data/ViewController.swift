
import UIKit
import CoreData

class ViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    // Core Data'dan gelen verileri tableView'da gösterebilmek için dizi içerisinie atıyoruz;
    // Metinleri göstermek ve kayıtların kimliklerini ayrıca kullanabilmek isim ve id iki ayrı dizi oluşturuyoruz
    var metinDizisi = [String]()
    var idDizisi = [UUID]()
    
    // Veri aktarımı için seçilen Row'un içindeki verileri seçilenMetin ve seçilenId içine atayacağız ve gelenMetin ve gelenId değerlerine aktaracağız
    var secilenMetin = ""
    var secilenId: UUID?
    
    // Storyboard Table View bağlantısını yapıyoruz.
    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Table View'u kullanabilmek için delegate'ına ve dataSource'una self veriyoruz.
        tableView.delegate  = self
        tableView.dataSource = self
        
        // Listeye ekleme yapabilmek navigasyon bara '+' butonu ekliyoruz
        navigationController?.navigationBar.topItem?.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addTapped))
     
        // Verileri çekmek için tanımladığımız fonksiyonu viewDidLoad içinde çağırıyoruz
        verileriAl()
    }
    
    // Ekran sadece ilk açıldığında değil her açıldığında gerekli dizinin görünmesi için viewWillAppear kullanıoyoruz
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(verileriAl), name: NSNotification.Name(rawValue: "VerilerKaydedildi"), object: nil) // addObserver, NotificationCenter'a bir bildirimi dinlemek istediğimizi söyler, "VerilerKaydedildi" isimli bildirim geldiğinde verileriAl fonksiyonunu çalıştır ve selektör içinde olduğu için verileri al fonksiyonunu @objc fonksiyonuna çeviriyoruz
    }
    
    // Kaydedilen nesneleri Table View ekranında gösterebilmek için Core Data'dan Table View'un içinde bulunduğu ViewController'a çekmemiz gerekiyor.
    // İki aşamalı olacak, bunun için;
    // önce verileri Core Data'dan çekeceğiz
    // sonra Table View'da göstereceğiz
    @objc func verileriAl() {
        // Kod okur yazrlığı için verileri viewDidLoad içinde çekmeyeceğiz fonksiyon içerisinde çekip viewDidLoad içinde çağıracağız.
        
        // .removeAll() ile dizileri temizliyoruz
        metinDizisi.removeAll(keepingCapacity: false)
        idDizisi.removeAll(keepingCapacity: false)
        
        let appDelegate = UIApplication.shared.delegate as!  AppDelegate // Uygulamanın delegate nesnesine ulaşır ve nesneyi AppDelegate türüne dönüştürür.
        let context = appDelegate.persistentContainer.viewContext // Core Data altyapısına ulaşmamızı sağlar ve veri işlemlerimizi gerçekleştireceğimiz context'i verir.
        
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Veriler") // Core Data'ya "Veriler isimli Entity içerisindeki kayıtları getirmek istiyorum." söylemek anlamına gelir
        
         fetchRequest.returnsObjectsAsFaults = false // Zorunlu bir kod değil örnek olsun diye yazıldı, açıklaması:
        /*
         - Core Data, verileri yönetirken performansı korumak için bazı nesnelerin bütün verilerini hemen yüklemek yerine gerektiğinde yükleyebilir. Bu mekanizmaya Faulting denir.
         - Başlangıç seviyesinde bunu şöyle düşünebilirsin:
            - true: Nesnelerin bazı verileri ihtiyaç duyulana kadar ertelenebilir.
            - false: Nesnelerin verileri baştan yüklenir.
         - Bu ayar her zaman false olmalı diye bir kural yok. Hatta büyük veri kümelerinde performans açısından varsayılan davranışın korunması daha uygun olabilir.
     */
        do {
            // Verileri gerçekten çektiğimiz yer
            let sonuclar = try context.fetch(fetchRequest) // context'e hazırladığımız fetch isteğini gönderiyoruz ve sorgudan dönen sonuçları sonuçlar isimli sabitin içinde tutuyoruz. fetch() bize bir sonuç koleksiyonu döndürür
            
            if sonuclar.count > 0 {
                // Eğer sonuçlar dizisi doluysa bu işlemleri gerçekleştirmesi için koşul tanımlıyoruz
                
                // for in döngüsünde bu sonuclar kolksiyonundaki verileri tek tek dolaşıyoruz
                for sonuc in sonuclar as! [NSManagedObject] {
                    // Her kaydın metin ve id özelliklerini tableView'da göstermek istedğimiz dizilere ekleyeceğimiz bölüm
                    
                    // sonuc değerleri Any Opsiyonel olduğu için;
                    
                    // metin değerini if let ile bir değişken içine atıyoruz
                    if let metin = sonuc.value(forKey: "metin") as? String {
                        metinDizisi.append(metin) // Dönüşüm başarılı olursa metinDizisi'ne ekliyoruz
                    }
                    // id değerini if let ile bir değişken içine atıyoruz
                    if let id = sonuc.value(forKey: "id") as? UUID {
                        idDizisi.append(id) // Dönüşüm başarılı olursa idDizisi'ne ekliyoruz
                    }
            }
                tableView.reloadData() // "Verilerim değişti, mevcut görünümü yeniden yükle." anlamına gelir
        
            }
            
        } catch {
            print("Core Data'dan veriler çekilemedi.")
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return metinDizisi.count // isimler kadar satır olmasını istediğimiz için .count özelliğini kullanıyoruz
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        cell.textLabel?.text = metinDizisi[indexPath.row] // Hücreler içinde isimlerin gözükmesini istediğimiz için metin dizisi[indexPath.row] diyoruz.
        return cell
    }

    @objc func addTapped() {
        // Artı butonu tıklandığında boş ekran açılması için secilenMetin değişkeninin içinin boş olduğundan emin oluyoruz
        secilenMetin = ""
        secilenId = nil // Seçilen metin boşsa UUID'nin de nil olduğundan emin oluyoruz
        
        // Selektör içerisine vereceğimiz objc fonksiyonunu oluşturuyoruz
        performSegue(withIdentifier: "toDetailsVC", sender: nil) // perform segue yapıyoruz
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        secilenMetin = metinDizisi[indexPath.row]
        secilenId = idDizisi[indexPath.row]
        performSegue(withIdentifier: "toDetailsVC", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toDetailsVC" {
            let destinationVC = segue.destination as! DetailsViewController
            destinationVC.gelenMetin = secilenMetin
            destinationVC.gelenId = secilenId
        }
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        // Silme işleminin yapılacağı fonksiyon
        // Silme işlemi aynı zamanda Core Data'dan da yapılacağı için UUID ile ilgili verinin çekilme işleminin aynısını yapıyoruz
        
        if editingStyle == .delete {
            // Silme kodlarının yalnızca silme işlemi gerçekleştiğinde çalışması
            
            // Core Data işlemlerimizi gerçekleştirebilmek için viewContext elde ediyoruz
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            let context = appDelegate.persistentContainer.viewContext
            
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Veriler") // Core Data'daki Veriler Entity'sinde arama yapabilmek için sorgu isteği oluşturuyoruz
            
            let uuidString = idDizisi[indexPath.row].uuidString // if let ile seçilenId'den bir değer ataması yapmadık, indexPath.row ile seçile row'u kullandık, böylece hangi kaydı sileceğimizi belirlemiş oluyoruz. indexPath.row bize satırın konumunu, UUID ise Core Data'daki kaydın kimliğini verir, ikisi farklı şeylerdir !
            
            fetchRequest.predicate = NSPredicate(format: "id = %@", uuidString) // Predicate ile filtreleme işlemini gerçekleştiriyoruz
            
            fetchRequest.returnsObjectsAsFaults = false
                
            // Burada daha önce öğrendiğimiz do-catch, try, fetch() ve for-in yapılarını tekrar kullanıyoruz.
            do {
                let sonuclar = try context.fetch(fetchRequest)
                
                if sonuclar.count > 0 {
                    
                    for sonuc in sonuclar as! [NSManagedObject] {
                        
                        // UUID kontrolü ve context.delete()
                        if let id = sonuc.value(forKey: "id") as? UUID {
                            // Core Data'dan bulduğumuz kaydın id Attribute'unu alıyoruz.
                            
                            if id == idDizisi[indexPath.row] {
                                //Core Data'dan aldığımız UUID ile kullanıcının seçtiği satırın UUID'sini karşılaştırıyoruz, eğer eşleşiyorsa doğru kaydı bulmuşuz demektir.
                                
                                context.delete(sonuc) // Core Data'daki kaydı silmek için kullandığımız metot.
                                
                                // Swift dizilerinden verileri silme
                                idDizisi.remove(at: indexPath.row)
                                metinDizisi.remove(at: indexPath.row)
                                
                                self.tableView.reloadData() // Dizilerimizden ilgili elemanları çıkardık. Şimdi TableView'ın güncel dizileri okuyarak kendisini yenilemesini istiyoruz.
                                
                                do {
                                    try context.save() // Context içerisinde yaptığımız değişikliklerin kalıcı olarak saklanmasını sağlıyor.
                                } catch {
                                    print("Veri silinip yeni context kaydedilirken hata oluştu")
                                }
                                
                                break // for-in döngüsünü sonlandırır, Çünkü UUID ile eşleşen kaydı bulduğumuzda silme işlemini gerçekleştiriyoruz. Artık diğer kayıtları dolaşmamıza gerek yok, örneğin 100 kayıt arasında aradığımız UUID'yi 25. kayıtta bulduysak, kalan 75 kaydı kontrol etmenin anlamı yok, break döngüyü bitirir.
                                
                            }
                        }
                        
                    }
                    
                }
                
            } catch {
                print("Silme işlemi için veri çekilirken hata oluştu")
            }
            
        }
        
    }

}


