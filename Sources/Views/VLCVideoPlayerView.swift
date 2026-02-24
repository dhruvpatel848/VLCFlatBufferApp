import SwiftUI
import MobileVLCKit

struct VLCVideoPlayerView: UIViewRepresentable {
    
    @ObservedObject var viewModel: PlayerViewModel
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        
        // Initialize VLC media player component
        let player = VLCMediaPlayer()
        
        // Ensure proper memory management by letting the context coordinator hold a reference,
        // or explicitly managing the lifecycle. Here we assign to our coordinator.
        context.coordinator.mediaPlayer = player
        
        // Provide the drawable to VLC (the UIView where frames are rendered)
        player.drawable = view
        
        // Bind engine adapter
        viewModel.mediaPlayer = context.coordinator
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // If needed, handle view-level updates on layout or orientation change.
        // MobileVLCKit drawable rendering usually handles orientations seamlessly if the uiView scales correctly.
        uiView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }
    
    // The Coordinator holds the reference to VLCMediaPlayer.
    // This allows it to conform to MediaPlayerEngine and be injected into the ViewModel safely.
    class Coordinator: NSObject, MediaPlayerEngine, VLCMediaPlayerDelegate {
        var mediaPlayer: VLCMediaPlayer?
        weak var viewModel: PlayerViewModel?
        
        init(viewModel: PlayerViewModel) {
            self.viewModel = viewModel
        }
        
        func play() {
            mediaPlayer?.play()
        }
        
        func pause() {
            mediaPlayer?.pause()
        }
        
        func stop() {
            mediaPlayer?.stop()
        }
        
        func seek(to position: Float) {
            // MobileVLCKit scales position from 0.0 to 1.0
            mediaPlayer?.position = position
        }
        
        func setMedia(url: URL) {
            let media = VLCMedia(url: url)
            mediaPlayer?.media = media
        }
        
        // Ensure proper cleanup to prevent memory leaks with VLC.
        deinit {
            mediaPlayer?.stop()
            mediaPlayer?.drawable = nil
            mediaPlayer = nil
        }
    }
}
