<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);

header("Content-Type: application/json");

include 'config.php'; // assumes $conn is a PDO connection

if (!isset($_GET['email_or_number'])) {
    echo json_encode(["error" => "Missing parameter"]);
    exit;
}

$emailOrNumber = $_GET['email_or_number'];

try {
    $stmt = $conn->prepare("SELECT * FROM users WHERE email_or_number = :value LIMIT 1");
    $stmt->bindParam(':value', $emailOrNumber);
    $stmt->execute();

    if ($stmt->rowCount() > 0) {
        echo json_encode(["exists" => true]);
    } else {
        echo json_encode(["exists" => false]);
    }

} catch (PDOException $e) {
    echo json_encode(["error" => $e->getMessage()]);
}
?>
