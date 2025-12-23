<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    if (isset($_GET['id'])) {
        $stmt = $pdo->prepare('SELECT t.*, c.name as wali_class, t.wali_class_id FROM teachers t LEFT JOIN classes c ON t.wali_class_id = c.id WHERE t.id = :id');
        $stmt->execute(['id' => intval($_GET['id'])]);
        $row = $stmt->fetch();
        if ($row) {
            if (isset($row['id'])) $row['id'] = (int)$row['id'];
            if (isset($row['wali_class_id'])) $row['wali_class_id'] = $row['wali_class_id'] !== null ? (int)$row['wali_class_id'] : null;
        }
        json($row ?: []);
        exit;
    }
    $stmt = $pdo->query('SELECT t.id, t.full_name, t.nuptk, t.username, t.wali_class_id, c.name as wali_class FROM teachers t LEFT JOIN classes c ON t.wali_class_id = c.id ORDER BY t.full_name');
    $rows = $stmt->fetchAll();
    $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; if (isset($r['wali_class_id'])) $r['wali_class_id'] = $r['wali_class_id'] !== null ? (int)$r['wali_class_id'] : null; return $r; }, $rows);
    json($rows);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if ($method === 'POST') {
    foreach (['full_name','nuptk','username','password'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }
    $pw = password_hash($input['password'], PASSWORD_BCRYPT);
    $stmt = $pdo->prepare('INSERT INTO teachers (full_name, nuptk, wali_class_id, username, password_hash) VALUES (:fn,:nuptk,:wali,:username,:pw)');
    $stmt->execute(['fn'=>$input['full_name'],'nuptk'=>$input['nuptk'],'wali'=>($input['wali_class_id']?:null),'username'=>$input['username'],'pw'=>$pw]);
    json(['id'=>(int)$pdo->lastInsertId()]);
    exit;
}

if ($method === 'PUT') {
    if (!isset($input['id'])) { http_response_code(400); json(['error'=>'Missing id']); exit; }
    $params = ['id'=>$input['id']];
    $set = [];
    if (isset($input['full_name'])) { $set[] = 'full_name = :full_name'; $params['full_name'] = $input['full_name']; }
    if (isset($input['nuptk'])) { $set[] = 'nuptk = :nuptk'; $params['nuptk'] = $input['nuptk']; }
    if (array_key_exists('wali_class_id', $input)) { $set[] = 'wali_class_id = :wali_class_id'; $params['wali_class_id'] = $input['wali_class_id']; }
    if (isset($input['username'])) { $set[] = 'username = :username'; $params['username'] = $input['username']; }
    if (isset($input['password'])) { $set[] = 'password_hash = :password_hash'; $params['password_hash'] = password_hash($input['password'], PASSWORD_BCRYPT); }
    if (empty($set)) { json(['ok'=>true]); exit; }
    $sql = 'UPDATE teachers SET '.implode(',', $set).' WHERE id = :id';
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    json(['ok'=>true]);
    exit;
}

if ($method === 'DELETE') {
    if (!isset($_GET['id'])) { http_response_code(400); json(['error'=>'Missing id']); exit; }
    $stmt = $pdo->prepare('DELETE FROM teachers WHERE id = :id');
    $stmt->execute(['id'=>intval($_GET['id'])]);
    json(['ok'=>true]);
    exit;
}

http_response_code(405); json(['error'=>'Method not allowed']);
?>