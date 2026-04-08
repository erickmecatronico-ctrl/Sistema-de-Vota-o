<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

$db = new Database();
$conn = $db->getConnection();

$sql = "
    SELECT id, nome, cpf, codigo_verificacao, votou, data_voto, ativo
    FROM eleitores
    ORDER BY nome ASC
";
$stmt = $conn->query($sql);
jsonResponse(true, 'Eleitores listados com sucesso', $stmt->fetchAll());