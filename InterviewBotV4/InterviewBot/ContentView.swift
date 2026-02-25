import SwiftUI

struct ContentView: View {
    @State private var selectedSubject: String = "Computer Networks"
    @State private var navigateToQuestions = false
    let subjects = ["Computer Networks", "Object Oriented Programming"]
    
    var body: some View {
        NavigationView {
            VStack {
                Spacer() // Push the content towards the middle
                
                // Title Text
                Text("Select a Subject")
                    .font(.custom("AvenirNext-Bold", size: 30))
                    .foregroundColor(.white)
                    .padding(.top, 50)
                
                // Picker for selecting a subject
                Picker("Subjects", selection: $selectedSubject) {
                    ForEach(subjects, id: \.self) { subject in
                        Text(subject)
                            .font(.custom("AvenirNext-Regular", size: 20))
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .padding()
                .background(Color.white.opacity(0.8))
                .cornerRadius(10)
                .padding(.horizontal, 30)
                
                Spacer() // Push the button towards the bottom
                
                // Button to submit subject and start interview
                Button(action: sendSubjectToServer) {
                    Text("Start Interview")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
                
                // Navigation Link to Questions View
                NavigationLink(destination: QuestionView(), isActive: $navigateToQuestions) {
                    EmptyView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // Make sure the VStack takes up all the space
            .background(
                LinearGradient(gradient: Gradient(colors: [.purple, .blue]), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .edgesIgnoringSafeArea(.all) // Background gradient spans the entire screen
            )
        }
        // Remove the StackNavigationViewStyle for macOS, it's not required
    }
    
    func sendSubjectToServer() {
        guard let url = URL(string: "http://127.0.0.1:5000/subject") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["subject": selectedSubject]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                DispatchQueue.main.async {
                    navigateToQuestions = true
                }
            }
        }.resume()
    }
}
