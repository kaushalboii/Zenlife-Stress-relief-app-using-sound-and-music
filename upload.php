<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once('config.php');
header('Content-Type: application/json');

// Check request method
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['error' => 'Invalid request method. Use POST.']);
    exit;
}

// Validate form data
if (
    !isset($_FILES['music']) || 
    !isset($_FILES['image']) || 
    !isset($_POST['playlist_name']) || 
    !isset($_POST['song_name'])
) {
    echo json_encode(['error' => 'Missing file(s) or required fields in request.']);
    exit;
}

$musicFile = $_FILES['music'];
$imageFile = $_FILES['image'];
$playlistName = trim($_POST['playlist_name']);
$songName = trim($_POST['song_name']);

// Validate song name input
if ($songName === '') {
    echo json_encode(['error' => 'Song name cannot be empty.']);
    exit;
}

// Validate music file
$musicExt = strtolower(pathinfo($musicFile['name'], PATHINFO_EXTENSION));
if (!in_array($musicExt, ALLOWED_AUDIO_TYPES)) {
    echo json_encode(['error' => 'Only MP3 files are allowed.']);
    exit;
}
if ($musicFile['size'] > MAX_FILE_SIZE) {
    echo json_encode(['error' => 'Music file exceeds size limit.']);
    exit;
}

// Calculate hash of the uploaded music file (before moving it)
$musicFileHash = hash_file('sha256', $musicFile['tmp_name']);

// Check for duplicates
$stmt = $conn->prepare("SELECT id FROM music_uploads WHERE file_hash = :file_hash");
$stmt->bindParam(':file_hash', $musicFileHash);
$stmt->execute();
if ($stmt->rowCount() > 0) {
    echo json_encode(['error' => 'This audio file already exists in the system.']);
    exit;
}

// Validate image file
$imageExt = strtolower(pathinfo($imageFile['name'], PATHINFO_EXTENSION));
if (!in_array($imageExt, ALLOWED_IMAGE_TYPES)) {
    echo json_encode(['error' => 'Only JPG, JPEG, PNG, or WEBP images are allowed.']);
    exit;
}

// Ensure upload folders exist
if (!file_exists(UPLOAD_SONGS_DIR)) mkdir(UPLOAD_SONGS_DIR, 0777, true);
if (!file_exists(UPLOAD_IMAGES_DIR)) mkdir(UPLOAD_IMAGES_DIR, 0777, true);

// Generate unique file names
$timestamp = time();
$musicName = $timestamp . '_' . basename($musicFile['name']);
$imageName = $timestamp . '_' . basename($imageFile['name']);

$musicPath = UPLOAD_SONGS_DIR . $musicName;
$imagePath = UPLOAD_IMAGES_DIR . $imageName;

// Move uploaded files
if (!move_uploaded_file($musicFile['tmp_name'], $musicPath)) {
    echo json_encode(['error' => 'Failed to move music file.']);
    exit;
}
if (!move_uploaded_file($imageFile['tmp_name'], $imagePath)) {
    echo json_encode(['error' => 'Failed to move image file.']);
    exit;
}

// Save to DB
try {
    $stmt = $conn->prepare("INSERT INTO music_uploads (path, song_name, playlist_name, image_path, file_hash)
                            VALUES (:path, :song_name, :playlist_name, :image_path, :file_hash)");
    $stmt->bindParam(':path', $musicName);
    $stmt->bindParam(':song_name', $songName);
    $stmt->bindParam(':playlist_name', $playlistName);
    $stmt->bindParam(':image_path', $imageName);
    $stmt->bindParam(':file_hash', $musicFileHash);
    $stmt->execute();

    echo json_encode([
        'success' => true,
        'message' => 'MP3 and image uploaded successfully.',
        'filename' => $musicName,
        'song_name' => $songName,
        'image' => $imageName
    ]);
} catch (PDOException $e) {
    echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
}
?>
