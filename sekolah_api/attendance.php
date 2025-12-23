<?php
require 'db.php';
$method = $_SERVER['REQUEST_METHOD'];

// Ensure table exists - wrapped in try/catch to avoid fatal errors during initial setup
try {
    $pdo->exec("CREATE TABLE IF NOT EXISTS attendances (
        id INT AUTO_INCREMENT PRIMARY KEY,
        student_id INT NOT NULL,
        teacher_id INT NOT NULL,
        class_id INT NOT NULL,
        subject VARCHAR(255) NOT NULL,
        date DATE NOT NULL,
        status CHAR(1) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY u_student_date_subject (student_id, date, subject),
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
        FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE CASCADE,
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");
} catch (Exception $e) {
    // ignore table creation errors (e.g., referenced tables not yet created)
} 

if ($method === 'GET') {
    // GET attendance for class / subject / date (date default today)
    $class_id = isset($_GET['class_id']) ? intval($_GET['class_id']) : null;
    $subject = isset($_GET['subject']) ? $_GET['subject'] : null;
    $date = isset($_GET['date']) ? $_GET['date'] : date('Y-m-d');

    if (!$class_id || !$subject) { http_response_code(400); json(['error' => 'Missing class_id or subject']); exit; }

    $stmt = $pdo->prepare('SELECT s.id as student_id, s.full_name, a.status FROM students s LEFT JOIN attendances a ON a.student_id = s.id AND a.date = :date AND a.subject = :subject WHERE s.class_id = :class_id ORDER BY s.full_name');
    $stmt->execute(['date' => $date, 'subject' => $subject, 'class_id' => $class_id]);
    $rows = $stmt->fetchAll();
    // cast student_id
    $rows = array_map(function($r){ if (isset($r['student_id'])) $r['student_id'] = (int)$r['student_id']; return $r; }, $rows);
    json($rows);
    exit;
}

if ($method === 'POST') {
    // body: { date: 'YYYY-MM-DD', subject: '...', class_id: X, teacher_id: Y, records: [{student_id:..., status:'H'},{...}] }
    $input = json_decode(file_get_contents('php://input'), true);
    foreach (['date','subject','class_id','teacher_id','records'] as $f) if (!isset($input[$f])) { http_response_code(400); json(['error' => "Missing $f"]); exit; }

    $date = $input['date'];
    $subject = $input['subject'];
    $class_id = intval($input['class_id']);
    $teacher_id = intval($input['teacher_id']);
    $records = $input['records'];
    if (!is_array($records) || count($records) === 0) { http_response_code(400); json(['error' => 'records must be a non-empty array']); exit; }

    $pdo->beginTransaction();
    try {
        $stmt = $pdo->prepare('INSERT INTO attendances (student_id, teacher_id, class_id, subject, date, status) VALUES (:student_id,:teacher_id,:class_id,:subject,:date,:status) ON DUPLICATE KEY UPDATE status = VALUES(status), updated_at = CURRENT_TIMESTAMP, teacher_id = VALUES(teacher_id), class_id = VALUES(class_id)');
        foreach ($records as $r) {
            if (!isset($r['student_id']) || !isset($r['status'])) continue;
            $stmt->execute(['student_id'=>intval($r['student_id']),'teacher_id'=>$teacher_id,'class_id'=>$class_id,'subject'=>$subject,'date'=>$date,'status'=>substr($r['status'],0,1)]);
        }
        $pdo->commit();
        json(['ok' => true]);
        exit;
    } catch (Exception $e) {
        $pdo->rollBack();
        http_response_code(500);
        json(['error' => $e->getMessage()]);
        exit;
    }
}

http_response_code(405); json(['error' => 'Method not allowed']);
?>