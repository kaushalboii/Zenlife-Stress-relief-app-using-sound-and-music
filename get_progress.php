<?php
// Enable error reporting for debugging (disable in production)
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

// Set response type
header('Content-Type: application/json');

// Include database config
require 'config.php';

// Get 'name' from query string
$name = $_GET['name'] ?? '';

if (empty($name)) {
    echo json_encode([
        "success" => false,
        "message" => "Missing 'name' parameter"
    ]);
    exit();
}

try {
    // Fetch data from stress_survey table
    $stmt = $conn->prepare("SELECT * FROM stress_survey WHERE name = :name ORDER BY submitted_at DESC");
    $stmt->bindParam(':name', $name, PDO::PARAM_STR);
    $stmt->execute();

    if ($stmt->rowCount() > 0) {
        $entries = $stmt->fetchAll(PDO::FETCH_ASSOC);
        echo json_encode([
            "success" => true,
            "entries" => $entries
        ]);
    } else {
        echo json_encode([
            "success" => false,
            "message" => "No entries found for user '$name'"
        ]);
    }
} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Database query failed",
        "error" => $e->getMessage()
    ]);
}
?>
