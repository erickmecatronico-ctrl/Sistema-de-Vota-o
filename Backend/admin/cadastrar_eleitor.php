<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

$input = json_decode(file_get_contents('php://input'), true);
$nome = trim($input['nome'] ?? '');
$cpf = trim($input['cpf'] ?? '');
$codigo = trim($input['codigo_verificacao'] ?? '');

if (!$nome || !$cpf || !$codigo) {
    jsonResponse(false, 'Nome, CPF e código são obrigatórios', null, 400);
}

$db = new Database();
$conn = $db->getConnection();

try {
    $sql = "INSERT INTO eleitores (nome, cpf, codigo_verificacao) VALUES (:nome, :cpf, :codigo)";
    $stmt = $conn->prepare($sql);
    $stmt->bindValue(':nome', $nome);
    $stmt->bindValue(':cpf', $cpf);
    $stmt->bindValue(':codigo', $codigo);
    $stmt->execute();
    jsonResponse(true, 'Eleitor cadastrado com sucesso');
} catch (Exception $e) {
    jsonResponse(false, 'Erro ao cadastrar eleitor', $e->getMessage(), 500);
}