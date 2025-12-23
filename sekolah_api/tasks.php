<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

// ensure table exists
$pdo->exec("CREATE TABLE IF NOT EXISTS tasks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    teacher_id INT NOT NULL,
    class_id INT NOT NULL,
    subject VARCHAR(255) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    deadline DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

if ($method === 'GET') {
    // optional filters: teacher_id, class_id
    $sql = 'SELECT t.id, t.teacher_id, t.class_id, t.subject, t.title, t.description, t.deadline, t.created_at, c.name as class_name FROM tasks t LEFT JOIN classes c ON t.class_id = c.id';
    $conds = [];
    $params = [];
    if (isset($_GET['teacher_id'])) { $conds[] = 'teacher_id = :teacher_id'; $params['teacher_id'] = intval($_GET['teacher_id']); }
    if (isset($_GET['class_id'])) { $conds[] = 'class_id = :class_id'; $params['class_id'] = intval($_GET['class_id']); }
    if (!empty($conds)) $sql .= ' WHERE '.implode(' AND ', $conds);
    $sql .= ' ORDER BY deadline DESC, created_at DESC';
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll();
    $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; if (isset($r['teacher_id'])) $r['teacher_id'] = (int)$r['teacher_id']; if (isset($r['class_id'])) $r['class_id'] = (int)$r['class_id']; return $r; }, $rows);
    json($rows);
    exit;
}

if ($method === 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    foreach (['teacher_id','class_id','subject','title','description','deadline'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }
    $stmt = $pdo->prepare('INSERT INTO tasks (teacher_id, class_id, subject, title, description, deadline) VALUES (:teacher_id, :class_id, :subject, :title, :description, :deadline)');
    $stmt->execute(['teacher_id'=>intval($input['teacher_id']),'class_id'=>intval($input['class_id']),'subject'=>$input['subject'],'title'=>$input['title'],'description'=>$input['description'],'deadline'=>$input['deadline']]);
    json(['id' => (int)$pdo->lastInsertId()]);
    exit;
}

http_response_code(405); json(['error' => 'Method not allowed']);
?>