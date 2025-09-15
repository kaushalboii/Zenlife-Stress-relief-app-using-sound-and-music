<?php
header('Content-Type: application/json');
require 'config.php';

if (!isset($_GET['playlist_name']) || trim($_GET['playlist_name']) === '') {
    echo json_encode(['error' => 'playlist_name is required']);
    exit;
}

$playlist_name = trim($_GET['playlist_name']);

try {
    $stmt = $conn->prepare("
        SELECT 
            COALESCE(song_name, 'Untitled') AS title,
            path,
            COALESCE(image_path, 'placeholder.jpg') AS image
        FROM music_uploads
        WHERE LOWER(playlist_name) = LOWER(:playlist_name)
    ");
    $stmt->bindParam(':playlist_name', $playlist_name);
    $stmt->execute();
    $songs = $stmt->fetchAll(PDO::FETCH_ASSOC);

    if (empty($songs)) {
        echo json_encode([
            'success' => false,
            'message' => "No songs found for playlist '$playlist_name'"
        ]);
    } else {
        echo json_encode([
            'success' => true,
            'playlist_name' => $playlist_name,
            'songs' => $songs
        ]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
}
?>
