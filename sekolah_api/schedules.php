<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    if (isset($_GET['teacher_id']) && isset($_GET['class_id'])) {
        $stmt = $pdo->prepare('SELECT s.id, s.subject, s.day, s.start_time, s.end_time, s.class_id, s.teacher_id, c.name class_name, t.full_name teacher_name FROM schedules s JOIN classes c ON s.class_id = c.id JOIN teachers t ON s.teacher_id = t.id WHERE s.teacher_id = :t AND s.class_id = :class_id ORDER BY FIELD(s.day, "Senin","Selasa","Rabu","Kamis","Jumat","Sabtu","Minggu")');
        $stmt->execute(['t' => intval($_GET['teacher_id']), 'class_id' => intval($_GET['class_id'])]);
        $rows = $stmt->fetchAll();
    } else if (isset($_GET['teacher_id'])) {
        $stmt = $pdo->prepare('SELECT s.id, s.subject, s.day, s.start_time, s.end_time, s.class_id, s.teacher_id, c.name class_name, t.full_name teacher_name FROM schedules s JOIN classes c ON s.class_id = c.id JOIN teachers t ON s.teacher_id = t.id WHERE s.teacher_id = :t ORDER BY FIELD(s.day, "Senin","Selasa","Rabu","Kamis","Jumat","Sabtu","Minggu")');
        $stmt->execute(['t' => intval($_GET['teacher_id'])]);
        $rows = $stmt->fetchAll();
    } else if (isset($_GET['class_id'])) {
        $stmt = $pdo->prepare('SELECT s.id, s.subject, s.day, s.start_time, s.end_time, s.class_id, s.teacher_id, c.name class_name, t.full_name teacher_name FROM schedules s JOIN classes c ON s.class_id = c.id JOIN teachers t ON s.teacher_id = t.id WHERE s.class_id = :class_id ORDER BY FIELD(s.day, "Senin","Selasa","Rabu","Kamis","Jumat","Sabtu","Minggu")');
        $stmt->execute(['class_id' => intval($_GET['class_id'])]);
        $rows = $stmt->fetchAll();
    } else {
        $stmt = $pdo->query('SELECT s.id, s.subject, s.day, s.start_time, s.end_time, s.class_id, s.teacher_id, c.name class_name, t.full_name teacher_name FROM schedules s JOIN classes c ON s.class_id = c.id JOIN teachers t ON s.teacher_id = t.id ORDER BY FIELD(s.day, "Senin","Selasa","Rabu","Kamis","Jumat","Sabtu","Minggu")');
        $rows = $stmt->fetchAll();
    }
    // cast numeric fields
    $rows = array_map(function($r){ if (isset($r['id'])) $r['id'] = (int)$r['id']; if (isset($r['class_id'])) $r['class_id'] = $r['class_id'] !== null ? (int)$r['class_id'] : null; if (isset($r['teacher_id'])) $r['teacher_id'] = $r['teacher_id'] !== null ? (int)$r['teacher_id'] : null; return $r; }, $rows);
    json($rows);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if ($method === 'POST') {
    foreach (['subject','class_id','teacher_id','day','start_time','end_time'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }
    $stmt = $pdo->prepare('INSERT INTO schedules (subject, class_id, teacher_id, day, start_time, end_time) VALUES (:subject,:class_id,:teacher_id,:day,:start_time,:end_time)');
    $stmt->execute(['subject'=>$input['subject'],'class_id'=>$input['class_id'],'teacher_id'=>$input['teacher_id'],'day'=>$input['day'],'start_time'=>$input['start_time'],'end_time'=>$input['end_time']]);
    json(['id'=>(int)$pdo->lastInsertId()]);
    exit;
}

if ($method === 'PUT') {
    if (!isset($input['id'])) { http_response_code(400); json(['error'=>'Missing id']); exit; }
    $params = ['id'=>$input['id']];
    $set = [];
    foreach (['subject','class_id','teacher_id','day','start_time','end_time'] as $f) {
        if (isset($input[$f])) { $set[] = "$f = :$f"; $params[$f] = $input[$f]; }
    }
    if (empty($set)) { json(['ok'=>true]); exit; }
    $sql = 'UPDATE schedules SET '.implode(',', $set).' WHERE id = :id';
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    json(['ok'=>true]);
    exit;
}

if ($method === 'DELETE') {
    if (!isset($_GET['id'])) { http_response_code(400); json(['error'=>'Missing id']); exit; }
    $stmt = $pdo->prepare('DELETE FROM schedules WHERE id = :id');
    $stmt->execute(['id'=>intval($_GET['id'])]);
    json(['ok'=>true]);
    exit;
}

http_response_code(405); json(['error'=>'Method not allowed']);
?>