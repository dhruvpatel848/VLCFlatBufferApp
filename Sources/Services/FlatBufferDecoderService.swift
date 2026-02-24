import Foundation
import FlatBuffers

/// A service to decode binary FlatBuffer data into our native Swift model.
class FlatBufferDecoderService {
    
    enum DecoderError: Error {
        case fileNotFound
        case invalidData
    }
    
    /// Decodes a flatbuffer binary file containing a `VideoItem` from the specified URL.
    /// - Parameter fileURL: The local URL points to the `.bin` flatbuffer file.
    /// - Returns: A decoded `MediaApp.VideoItem`
    func decodeVideoItem(from fileURL: URL) throws -> MediaApp.VideoItem {
        guard let data = try? Data(contentsOf: fileURL) else {
            throw DecoderError.fileNotFound
        }
        
        let byteBuffer = ByteBuffer(data: data)
        let videoItem = MediaApp.VideoItem.getRootAsVideoItem(bb: byteBuffer)
        return videoItem
    }
    
    /// Alternatively decodes directly from `Data`
    func decodeVideoItem(from data: Data) throws -> MediaApp.VideoItem {
        let byteBuffer = ByteBuffer(data: data)
        return MediaApp.VideoItem.getRootAsVideoItem(bb: byteBuffer)
    }
}
