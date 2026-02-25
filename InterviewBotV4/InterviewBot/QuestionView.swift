import SwiftUI
import AVFoundation
import Speech

struct QuestionView: View {
    @State private var question: String = "Loading question..."
    @State private var answer: String = ""
    @State private var currentIndex: Int = 0
    @State private var correctAnswers = 0
    @State private var wrongAnswers = 0
    @State private var answerResult: String? = nil
    @State private var navigateToResults = false
    @State private var isRecording = false

    @State private var request: SFSpeechAudioBufferRecognitionRequest?
    @State private var recognitionTask: SFSpeechRecognitionTask?

    let totalQuestions = 5
    let synthesizer = AVSpeechSynthesizer()
    let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    let audioEngine = AVAudioEngine()

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [.blue, .purple]), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .edgesIgnoringSafeArea(.all)

                VStack {
                    Text("Question \(currentIndex + 1) / \(totalQuestions)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    if let result = answerResult {
                        Text(result)
                            .font(.title)
                            .foregroundColor(result == "Correct" ? .green : .red)
                            .padding()
                    }

                    Text(question)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                        .onAppear {
                            speak(text: question)
                        }

                    TextField("Your Answer", text: $answer)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(10)
                        .padding(.horizontal, 20)

                    HStack {
                        Button(action: {
                            isRecording ? stopListening() : startListening()
                        }) {
                            Text(isRecording ? "Stop Recording" : "🎤 Speak Answer")
                                .fontWeight(.bold)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(isRecording ? Color.red : Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(15)
                                .shadow(radius: 5)
                        }
                        .padding(.horizontal, 10)

                        Button(action: submitAnswer) {
                            Text("Submit")
                                .fontWeight(.bold)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(15)
                                .shadow(radius: 5)
                        }
                        .padding(.horizontal, 10)
                    }

                    Button(action: {
                        answer = ""
                    }) {
                        Text("Clear")
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.gray)
                            .cornerRadius(15)
                            .shadow(radius: 5)
                    }
                    .padding(.top, 20)

                    NavigationLink(destination: ResultsView(correctAnswers: correctAnswers, wrongAnswers: wrongAnswers),
                                   isActive: $navigateToResults) {
                        EmptyView()
                    }
                }
            }
            .onAppear {
                fetchQuestion()
            }
        }
    }

    private func fetchQuestion() {
        guard let url = URL(string: "http://127.0.0.1:5000/question/\(currentIndex)") else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: String],
               let fetchedQuestion = json["question"] {
                DispatchQueue.main.async {
                    stopListening()
                    answer = ""
                    answerResult = nil
                    synthesizer.stopSpeaking(at: .immediate)
                    question = fetchedQuestion
                    speak(text: question)
                }
            } else {
                DispatchQueue.main.async {
                    navigateToResults = true
                }
            }
        }.resume()
    }

    private func submitAnswer() {
        guard let url = URL(string: "http://127.0.0.1:5000/answer") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = ["question": question, "answer": answer]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: String],
               let result = json["result"] {

                DispatchQueue.main.async {
                    synthesizer.stopSpeaking(at: .immediate)
                    answerResult = result
                    speak(text: result)

                    if result == "Correct" {
                        correctAnswers += 1
                    } else {
                        wrongAnswers += 1
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        if currentIndex < totalQuestions - 1 {
                            currentIndex += 1
                            answer = ""
                            fetchQuestion()
                        } else {
                            navigateToResults = true
                        }
                    }
                }
            }
        }.resume()
    }

    private func speak(text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(utterance)
    }

    private func startListening() {
        if SFSpeechRecognizer.authorizationStatus() != .authorized {
            SFSpeechRecognizer.requestAuthorization { status in
                DispatchQueue.main.async {
                    if status == .authorized {
                        startRecording()
                    }
                }
            }
        } else {
            startRecording()
        }
    }

    private func startRecording() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .measurement, options: .defaultToSpeaker)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session error: \(error.localizedDescription)")
            return
        }

        if audioEngine.isRunning {
            stopListening()
        }

        isRecording = true
        answer = ""

        request = SFSpeechAudioBufferRecognitionRequest()
        guard let request = request else { return }

        let node = audioEngine.inputNode
        let recordingFormat = node.outputFormat(forBus: 0)

        node.removeTap(onBus: 0)
        node.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }

        do {
            audioEngine.prepare()
            try audioEngine.start()
        } catch {
            print("Audio Engine error: \(error.localizedDescription)")
            stopListening()
        }

        recognitionTask = speechRecognizer?.recognitionTask(with: request) { result, error in
            if let result = result {
                DispatchQueue.main.async {
                    answer = result.bestTranscription.formattedString
                }
            }
            if error != nil {
                DispatchQueue.main.async {
                    stopListening()
                }
            }
        }
    }

    private func stopListening() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
        isRecording = false
    }
}

