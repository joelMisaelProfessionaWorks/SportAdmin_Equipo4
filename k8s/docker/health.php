<?php
header('Content-Type: application/json');

$host = getenv('DB_HOST') ?: 'mysql-service';
$dbname = getenv('DB_NAME') ?: 'club_leon';
$db_user = getenv('DB_USER') ?: 'root';
$db_pass = getenv('DB_PASS') !== false ? getenv('DB_PASS') : 'admin';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $db_user, $db_pass, [
        PDO::ATTR_TIMEOUT => 3,
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    ]);
    $pdo->query('SELECT 1');
    http_response_code(200);
    echo json_encode(['status' => 'ok', 'service' => 'club-leon-backend', 'db' => 'connected']);
} catch (PDOException $e) {
    http_response_code(503);
    echo json_encode(['status' => 'error', 'service' => 'club-leon-backend', 'db' => 'disconnected']);
}
?>
