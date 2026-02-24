import SwiftUI

struct PlayerView: View {
    
    @StateObject var viewModel = PlayerViewModel()
    @State private var seekProgress: Float = 0.0
    
    var body: some View {
        VStack {
            Text(viewModel.currentTitle)
                .font(.headline)
                .padding()
            
            // The Video Renderer
            VLCVideoPlayerView(viewModel: viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
                // Layout for both orientation is handled by `.infinity` flexibility in SwiftUI
            
            // Basic Controls
            VStack {
                HStack {
                    Text("0:00") // Start time
                    Slider(value: $seekProgress, in: 0.0...1.0) { editing in
                        if !editing {
                            viewModel.seek(to: seekProgress)
                        }
                    }
                    Text(formatDuration(ms: viewModel.duration)) // Total Time
                }
                .padding(.horizontal)
                
                HStack(spacing: 40) {
                    Button(action: {
                        viewModel.togglePlayPause()
                    }) {
                        Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                            .resizable()
                            .frame(width: 40, height: 40)
                    }
                    
                    Button(action: {
                        viewModel.stop()
                    }) {
                        Image(systemName: "stop.fill")
                            .resizable()
                            .frame(width: 40, height: 40)
                    }
                }
                .padding()
            }
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
            .padding()
        }
        .onAppear {
            // For testing, provide a bundled dummy URL or actual FlatBuffer path.
            if let testPath = Bundle.main.url(forResource: "sample", withExtension: "bin") {
                viewModel.loadVideo(from: testPath)
            }
        }
    }
    
    private func formatDuration(ms: Int64) -> String {
        guard ms > 0 else { return "0:00" }
        let totalSeconds = ms / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
