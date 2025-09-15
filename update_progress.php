    <?php
    // Include your existing config file
    require 'config.php';

    // Read raw POST input
    $inputJSON = file_get_contents('php://input');
    $input = json_decode($inputJSON, true);

    // Check if all required fields are provided
    if (
        isset($input['name']) &&
        isset($input['stress_level']) &&
        isset($input['sleep_quality']) &&
        isset($input['tension_level']) &&
        isset($input['energy_level']) &&
        isset($input['stress_source'])
    ) {
        // Sanitize input
        $name = htmlspecialchars(trim($input['name']));
        $stressLevel = htmlspecialchars(trim($input['stress_level']));
        $sleepQuality = htmlspecialchars(trim($input['sleep_quality']));
        $tensionLevel = htmlspecialchars(trim($input['tension_level']));
        $energyLevel = htmlspecialchars(trim($input['energy_level']));
        $stressSource = htmlspecialchars(trim($input['stress_source']));
        $timestamp = date("Y-m-d H:i:s");

        try {
            // Create table if it doesn't exist
            $createTableSQL = "
                CREATE TABLE IF NOT EXISTS stress_survey (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    name VARCHAR(100) NOT NULL,
                    stress_level VARCHAR(50),
                    sleep_quality VARCHAR(50),
                    tension_level VARCHAR(50),
                    energy_level VARCHAR(50),
                    stress_source VARCHAR(50),
                    submitted_at DATETIME DEFAULT CURRENT_TIMESTAMP
                ) CHARACTER SET utf8mb4;
            ";
            $conn->exec($createTableSQL);

            // Insert the data
            $stmt = $conn->prepare("INSERT INTO stress_survey 
                (name, stress_level, sleep_quality, tension_level, energy_level, stress_source, submitted_at)
                VALUES 
                (:name, :stress_level, :sleep_quality, :tension_level, :energy_level, :stress_source, :submitted_at)");

            $stmt->execute([
                ':name' => $name,
                ':stress_level' => $stressLevel,
                ':sleep_quality' => $sleepQuality,
                ':tension_level' => $tensionLevel,
                ':energy_level' => $energyLevel,
                ':stress_source' => $stressSource,
                ':submitted_at' => $timestamp
            ]);

            echo json_encode(["success" => true, "message" => "Survey submitted successfully"]);
        } catch (PDOException $e) {
            echo json_encode(["success" => false, "error" => "Database error: " . $e->getMessage()]);
        }
    } else {
        echo json_encode(["success" => false, "error" => "Incomplete data provided"]);
    }
    ?>
