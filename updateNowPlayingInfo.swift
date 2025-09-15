//
//  updateNowPlayingInfo.swift
//  Zenlife
//

import MediaPlayer
import UIKit

func updateNowPlayingInfo(track: AudioTrack) {
    let manager = NowPlayingManager.shared
    
    let artwork = MPMediaItemArtwork(boundsSize: CGSize(width: 300, height: 300)) { _ in
        if let url = URL(string: "\(ServiceApi.baseURL)/uploads/images/\(track.image)"),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            return image
        }
        return UIImage()
    }
    
    MPNowPlayingInfoCenter.default().nowPlayingInfo = [
        MPMediaItemPropertyTitle: track.title,
        MPMediaItemPropertyArtist: manager.currentArtist,
        MPMediaItemPropertyArtwork: artwork,
        MPNowPlayingInfoPropertyPlaybackRate: manager.isPlaying ? 1.0 : 0.0,
        MPNowPlayingInfoPropertyElapsedPlaybackTime: manager.currentProgress,
        MPMediaItemPropertyPlaybackDuration: manager.trackDuration
    ]
}
