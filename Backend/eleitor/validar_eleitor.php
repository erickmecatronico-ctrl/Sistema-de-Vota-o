<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

try {
    $raw = file_get_contents('php://input');
    $input = json_decode($raw, true);

    if (json_last_error() !== JSON_ERROR_NONE) {
        jsonResponse(false, 'JSON inválido', json_last_error_msg(), 400);
    }

    $cpf = preg_replace('/\D/', '', $input['cpf'] ?? '');
    $codigo = strtoupper(trim($input['codigo_verificacao'] ?? ''));

    if (!$cpf || !$codigo) {
        jsonResponse(false, 'CPF e código de verificação são obrigatórios', null, 400);
    }

    $db = new Database();
    $conn = $db->getConnection();

    $sql = "SELECT id, nome, cpf, codigo_verificacao, status
            FROM eleitores
            WHERE regexp_replace(cpf, '[^0-9]', '', 'g') = :cpf
              AND UPPER(codigo_verificacao) = :codigo
            LIMIT 1";

    $stmt = $conn->prepare($sql);
    $stmt->bindValue(':cpf', $cpf);
    $stmt->bindValue(':codigo', $codigo);
    $stmt->execute();

    $eleitor = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$eleitor) {
        jsonResponse(false, 'CPF ou código de verificação inválidos', null, 401);
    }

    if ((bool)$eleitor['status'] === true) {
        jsonResponse(false, 'Este eleitor já votou', null, 403);
    }

    jsonResponse(true, 'Eleitor validado com sucesso', [
        'id' => $eleitor['id'],
        'nome' => $eleitor['nome'],
        'cpf' => $eleitor['cpf']
    ]);

} catch (Throwable $e) {
    jsonResponse(false, 'Erro interno no servidor', $e->getMessage(), 500);
}