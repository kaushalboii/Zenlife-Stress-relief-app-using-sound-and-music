<?php
// Database configuration
$host = "localhost";
$username = "root";
$password = "";
$dbname = "zen";

define('UPLOAD_SONGS_DIR', 'uploads/sounds/');
define('UPLOAD_IMAGES_DIR', 'uploads/images/');
define('MAX_FILE_SIZE', 15 * 1024 * 1024);  // 15MB
define('ALLOWED_AUDIO_TYPES', ['mp3']);
define('ALLOWED_IMAGE_TYPES', ['jpg', 'jpeg', 'png', 'webp']);

// Add profile image specific constants
define('UPLOAD_PROFILE_IMAGES_DIR', 'uploads/profile_images/');
define('MAX_PROFILE_IMAGE_SIZE', 5 * 1024 * 1024);  // 5MB
define('ALLOWED_PROFILE_IMAGE_TYPES', ['jpg', 'jpeg', 'png', 'webp']);

// Database connection with charset
try {
    $conn = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch(PDOException $e) {
    echo json_encode(['error' => 'Database connection failed: ' . $e->getMessage()]);
    exit;
}
?>
