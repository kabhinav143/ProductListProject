import UIKit
import FirebaseCore
import FirebaseAuth
import GoogleSignIn

class ViewController: UIViewController {

    @IBOutlet weak var signInButton: GIDSignInButton!
    @IBOutlet weak var signOutButton: UIButton!


    override func viewDidLoad() {
        super.viewDidLoad()
        updateUI()
    }

    func updateUI() {
        if let user = Auth.auth().currentUser {

            signInButton.isHidden = true
            signOutButton.isHidden = false
        } else {
          
            signInButton.isHidden = false
            signOutButton.isHidden = true
        }
    }

    @IBAction func signInTapped(_ sender: Any) {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        let config = GIDConfiguration(clientID: clientID)

        // ✅ Correct API for new GoogleSignIn
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { [weak self] result, error in
            if let error = error {
                print("Google Sign-In failed: \(error.localizedDescription)")
                return
            }

            guard
                let user = result?.user,
                let idToken = user.idToken?.tokenString
            else {
                print("Google authentication data missing")
                return
            }

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: user.accessToken.tokenString
            )

            Auth.auth().signIn(with: credential) { result, error in
                if let error = error {
                    print("Firebase sign-in failed: \(error.localizedDescription)")
                    return
                }

                self?.updateUI()
                print("Google user signed in: \(result?.user.displayName ?? "No Name")")
            }
        }
    }

    @IBAction func signOutTapped(_ sender: Any) {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
            updateUI()
            print("User signed out")
        } catch {
            print("Sign out failed: \(error.localizedDescription)")
        }
    }
}
