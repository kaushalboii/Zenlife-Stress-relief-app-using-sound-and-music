<?php
header("Content-Type: application/json");
require 'config.php'; // DB connection

if (
    !isset($_POST['email_or_number']) ||
    !isset($_POST['password'])
) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "error" => "Missing email/number or password"
    ]);
    exit;
}

$email_or_number = $_POST['email_or_number'];
$password = $_POST['password'];

try {
    $sql = "SELECT * FROM admin WHERE email_or_number = :email_or_number LIMIT 1";
    $stmt = $conn->prepare($sql);
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->execute();
    $admin = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($admin && $admin['password'] === $password) {
        // Admin authenticated
        echo json_encode([
            "status" => true,
            "message" => "Admin login successful"
        ]);
    } else {
        http_response_code(401);
        echo json_encode([
            "status" => false,
            "error" => "Invalid email/number or password"
        ]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "status" => false,
        "error" => "Database error: " . $e->getMessage()
    ]);
}
