<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

$input = json_decode(file_get_contents('php://input'), true);
$login = trim($input['login'] ?? '');
$senha = trim($input['senha'] ?? '');

if (!$login || !$senha) {
    jsonResponse(false, 'Login e senha são obrigatórios', null, 400);
}

$db = new Database();
$conn = $db->getConnection();

$sql = "SELECT id, nome, login, senha_hash FROM administradores WHERE login = :login LIMIT 1";
$stmt = $conn->prepare($sql);
$stmt->bindValue(':login', $login);
$stmt->execute();
$admin = $stmt->fetch();

if (!$admin || !password_verify($senha, $admin['senha_hash'])) {
    jsonResponse(false, 'Login ou senha inválidos', null, 401);
}

unset($admin['senha_hash']);
jsonResponse(true, 'Login realizado com sucesso', $admin);