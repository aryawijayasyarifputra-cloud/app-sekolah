<?php
require 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
if ($method === 'GET') {
    $stmt = $pdo->query('SELECT id, name, created_at FROM classes ORDER BY name');
    $rows = $stmt->fetchAll();
    // cast id to int
    $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; return $r; }, $rows);
    json($rows);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if ($method === 'POST') {
    if (!isset($input['name'])) { http_response_code(400); json(['error' => 'Missing name']); exit; }
    $stmt = $pdo->prepare('INSERT INTO classes (name) VALUES (:name)');
    $stmt->execute(['name' => $input['name']]);
    json(['id' => (int)$pdo->lastInsertId(), 'name' => $input['name']]);
    exit;
}

if ($method === 'PUT') {
    if (!isset($input['id'], $input['name'])) { http_response_code(400); json(['error' => 'Missing id or name']); exit; }
    $stmt = $pdo->prepare('UPDATE classes SET name = :name WHERE id = :id');
    $stmt->execute(['name' => $input['name'], 'id' => $input['id']]);
    json(['id' => $input['id'], 'name' => $input['name']]);
    exit;
}

if ($method === 'DELETE') {
    // expects ?id=...
    $id = isset($_GET['id']) ? intval($_GET['id']) : null;
    if (!$id) { http_response_code(400); json(['error' => 'Missing id']); exit; }
    $stmt = $pdo->prepare('DELETE FROM classes WHERE id = :id');
    $stmt->execute(['id' => $id]);
    json(['ok' => true]);
    exit;
}

http_response_code(405);
json(['error' => 'Method not allowed']);
?>