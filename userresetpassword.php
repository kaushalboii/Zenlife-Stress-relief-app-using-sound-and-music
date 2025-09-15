<?php
header("Content-Type: application/json");
require 'config.php'; // DB config

// Validate required fields
if (!isset($_POST['email_or_number']) || !isset($_POST['password'])) {
    http_response_code(400);
    echo json_encode(["status" => false, "message" => "Missing required fields"]);
    exit;
}

$email_or_number = $_POST['email_or_number'];
$newPassword = $_POST['password'];

try {
    // Check if user exists
    $sql = "SELECT password FROM users WHERE email_or_number = :email_or_number";
    $stmt = $conn->prepare($sql);
    $stmt->bindParam(':email_or_number', $email_or_number);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        http_response_code(404);
        echo json_encode(["status" => false, "message" => "User not found"]);
        exit;
    }

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($user['password'] === $newPassword) {
        echo json_encode([
            "status" => false,
            "message" => "New password is the same as the current password. Please choose a different one."
        ]);
        exit;
    }

    // Update password
    $updateSql = "UPDATE users SET password = :password WHERE email_or_number = :email_or_number";
    $updateStmt = $conn->prepare($updateSql);
    $updateStmt->bindParam(':password', $newPassword);
    $updateStmt->bindParam(':email_or_number', $email_or_number);

    if ($updateStmt->execute()) {
        echo json_encode(["status" => true, "message" => "Password reset successful"]);
    } else {
        http_response_code(500);
        echo json_encode(["status" => false, "message" => "Password reset failed"]);
    }

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["status" => false, "message" => "Error: " . $e->getMessage()]);
}
