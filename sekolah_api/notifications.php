<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    // Optional filter by target (e.g., ?target=guru or ?target=siswa)
    if (isset($_GET['target'])) {
        $stmt = $pdo->prepare('SELECT id, title, description, target, created_at FROM notifications WHERE target = :target ORDER BY created_at DESC');
        $stmt->execute(['target' => $_GET['target']]);
    } else {
        $stmt = $pdo->query('SELECT id, title, description, target, created_at FROM notifications ORDER BY created_at DESC');
    }
    $rows = $stmt->fetchAll();
    // cast id
    $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; return $r; }, $rows);
    json($rows);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if ($method === 'POST') {
    foreach (['title','description','target'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }

    // ensure notifications table exists
    $pdo->exec("CREATE TABLE IF NOT EXISTS notifications (
        id INT AUTO_INCREMENT PRIMARY KEY,
        title VARCHAR(255) NOT NULL,
        description TEXT NOT NULL,
        target VARCHAR(50) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

    $stmt = $pdo->prepare('INSERT INTO notifications (title, description, target) VALUES (:title, :description, :target)');
    $stmt->execute(['title'=>$input['title'],'description'=>$input['description'],'target'=>$input['target']]);
    json(['id' => (int)$pdo->lastInsertId()]);
    exit;
}

http_response_code(405); json(['error' => 'Method not allowed']);
?>