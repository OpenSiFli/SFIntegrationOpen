import UIKit

class OTATypeSelectVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }

    @IBAction func clickNorV1(_ sender: Any) {
        let vc = NorOTAMainVC.init(version: .v1)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func clickNorV2(_ sender: Any) {
        let vc = NorOTAMainVC.init(version: .v2)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func clickNand(_ sender: Any) {
        let vc = NandOTAMainVC.init(nibName: "NandOTAMainVC", bundle: Bundle.main)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
