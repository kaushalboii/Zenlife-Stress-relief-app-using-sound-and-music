<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once('config.php');
header('Content-Type: application/json');

// Check for required POST field
if (!isset($_POST['email_or_number'])) {
    http_response_code(400);
    echo json_encode(['error' => 'Missing required field: email_or_number']);
    exit;
}

$email_or_number = trim($_POST['email_or_number']);

try {
    // Check if the user exists
    $stmt = $conn->prepare("SELECT id FROM users WHERE email_or_number = :email_or_number LIMIT 1");
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user) {
        http_response_code(404);
        echo json_encode(['error' => 'User not found.']);
        exit;
    }

    // Delete the user
    $delete = $conn->prepare("DELETE FROM users WHERE id = :id");
    $delete->bindParam(':id', $user['id']);
    $delete->execute();

    echo json_encode([
        'success' => true,
        'message' => 'User account deleted successfully.'
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
}
?>
