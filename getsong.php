<?php
require_once('config.php');
header('Content-Type: application/json');

// Check if song_name is passed as a GET parameter
if (!isset($_GET['song_name']) || trim($_GET['song_name']) === '') {
    echo json_encode(['error' => 'song_name is required']);
    exit;
}

$songName = trim($_GET['song_name']);

try {
    // Query the song based on song_name
    $stmt = $conn->prepare("SELECT * FROM music_uploads WHERE song_name = :song_name");
    $stmt->bindParam(':song_name', $songName);
    $stmt->execute();

    $song = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($song) {
        echo json_encode([
            'success' => true,
            'song' => [
                'song_name' => $song['song_name'],
                'playlist_name' => $song['playlist_name'],
                'audio_file' => 'music_uploads/' . $song['path'],
                'image_file' => 'music_images/' . $song['image_path']
            ]
        ]);
    } else {
        echo json_encode(['success' => false, 'message' => 'Song not found.']);
    }
} catch (PDOException $e) {
    echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
}
