<?php
header("Content-Type: application/json");
require 'config.php'; // DB connection

// Get raw JSON input
$inputJSON = file_get_contents('php://input');
$input = json_decode($inputJSON, true);

// Fallback to $_POST
if (!is_array($input)) {
    $input = $_POST;
}

if (empty($input['email_or_number']) || empty($input['password'])) {
    http_response_code(400);
    echo json_encode([
        "status" => false,
        "message" => "Missing email/number or password"
    ]);
    exit;
}

$email_or_number = $input['email_or_number'];
$password = $input['password'];

try {
    // Include profile_image and id
    $sql = "SELECT id, name, email_or_number, profile_image FROM users WHERE email_or_number = :email_or_number AND password = :password LIMIT 1";
    $stmt = $conn->prepare($sql);
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->bindParam(':password', $password);
    $stmt->execute();

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($user) {
        echo json_encode([
            "status" => true,
            "name" => $user['name'],
            "email" => $user['email_or_number'],
            "id" => $user['id'],
            "profile_image" => $user['profile_image'] ?? "" // might be null
        ]);
    } else {
        http_response_code(401);
        echo json_encode([
            "status" => false,
            "message" => "Invalid email/number or password"
        ]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "status" => false,
        "message" => "Database error: " . $e->getMessage()
    ]);
}
?>
