<?php
header("Content-Type: application/json");
require 'config.php';

// Check if all fields are provided
if (
    !isset($_POST['name']) ||
    !isset($_POST['email_or_number']) ||
    !isset($_POST['password'])
) {
    http_response_code(400);
    echo json_encode(["status" => false, "error" => "Missing required fields"]);
    exit;
}

$name = trim($_POST['name']);
$email_or_number = trim($_POST['email_or_number']);
$password = trim($_POST['password']); // Plaintext password as requested

// Validate email or 10-digit number
if (!filter_var($email_or_number, FILTER_VALIDATE_EMAIL)) {
    if (!preg_match('/^[0-9]{10}$/', $email_or_number)) {
        http_response_code(400);
        echo json_encode([
            "status" => false,
            "error" => "Invalid email or mobile number"
        ]);
        exit;
    }
}

// Check if user already exists
try {
    $checkStmt = $conn->prepare("SELECT id FROM users WHERE email_or_number = :email_or_number");
    $checkStmt->bindParam(':email_or_number', $email_or_number);
    $checkStmt->execute();

    if ($checkStmt->rowCount() > 0) {
        echo json_encode(["status" => false, "error" => "User already exists"]);
        exit;
    }

    // Insert new user
    $stmt = $conn->prepare("INSERT INTO users (name, email_or_number, password) 
                            VALUES (:name, :email_or_number, :password)");
    $stmt->bindParam(':name', $name);
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->bindParam(':password', $password); // no hash as per request

    if ($stmt->execute()) {
        echo json_encode(["status" => true, "message" => "Signup successful"]);
    } else {
        http_response_code(500);
        echo json_encode(["status" => false, "error" => "Signup failed"]);
    }

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => false, "error" => "Database error: " . $e->getMessage()]);
}
?>
