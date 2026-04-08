<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

try {
    $nome = trim($_POST['nome'] ?? '');
    $numero = trim($_POST['numero'] ?? '');
    $fotoUrl = null;

    if ($nome === '') {
        jsonResponse(false, 'Nome do candidato é obrigatório', null, 400);
    }

    if (isset($_FILES['foto']) && $_FILES['foto']['error'] === UPLOAD_ERR_OK) {
        $uploadDir = __DIR__ . '/../uploads/candidatos/';

        if (!is_dir($uploadDir)) {
            mkdir($uploadDir, 0777, true);
        }

        $tmpName = $_FILES['foto']['tmp_name'];
        $originalName = $_FILES['foto']['name'];
        $extension = strtolower(pathinfo($originalName, PATHINFO_EXTENSION));

        $extensoesPermitidas = ['jpg', 'jpeg', 'png'];

        if (!in_array($extension, $extensoesPermitidas)) {
            jsonResponse(false, 'Formato de imagem inválido. Use JPG, JPEG ou PNG.', null, 400);
        }

        $novoNome = uniqid('cand_', true) . '.' . $extension;
        $destino = $uploadDir . $novoNome;

        if (!move_uploaded_file($tmpName, $destino)) {
            jsonResponse(false, 'Erro ao salvar imagem no servidor', null, 500);
        }

        $fotoUrl = 'http://127.0.0.1/votacao/Backend/uploads/candidatos/' . $novoNome;
    }

    $db = new Database();
    $conn = $db->getConnection();

    $sql = "INSERT INTO candidatos (nome, numero, foto_url, ativo)
            VALUES (:nome, :numero, :foto_url, TRUE)";

    $stmt = $conn->prepare($sql);
    $stmt->bindValue(':nome', $nome);
    $stmt->bindValue(':numero', $numero !== '' ? (int)$numero : null);
    $stmt->bindValue(':foto_url', $fotoUrl);
    $stmt->execute();

    jsonResponse(true, 'Candidato cadastrado com sucesso', [
        'foto_url' => $fotoUrl
    ], 201);

} catch (Throwable $e) {
    jsonResponse(false, 'Erro ao cadastrar candidato', $e->getMessage(), 500);
}