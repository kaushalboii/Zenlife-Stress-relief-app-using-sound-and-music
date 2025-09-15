<?php
require_once('config.php');
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    echo json_encode(['error' => 'Invalid request method. Use GET.']);
    exit;
}

$name = trim($_GET['name'] ?? '');

if (empty($name)) {
    echo json_encode(['error' => 'User name is required.']);
    exit;
}

// Fetch liked songs for the user
$stmt = $conn->prepare("SELECT song_name, path FROM user_liked_songs WHERE name = :name");
$stmt->bindParam(':name', $name);
$stmt->execute();
$songs = $stmt->fetchAll(PDO::FETCH_ASSOC);

if (empty($songs)) {
    echo json_encode(['success' => false, 'message' => 'No liked songs found for this user.']);
} else {
    echo json_encode(['success' => true, 'liked_songs' => $songs]);
}
?>
