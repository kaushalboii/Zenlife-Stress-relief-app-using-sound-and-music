<?php
header('Content-Type: application/json');
require_once 'config.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'POST') {
    $input = json_decode(file_get_contents("php://input"), true);
    if (!is_array($input)) $input = $_POST;

    $name = isset($input['name']) ? trim($input['name']) : null;
    $song_name = isset($input['song_name']) ? trim($input['song_name']) : null;
    $path = isset($input['path']) ? trim($input['path']) : null;
    $playlist = isset($input['playlist_name']) ? trim($input['playlist_name']) : null;

    if (!$name || !$song_name || !$path) {
        echo json_encode(['error' => 'Missing required fields: name, song_name, path']);
        exit;
    }

    // Ensure user exists
    $userCheck = $conn->prepare("SELECT * FROM users WHERE name = :name");
    $userCheck->bindParam(':name', $name);
    $userCheck->execute();
    if ($userCheck->rowCount() === 0) {
        echo json_encode(['error' => 'User not found']);
        exit;
    }

    // Upsert current song
    $stmt = $conn->prepare("
        INSERT INTO current_song (name, song_name, path, playlist_name)
        VALUES (:name, :song_name, :path, :playlist_name)
        ON DUPLICATE KEY UPDATE
            song_name = :song_name_update,
            path = :path_update,
            playlist_name = :playlist_update
    ");
    $stmt->bindParam(':name', $name);
    $stmt->bindParam(':song_name', $song_name);
    $stmt->bindParam(':path', $path);
    $stmt->bindParam(':playlist_name', $playlist);
    $stmt->bindParam(':song_name_update', $song_name);
    $stmt->bindParam(':path_update', $path);
    $stmt->bindParam(':playlist_update', $playlist);
    $stmt->execute();

    echo json_encode([
        'success' => true,
        'message' => 'Current song updated',
        'name' => $name,
        'song_name' => $song_name,
        'playlist_name' => $playlist
    ]);

} elseif ($method === 'GET') {
    $name = isset($_GET['name']) ? trim($_GET['name']) : null;
    if (!$name) {
        echo json_encode(['error' => 'Missing required field: name']);
        exit;
    }

    $stmt = $conn->prepare("SELECT * FROM current_song WHERE name = :name");
    $stmt->bindParam(':name', $name);
    $stmt->execute();
    $song = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($song) {
        echo json_encode(['success' => true, 'current_song' => $song]);
    } else {
        echo json_encode(['success' => false, 'message' => 'No current song set for this user']);
    }
} else {
    echo json_encode(['error' => 'Invalid request method']);
}
?>
