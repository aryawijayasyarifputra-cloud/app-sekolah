<?php
require 'db.php';

// Login endpoint
// POST body: {"username":"...","password":"..."}
$input = json_decode(file_get_contents('php://input'), true);
if (!$input || !isset($input['username']) || !isset($input['password'])) {
    http_response_code(400);
    json(['error' => 'Missing username or password']);
    exit;
}
$username = $input['username'];
$password = $input['password'];

// try students
$stmt = $pdo->prepare('SELECT id, full_name, username, password_hash FROM students WHERE username = :u LIMIT 1');
$stmt->execute(['u' => $username]);
$user = $stmt->fetch();
if ($user) {
    if (password_verify($password, $user['password_hash'])) {
        json(['role' => 'student', 'id' => $user['id'], 'name' => $user['full_name']]);
        exit;
    } else {
        http_response_code(401);
        json(['error' => 'Invalid credentials']);
        exit;
    }
}

// try teachers
$stmt = $pdo->prepare('SELECT id, full_name, username, password_hash FROM teachers WHERE username = :u LIMIT 1');
$stmt->execute(['u' => $username]);
$user = $stmt->fetch();
if ($user) {
    if (password_verify($password, $user['password_hash'])) {
        json(['role' => 'teacher', 'id' => $user['id'], 'name' => $user['full_name']]);
        exit;
    } else {
        http_response_code(401);
        json(['error' => 'Invalid credentials']);
        exit;
    }
}

http_response_code(401);
json(['error' => 'Invalid credentials']);
?>