<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

$conn = null;

try {
    $input = json_decode(file_get_contents('php://input'), true);

    $eleitorId = isset($input['eleitor_id']) ? (int)$input['eleitor_id'] : 0;
    $candidatoId = isset($input['candidato_id']) ? (int)$input['candidato_id'] : 0;

    if ($eleitorId <= 0 || $candidatoId <= 0) {
        jsonResponse(false, 'Dados inválidos', null, 400);
    }

    $db = new Database();
    $conn = $db->getConnection();

    $conn->beginTransaction();

    // Verifica se o eleitor existe e se já votou
    $sqlEleitor = "SELECT id, status
                   FROM eleitores
                   WHERE id = :id
                   LIMIT 1";
    $stmtEleitor = $conn->prepare($sqlEleitor);
    $stmtEleitor->bindValue(':id', $eleitorId, PDO::PARAM_INT);
    $stmtEleitor->execute();

    $eleitor = $stmtEleitor->fetch(PDO::FETCH_ASSOC);

    if (!$eleitor) {
        $conn->rollBack();
        jsonResponse(false, 'Eleitor não encontrado', null, 404);
    }

    if ((bool)$eleitor['status'] === true) {
        $conn->rollBack();
        jsonResponse(false, 'Este eleitor já votou', null, 403);
    }

    // Verifica se o candidato existe
    $sqlCandidato = "SELECT id
                     FROM candidatos
                     WHERE id = :id AND ativo = TRUE
                     LIMIT 1";
    $stmtCandidato = $conn->prepare($sqlCandidato);
    $stmtCandidato->bindValue(':id', $candidatoId, PDO::PARAM_INT);
    $stmtCandidato->execute();

    $candidato = $stmtCandidato->fetch(PDO::FETCH_ASSOC);

    if (!$candidato) {
        $conn->rollBack();
        jsonResponse(false, 'Candidato inválido', null, 404);
    }

    // Registra o voto
    $sqlVoto = "INSERT INTO votos (eleitor_id, candidato_id)
                VALUES (:eleitor_id, :candidato_id)";
    $stmtVoto = $conn->prepare($sqlVoto);
    $stmtVoto->bindValue(':eleitor_id', $eleitorId, PDO::PARAM_INT);
    $stmtVoto->bindValue(':candidato_id', $candidatoId, PDO::PARAM_INT);
    $stmtVoto->execute();

    // Marca o eleitor como já votou
    $sqlUpdate = "UPDATE eleitores
                  SET status = TRUE
                  WHERE id = :id";
    $stmtUpdate = $conn->prepare($sqlUpdate);
    $stmtUpdate->bindValue(':id', $eleitorId, PDO::PARAM_INT);
    $stmtUpdate->execute();

    $conn->commit();

    jsonResponse(true, 'Voto registrado com sucesso', null, 200);

} catch (Throwable $e) {
    if ($conn && $conn->inTransaction()) {
        $conn->rollBack();
    }

    jsonResponse(false, 'Erro ao registrar voto', $e->getMessage(), 500);
}