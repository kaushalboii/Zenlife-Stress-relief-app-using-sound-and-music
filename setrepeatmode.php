<?php
header('Content-Type: application/json');
require_once 'config.php';

// Detect request method
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'POST') {
    // Read raw JSON input
    $rawInput = file_get_contents("php://input");
    $data = json_decode($rawInput, true);

    // Fallback to form-data
    if (!is_array($data)) {
        $data = $_POST;
    }

    // Extract values
    $name = isset($data['name']) ? trim($data['name']) : null;
    $playlist = isset($data['playlist_name']) ? trim($data['playlist_name']) : null;
    $repeat = isset($data['repeat_enabled']) ? $data['repeat_enabled'] : null;

    // Validate inputs
    if ($name === null || $playlist === null || $repeat === null) {
        echo json_encode([
            'error' => 'Missing required fields: name, playlist_name, repeat_enabled'
        ]);
        exit;
    }

    // Convert repeat flag to boolean
    $repeatEnabled = filter_var($repeat, FILTER_VALIDATE_BOOLEAN);

    // Check if user exists
    $checkUser = $conn->prepare("SELECT * FROM users WHERE name = :name");
    $checkUser->bindParam(':name', $name);
    $checkUser->execute();

    if ($checkUser->rowCount() === 0) {
        echo json_encode(['error' => 'User not found']);
        exit;
    }

    // Upsert repeat mode for playlist
    $stmt = $conn->prepare("
        INSERT INTO repeat_playlist (name, playlist_name, repeat_enabled)
        VALUES (:name, :playlist_name, :repeat_enabled)
        ON DUPLICATE KEY UPDATE repeat_enabled = :repeat_enabled_update
    ");
    $stmt->bindParam(':name', $name);
    $stmt->bindParam(':playlist_name', $playlist);
    $stmt->bindParam(':repeat_enabled', $repeatEnabled, PDO::PARAM_BOOL);
    $stmt->bindParam(':repeat_enabled_update', $repeatEnabled, PDO::PARAM_BOOL);

    try {
        $stmt->execute();
        echo json_encode([
            'success' => true,
            'name' => $name,
            'playlist' => $playlist,
            'repeat_enabled' => $repeatEnabled,
            'message' => "Repeat mode " . ($repeatEnabled ? "enabled" : "disabled") . " for playlist '$playlist'."
        ]);
    } catch (PDOException $e) {
        echo json_encode(['error' => 'Database error: ' . $e->getMessage()]);
    }
} elseif ($method === 'GET') {
    // GET request - retrieve repeat status
    $name = isset($_GET['name']) ? trim($_GET['name']) : null;
    $playlist = isset($_GET['playlist_name']) ? trim($_GET['playlist_name']) : null;

    if ($name === null || $playlist === null) {
        echo json_encode([
            'error' => 'Missing required fields: name, playlist_name'
        ]);
        exit;
    }

    $stmt = $conn->prepare("SELECT repeat_enabled FROM repeat_playlist WHERE name = :name AND playlist_name = :playlist");
    $stmt->bindParam(':name', $name);
    $stmt->bindParam(':playlist', $playlist);
    $stmt->execute();

    if ($stmt->rowCount() === 0) {
        echo json_encode(['repeat_enabled' => false, 'message' => 'No repeat mode found.']);
    } else {
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        echo json_encode([
            'repeat_enabled' => (bool)$row['repeat_enabled'],
            'name' => $name,
            'playlist' => $playlist,
            'message' => 'Repeat mode fetched successfully.'
        ]);
    }
} else {
    echo json_encode(['error' => 'Invalid request method. Use POST or GET.']);
    exit;
}
