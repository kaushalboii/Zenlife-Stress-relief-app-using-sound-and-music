<?php
require_once('config.php');
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['error' => 'Invalid request method. Use POST.']);
    exit;
}

$name = trim($_POST['name'] ?? '');
$song_name = trim($_POST['song_name'] ?? '');

if (empty($name) || empty($song_name)) {
    echo json_encode(['error' => 'User name and song name are required.']);
    exit;
}

// Check if user exists
$userStmt = $conn->prepare("SELECT * FROM users WHERE name = :name");
$userStmt->bindParam(':name', $name);
$userStmt->execute();
if ($userStmt->rowCount() === 0) {
    echo json_encode(['error' => 'User not found.']);
    exit;
}

// Check if song exists
$songStmt = $conn->prepare("SELECT path FROM music_uploads WHERE song_name = :song_name");
$songStmt->bindParam(':song_name', $song_name);
$songStmt->execute();
$song = $songStmt->fetch(PDO::FETCH_ASSOC);

if (!$song) {
    echo json_encode(['error' => 'Song not found.']);
    exit;
}

$path = $song['path'];

// Check if already liked
$likeCheck = $conn->prepare("SELECT * FROM user_liked_songs WHERE name = :name AND song_name = :song_name");
$likeCheck->bindParam(':name', $name);
$likeCheck->bindParam(':song_name', $song_name);
$likeCheck->execute();

if ($likeCheck->rowCount() > 0) {
    echo json_encode(['message' => 'Song already liked by the user.']);
    exit;
}

// Insert into liked songs
$insertStmt = $conn->prepare("INSERT INTO user_liked_songs (name, song_name, path) VALUES (:name, :song_name, :path)");
$insertStmt->bindParam(':name', $name);
$insertStmt->bindParam(':song_name', $song_name);
$insertStmt->bindParam(':path', $path);

if ($insertStmt->execute()) {
    echo json_encode(['success' => true, 'message' => 'Song liked successfully.']);
} else {
    echo json_encode(['error' => 'Failed to like the song.']);
}
?>
