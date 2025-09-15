<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once('config.php');
header('Content-Type: application/json');

// Safely define constants only if not already defined
if (!defined('UPLOAD_PROFILE_IMAGES_DIR')) {
    define('UPLOAD_PROFILE_IMAGES_DIR', 'uploads/profile_images/');
}
if (!defined('MAX_PROFILE_IMAGE_SIZE')) {
    define('MAX_PROFILE_IMAGE_SIZE', 5 * 1024 * 1024); // 5 MB
}
if (!defined('ALLOWED_PROFILE_IMAGE_TYPES')) {
    define('ALLOWED_PROFILE_IMAGE_TYPES', ['jpg', 'jpeg', 'png', 'webp']);
}

// Check for required inputs
if (!isset($_POST['email_or_number']) || !isset($_FILES['profile_image'])) {
    http_response_code(400);
    echo json_encode(['error' => 'Missing required fields: email_or_number or profile_image']);
    exit;
}

$email_or_number = trim($_POST['email_or_number']);
$imageFile = $_FILES['profile_image'];

// Validate image extension
$imageExt = strtolower(pathinfo($imageFile['name'], PATHINFO_EXTENSION));
if (!in_array($imageExt, ALLOWED_PROFILE_IMAGE_TYPES)) {
    http_response_code(400);
    echo json_encode(['error' => 'Only JPG, JPEG, PNG, or WEBP images are allowed.']);
    exit;
}

// Validate image size
if ($imageFile['size'] > MAX_PROFILE_IMAGE_SIZE) {
    http_response_code(400);
    echo json_encode(['error' => 'Image exceeds 5MB size limit.']);
    exit;
}

try {
    // Fetch user info from database
    $stmt = $conn->prepare("SELECT id, profile_image FROM users WHERE email_or_number = :email_or_number");
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user) {
        http_response_code(404);
        echo json_encode(['error' => 'User not found.']);
        exit;
    }

    // Delete existing image if present
    if (!empty($user['profile_image'])) {
        $oldPath = UPLOAD_PROFILE_IMAGES_DIR . $user['profile_image'];
        if (file_exists($oldPath)) {
            unlink($oldPath);
        }
    }

    // Ensure upload directory exists
    if (!file_exists(UPLOAD_PROFILE_IMAGES_DIR)) {
        mkdir(UPLOAD_PROFILE_IMAGES_DIR, 0777, true);
    }

    // Generate new image name and path
    $newImageName = $user['id'] . '_' . time() . '.' . $imageExt;
    $uploadPath = UPLOAD_PROFILE_IMAGES_DIR . $newImageName;

    // Move uploaded file
    if (!move_uploaded_file($imageFile['tmp_name'], $uploadPath)) {
        http_response_code(500);
        echo json_encode(['error' => 'Failed to upload image.']);
        exit;
    }

    // Update user record with new profile image
    $stmt = $conn->prepare("UPDATE users SET profile_image = :profile_image WHERE id = :id");
    $stmt->bindParam(':profile_image', $newImageName);
    $stmt->bindParam(':id', $user['id']);
    $stmt->execute();

    echo json_encode([
        'success' => true,
        'message' => 'Profile image uploaded successfully.',
        'profile_image' => $newImageName
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
    exit;
}
