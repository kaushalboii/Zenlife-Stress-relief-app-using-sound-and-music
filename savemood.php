<?php
// Show errors (only for development)
ini_set('display_errors', 1);
error_reporting(E_ALL);

// Set response as JSON
header("Content-Type: application/json");

// Read raw POST input
$raw = file_get_contents("php://input");

// Decode JSON
$data = json_decode($raw, true);

// Check if decoding worked
if (!$data) {
    echo json_encode([
        "success" => false,
        "message" => "Invalid JSON. Raw received: $raw"
    ]);
    exit;
}

// Extract data
$email = isset($data['email_or_number']) ? $data['email_or_number'] : '';
$mood = isset($data['mood']) ? $data['mood'] : '';

if (empty($email) || empty($mood)) {
    echo json_encode([
        "success" => false,
        "message" => "Missing email or mood"
    ]);
    exit;
}

// Save to file (or DB)
$folder = "moods/";
if (!file_exists($folder)) {
    mkdir($folder, 0777, true); // Create folder if not exists
}

$sanitizedEmail = preg_replace("/[^a-zA-Z0-9]/", "_", $email);
$filename = $folder . $sanitizedEmail . ".txt";
$content = "Email/Number: $email\nMood: $mood\nSaved at: " . date("Y-m-d H:i:s") . "\n";

file_put_contents($filename, $content);

echo json_encode([
    "success" => true,
    "message" => "Mood saved successfully"
]);
