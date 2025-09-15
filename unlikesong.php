<?php
require_once('config.php');
header('Content-Type: application/json');

// Check request method
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['error' => 'Invalid request method. Use POST.']);
    exit;
}

// Check required inputs
if (!isset($_POST['name']) || !isset($_POST['song_name'])) {
    echo json_encode(['error' => 'User name and song name are required.']);
    exit;
}

$name = trim($_POST['name']);
$songName = trim($_POST['song_name']);

// Check if the like exists
$stmt = $conn->prepare("SELECT * FROM user_liked_songs WHERE name = :name AND song_name = :song_name");
$stmt->bindParam(':name', $name);
$stmt->bindParam(':song_name', $songName);
$stmt->execute();

if ($stmt->rowCount() === 0) {
    echo json_encode(['error' => 'Like does not exist.']);
    exit;
}

// Delete the liked song
$deleteStmt = $conn->prepare("DELETE FROM user_liked_songs WHERE name = :name AND song_name = :song_name");
$deleteStmt->bindParam(':name', $name);
$deleteStmt->bindParam(':song_name', $songName);

if ($deleteStmt->execute()) {
    echo json_encode(['success' => true, 'message' => 'Song unliked successfully.']);
} else {
    echo json_encode(['error' => 'Failed to unlike the song.']);
}
?>
