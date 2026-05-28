//
//  ContentViewswift.swift
//  HFamilyRecog
//
//  Created by Jai Sung NOH on 5/25/25.
//
import SwiftUI
import AVFoundation

#if os(iOS)
import UIKit

extension UIDevice {
    static var idiom: UIUserInterfaceIdiom {
        UIDevice.current.userInterfaceIdiom
    }
}
#endif

// 배경음악 매니저
final class BackgroundMusicManager {
    static let shared = BackgroundMusicManager()
    private var player: AVAudioPlayer?
    
    func playBackgroundMusic(track: String) {
        guard let url = Bundle.main.url(forResource: track, withExtension: "mp3") else {
            print("Resource not found: \(track).mp3")
            return
        }
        do {
            player?.stop()
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1
            player?.volume = 0.04
            player?.prepareToPlay()
            player?.play()
        } catch {
            print("Failed to initialize player", error)
        }
    }
    func stopBackgroundMusic() {
        player?.stop()
        player = nil
    }
}

// 퀴즈 뷰모델 (오디오 델리게이트 포함)
class QuizViewModel: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var currentMembers: [String] = []
    @Published var correctAnswer = ""
    @Published var score = 0
    @Published var showResult = false
    @Published var isCorrect = false
    @Published var isPlayingAudio = false // 정답/오답 효과음 재생 중
    @Published var isQuestionAudioPlaying = false // 문제(질문) 음성 재생 중

    private let allMembers =
    [
     /*   "1trashbox",
        "2camera",
        "3cleaner",
        "4coffee",
        "5fan",
        "6fish",
        "7flower",
        "8glasses",
        "9guitar",
        "10hanger",
        "11headphone",
        "12noodle",
        "13piano",
        "14tomato",
        "15watch",*/
        "16pigeon",
        "17keyboard",
        "18banana",
        "19speaker",
        "20fireesxtingusher",
        "21helmet",
        "22chair",
        "23mask",
        "24battery",
        "25calendar",
        "26CD",
        "27telephone",
        "28backpack",
        "29eraser",
        "30tree",
        "31bendingmachine",
        "32turntable",
        "33bike",
        "34mic",
        "35ballpen",
        "36mouse"
        
   
        
    ]
    private var soundPlayer: AVAudioPlayer?
    private var questionPlayer: AVAudioPlayer?
    
    override init() {
        super.init()
        loadNewQuestion()
    }
    
    func loadNewQuestion() {
        currentMembers = Array(allMembers.shuffled().prefix(4))
        correctAnswer = currentMembers.randomElement()!
        playQuestionSound(named: correctAnswer)
    }
    
    func checkAnswer(_ member: String) {
        isCorrect = member == correctAnswer
        score += isCorrect ? 10 : -5
        playSound(named: isCorrect ? "correctAnswer" : "wrongAnswer")
        showResult = true
    }
    
    // 정답/오답 효과음
    func playSound(named: String) {
        soundPlayer?.stop()
        soundPlayer = nil
        
        guard let url = Bundle.main.url(forResource: named, withExtension: "mp3") else {
            print("Audio file not found: \(named).mp3")
            return
        }
        do {
            soundPlayer = try AVAudioPlayer(contentsOf: url)
            soundPlayer?.delegate = self
            soundPlayer?.prepareToPlay()
            soundPlayer?.play()
            isPlayingAudio = true
        } catch {
            print("Error playing sound: \(error)")
            isPlayingAudio = false
        }
    }
    
    // 문제(질문) 음성
    func playQuestionSound(named: String) {
        questionPlayer?.stop()
        questionPlayer = nil
        
        guard let url = Bundle.main.url(forResource: named, withExtension: "mp3") else {
            print("Question audio file not found: \(named).mp3")
            return
        }
        do {
            questionPlayer = try AVAudioPlayer(contentsOf: url)
            questionPlayer?.delegate = self
            questionPlayer?.prepareToPlay()
            questionPlayer?.play()
            isQuestionAudioPlaying = true
        } catch {
            print("Error playing question sound: \(error)")
            isQuestionAudioPlaying = false
        }
    }
    
    // AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if player === soundPlayer {
            isPlayingAudio = false
        }
        if player === questionPlayer {
            isQuestionAudioPlaying = false
        }
    }
}

// 메인 뷰
struct ContentView: View {
    @StateObject private var viewModel = QuizViewModel()
    @Namespace private var animation
    
    var body: some View {
        ZStack {
            if !viewModel.showResult {
                VStack {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ForEach(viewModel.currentMembers, id: \.self) { member in
                            Image(member)
                                .resizable()
                                .scaledToFill()
                                #if os(iOS)
                                .frame(width: UIDevice.idiom == .phone ? 150 : 300,
                                       height: UIDevice.idiom == .phone ? 150 : 300)
                                #elseif os(macOS)
                                .frame(width: 300, height: 300)
                                #endif
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .matchedGeometryEffect(id: member, in: animation)
                                .onTapGesture {
                                    if !viewModel.isQuestionAudioPlaying {
                                        viewModel.checkAnswer(member)
                                    }
                                }
                              //  .opacity(viewModel.isQuestionAudioPlaying ? 0.5 : 1.0)
                                .allowsHitTesting(!viewModel.isQuestionAudioPlaying)
                        }
                    }
                    .padding()
                }
            }
            
            if viewModel.showResult {
                ResultView(viewModel: viewModel, animation: animation)
            }
        }
        .onAppear {
            BackgroundMusicManager.shared.playBackgroundMusic(track: "WaltzForYou")
        }
        .onDisappear {
            BackgroundMusicManager.shared.stopBackgroundMusic()
        }
    }
}

// 결과 뷰
struct ResultView: View {
    @ObservedObject var viewModel: QuizViewModel
    var animation: Namespace.ID
    @State private var trigger = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8).ignoresSafeArea()
            
            VStack(spacing: 30) {
                Image(viewModel.isCorrect ? "correctAnswer" : "wrongAnswer")
                    .resizable()
                    .scaledToFit()
                    #if os(iOS)
                    .frame(width: UIDevice.idiom == .phone ? 250 : 400,
                           height: UIDevice.idiom == .phone ? 250 : 400)
                    #elseif os(macOS)
                    .frame(width: 400, height: 400)
                    #endif
                
                Button(action: {
                    if !viewModel.isPlayingAudio {
                        trigger.toggle()
                        withAnimation(.spring()) {
                            viewModel.showResult = false
                            viewModel.loadNewQuestion()
                        }
                    }
                }) {
                    Image("blueButton")
                        .resizable()
                        #if os(iOS)
                        .frame(width: UIDevice.idiom == .phone ? 100 : 200,
                               height: UIDevice.idiom == .phone ? 100 : 200)
                        #elseif os(macOS)
                        .frame(width: 200, height: 200)
                        #endif
                }
                .disabled(viewModel.isPlayingAudio)
                .opacity(viewModel.isPlayingAudio ? 0.5 : 1.0)
            }
        }
        #if os(iOS)
        .sensoryFeedback(.impact(weight: .medium), trigger: trigger)
        #endif
    }
}
