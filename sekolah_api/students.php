<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    // optional ?id= or ?username or ?class_id
    if (isset($_GET['id'])) {
        $stmt = $pdo->prepare('SELECT s.*, c.name as class_name FROM students s LEFT JOIN classes c ON s.class_id = c.id WHERE s.id = :id');
        $stmt->execute(['id' => intval($_GET['id'])]);
        $row = $stmt->fetch();
        if ($row) {
            // cast numeric fields
            if (isset($row['id'])) $row['id'] = (int)$row['id'];
            if (isset($row['class_id'])) $row['class_id'] = $row['class_id'] !== null ? (int)$row['class_id'] : null;
        }
        json($row ?: []);
        exit;
    }
    if (isset($_GET['class_id'])) {
        $stmt = $pdo->prepare('SELECT s.id, s.full_name, s.nisn, s.username, s.class_id, c.name as class_name FROM students s LEFT JOIN classes c ON s.class_id = c.id WHERE s.class_id = :class_id ORDER BY s.full_name');
        $stmt->execute(['class_id' => intval($_GET['class_id'])]);
        $rows = $stmt->fetchAll();
        $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; if (isset($r['class_id'])) $r['class_id'] = $r['class_id'] !== null ? (int)$r['class_id'] : null; return $r; }, $rows);
        json($rows);
        exit;
    }
    $stmt = $pdo->query('SELECT s.id, s.full_name, s.nisn, s.username, s.class_id, c.name as class_name FROM students s LEFT JOIN classes c ON s.class_id = c.id ORDER BY s.full_name');
    $rows = $stmt->fetchAll();
    // cast numeric fields
    $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; if (isset($r['class_id'])) $r['class_id'] = $r['class_id'] !== null ? (int)$r['class_id'] : null; return $r; }, $rows);
    json($rows);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if ($method === 'POST') {
    // create student
    foreach (['full_name','nisn','username','password','class_id'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }
    $pw = password_hash($input['password'], PASSWORD_BCRYPT);
    $stmt = $pdo->prepare('INSERT INTO students (full_name, class_id, nisn, username, password_hash) VALUES (:fn,:class,:nisn,:username,:pw)');
    $stmt->execute(['fn'=>$input['full_name'],'class'=>($input['class_id']?:null),'nisn'=>$input['nisn'],'username'=>$input['username'],'pw'=>$pw]);
    json(['id'=>(int)$pdo->lastInsertId()]);
    exit;
}

if ($method === 'PUT') {
    // update student
    if (!isset($input['id'])) { http_response_code(400); json(['error'=>'Missing id']); exit; }
    $params = ['id'=>$input['id']];
    $set = [];
    if (isset($input['full_name'])) { $set[] = 'full_name = :full_name'; $params['full_name'] = $input['full_name']; }
    if (array_key_exists('class_id', $input)) { $set[] = 'class_id = :class_id'; $params['class_id'] = $input['class_id']; }
    if (isset($input['nisn'])) { $set[] = 'nisn = :nisn'; $params['nisn'] = $input['nisn']; }
    if (isset($input['username'])) { $set[] = 'username = :username'; $params['username'] = $input['username']; }
    if (isset($input['password'])) { $set[] = 'password_hash = :password_hash'; $params['password_hash'] = password_hash($input['password'], PASSWORD_BCRYPT); }
    if (empty($set)) { json(['ok'=>true]); exit; }
    $sql = 'UPDATE students SET '.implode(',', $set).' WHERE id = :id';
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    json(['ok'=>true]);
    exit;
}

if ($method === 'DELETE') {
    if (!isset($_GET['id'])) { http_response_code(400); json(['error'=>'Missing id']); exit; }
    $stmt = $pdo->prepare('DELETE FROM students WHERE id = :id');
    $stmt->execute(['id'=>intval($_GET['id'])]);
    json(['ok'=>true]);
    exit;
}

http_response_code(405); json(['error'=>'Method not allowed']);
?>