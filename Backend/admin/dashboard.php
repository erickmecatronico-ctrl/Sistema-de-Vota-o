<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    jsonResponse(false, 'Método não permitido', null, 405);
}

try {
    $db = new Database();
    $conn = $db->getConnection();

    $sqlTotalEleitores = "SELECT COUNT(*) AS total FROM eleitores";
    $stmt = $conn->prepare($sqlTotalEleitores);
    $stmt->execute();
    $totalEleitores = (int)$stmt->fetch(PDO::FETCH_ASSOC)['total'];

    $sqlVotaram = "SELECT COUNT(*) AS total FROM eleitores WHERE status = TRUE";
    $stmt = $conn->prepare($sqlVotaram);
    $stmt->execute();
    $totalVotaram = (int)$stmt->fetch(PDO::FETCH_ASSOC)['total'];

    $sqlNaoVotaram = "SELECT COUNT(*) AS total FROM eleitores WHERE status = FALSE";
    $stmt = $conn->prepare($sqlNaoVotaram);
    $stmt->execute();
    $totalNaoVotaram = (int)$stmt->fetch(PDO::FETCH_ASSOC)['total'];

    $sqlResultado = "
        SELECT c.id, c.nome, COUNT(v.id) AS votos
        FROM candidatos c
        LEFT JOIN votos v ON v.candidato_id = c.id
        WHERE c.ativo = TRUE
        GROUP BY c.id, c.nome
        ORDER BY c.nome ASC
    ";
    $stmt = $conn->prepare($sqlResultado);
    $stmt->execute();
    $resultadoCandidatos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $sqlQuemVotou = "
        SELECT nome, cpf
        FROM eleitores
        WHERE status = TRUE
        ORDER BY nome ASC
    ";
    $stmt = $conn->prepare($sqlQuemVotou);
    $stmt->execute();
    $votaram = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $sqlQuemNaoVotou = "
        SELECT nome, cpf
        FROM eleitores
        WHERE status = FALSE
        ORDER BY nome ASC
    ";
    $stmt = $conn->prepare($sqlQuemNaoVotou);
    $stmt->execute();
    $naoVotaram = $stmt->fetchAll(PDO::FETCH_ASSOC);

    jsonResponse(true, 'Dashboard carregado com sucesso', [
        'resumo' => [
            'total_eleitores' => $totalEleitores,
            'total_votaram' => $totalVotaram,
            'total_nao_votaram' => $totalNaoVotaram
        ],
        'resultado_candidatos' => $resultadoCandidatos,
        'votaram' => $votaram,
        'nao_votaram' => $naoVotaram
    ]);

} catch (Throwable $e) {
    jsonResponse(false, 'Erro ao carregar dashboard', $e->getMessage(), 500);
}