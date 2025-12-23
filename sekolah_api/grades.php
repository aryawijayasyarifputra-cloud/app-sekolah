<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

// Ensure table exists
$pdo->exec("CREATE TABLE IF NOT EXISTS grades (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    teacher_id INT NOT NULL,
    class_id INT NOT NULL,
    subject VARCHAR(255) NOT NULL,
    uts INT NULL,
    uas INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_grade (student_id, class_id, subject)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

if ($method === 'GET') {
    // GET requires class_id and subject
    if (!isset($_GET['class_id']) || !isset($_GET['subject'])) {
        http_response_code(400); json(['error' => 'Missing class_id or subject']); exit;
    }
    $class_id = intval($_GET['class_id']);
    $subject = $_GET['subject'];
    $stmt = $pdo->prepare('SELECT s.id as student_id, s.full_name, g.uts, g.uas FROM students s LEFT JOIN grades g ON g.student_id = s.id AND g.class_id = :class_id AND g.subject = :subject WHERE s.class_id = :class_id ORDER BY s.full_name');
    $stmt->execute(['class_id'=>$class_id, 'subject'=>$subject]);
    $rows = $stmt->fetchAll();
    // cast ints
    $rows = array_map(function($r){ if (isset($r['student_id'])) $r['student_id'] = (int)$r['student_id']; if (isset($r['uts'])) $r['uts'] = $r['uts'] !== null ? (int)$r['uts'] : null; if (isset($r['uas'])) $r['uas'] = $r['uas'] !== null ? (int)$r['uas'] : null; return $r; }, $rows);
    json($rows);
    exit;
}

if ($method === 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    foreach (['class_id','teacher_id','subject','records'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }
    $class_id = intval($input['class_id']);
    $teacher_id = intval($input['teacher_id']);
    $subject = $input['subject'];
    $records = $input['records'];
    $stmt = $pdo->prepare('INSERT INTO grades (student_id, teacher_id, class_id, subject, uts, uas) VALUES (:student_id, :teacher_id, :class_id, :subject, :uts, :uas) ON DUPLICATE KEY UPDATE uts = VALUES(uts), uas = VALUES(uas), updated_at = CURRENT_TIMESTAMP, teacher_id = VALUES(teacher_id), class_id = VALUES(class_id)');
    $pdo->beginTransaction();
    try {
        foreach ($records as $r) {
            $sid = intval($r['student_id']);
            $uts = isset($r['uts']) && $r['uts'] !== '' ? intval($r['uts']) : null;
            $uas = isset($r['uas']) && $r['uas'] !== '' ? intval($r['uas']) : null;
            $stmt->execute(['student_id'=>$sid,'teacher_id'=>$teacher_id,'class_id'=>$class_id,'subject'=>$subject,'uts'=>$uts,'uas'=>$uas]);
        }
        $pdo->commit();
        json(['ok'=>true]);
        exit;
    } catch (Exception $e) {
        $pdo->rollBack();
        http_response_code(500); json(['error' => $e->getMessage()]); exit;
    }
}

http_response_code(405); json(['error' => 'Method not allowed']);
?>