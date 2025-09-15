<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once('config.php');
header('Content-Type: application/json');

// Check if required fields are sent
if (
    !isset($_POST['email_or_number']) ||
    !isset($_POST['name'])
) {
    http_response_code(400);
    echo json_encode(['error' => 'Missing required fields: email_or_number or name']);
    exit;
}

$email_or_number = trim($_POST['email_or_number']);
$newName = trim($_POST['name']);

// Validate name
if (empty($newName)) {
    http_response_code(400);
    echo json_encode(['error' => 'Name cannot be empty.']);
    exit;
}

try {
    // Check if user exists
    $stmt = $conn->prepare("SELECT id FROM users WHERE email_or_number = :email_or_number LIMIT 1");
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user) {
        http_response_code(404);
        echo json_encode(['error' => 'User not found.']);
        exit;
    }

    // Update user's name
    $stmt = $conn->prepare("UPDATE users SET name = :name WHERE id = :user_id");
    $stmt->bindParam(':name', $newName);
    $stmt->bindParam(':user_id', $user['id']);
    $stmt->execute();

    echo json_encode([
        'success' => true,
        'message' => 'Username updated successfully.',
        'name' => $newName
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
    exit;
}
?>
