<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

$input = json_decode(file_get_contents('php://input'), true);

$nome = trim($input['nome'] ?? '');
$login = trim($input['login'] ?? '');
$senha = trim($input['senha'] ?? '');

if (!$nome || !$login || !$senha) {
    jsonResponse(false, 'Nome, login e senha são obrigatórios', null, 400);
}

$db = new Database();
$conn = $db->getConnection();

try {
    // 🔍 Verifica se já existe
    $check = $conn->prepare("SELECT id FROM administradores WHERE login = :login");
    $check->bindValue(':login', $login);
    $check->execute();

    if ($check->fetch()) {
        jsonResponse(false, 'Login já existe', null, 400);
    }

    // 🔐 GERA HASH AUTOMATICAMENTE
    $senha_hash = password_hash($senha, PASSWORD_DEFAULT);

    // 💾 Salva no banco
    $sql = "INSERT INTO administradores (nome, login, senha_hash)
            VALUES (:nome, :login, :senha_hash)";

    $stmt = $conn->prepare($sql);
    $stmt->bindValue(':nome', $nome);
    $stmt->bindValue(':login', $login);
    $stmt->bindValue(':senha_hash', $senha_hash);
    $stmt->execute();

    jsonResponse(true, 'Administrador criado com sucesso');

} catch (Exception $e) {
    jsonResponse(false, 'Erro ao criar administrador', $e->getMessage(), 500);
}