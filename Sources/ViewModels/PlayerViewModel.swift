import Foundation
import SwiftUI
import Combine

/// Protocol outlining the expected capabilities of the player engine
protocol MediaPlayerEngine {
    func play()
    func pause()
    func stop()
    func seek(to position: Float)
    func setMedia(url: URL)
}

class PlayerViewModel: ObservableObject {
    
    @Published var currentTitle: String = "Loading..."
    @Published var isPlaying: Bool = false
    @Published var duration: Int64 = 0
    
    private let decoderService: FlatBufferDecoderService
    
    // Abstracting our mediaPlayer from direct view access
    var mediaPlayer: MediaPlayerEngine?
    
    init(decoderService: FlatBufferDecoderService = FlatBufferDecoderService()) {
        self.decoderService = decoderService
    }
    
    /// Loads a video configuration from a flatbuffer URL.
    /// In a real world app, this could be downloaded or loaded from bundle.
    func loadVideo(from flatBufferLocalURL: URL) {
        do {
            let item = try decoderService.decodeVideoItem(from: flatBufferLocalURL)
            DispatchQueue.main.async {
                self.currentTitle = item.title ?? "Unknown Video"
                self.duration = item.duration
                if let urlString = item.url, let mediaURL = URL(string: urlString) {
                    self.mediaPlayer?.setMedia(url: mediaURL)
                }
            }
        } catch {
            print("Failed to decode FlatBuffer data: \(error)")
            DispatchQueue.main.async {
                self.currentTitle = "Error Loading video"
            }
        }
    }
    
    // Player Controls
    
    func togglePlayPause() {
        if isPlaying {
            mediaPlayer?.pause()
            isPlaying = false
        } else {
            mediaPlayer?.play()
            isPlaying = true
        }
    }
    
    func stop() {
        mediaPlayer?.stop()
        isPlaying = false
    }
    
    func seek(to position: Float) {
        // Position expects a value between 0.0 and 1.0 representing playback percentage
        mediaPlayer?.seek(to: position)
    }
}
