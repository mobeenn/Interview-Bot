import SwiftUI

struct ResultsView: View {
    let correctAnswers: Int
    let wrongAnswers: Int
    
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        VStack {
            Text("Interview Completed! 🎉")
                .font(.custom("AvenirNext-Bold", size: 36))
                .foregroundColor(.purple)
                .padding()

            Text("Correct Answers: \(correctAnswers)")
                .font(.title2)
                .foregroundColor(.green)
                .padding()

            Text("Incorrect Answers: \(wrongAnswers)")
                .font(.title2)
                .foregroundColor(.red)
                .padding()

            if correctAnswers >= 4 {
                Text("Great job! You performed well. 🚀")
                    .font(.title2)
                    .foregroundColor(.green)
                    .padding()
            } else {
                Text("Keep practicing! 📚")
                    .font(.title2)
                    .foregroundColor(.orange)
                    .padding()
            }

            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Text("Back to Home")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(radius: 10)
            }
            .padding(.top, 20)
        }
        .padding()
        .background(
            LinearGradient(gradient: Gradient(colors: [.blue, .purple]),
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)
        )
    }
}


