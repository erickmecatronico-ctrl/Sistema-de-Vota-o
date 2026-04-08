<?php
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../utils/response.php';

$db = new Database();
$conn = $db->getConnection();

$sql = "SELECT id, nome, numero, foto_url FROM candidatos WHERE ativo = TRUE ORDER BY nome ASC";
$stmt = $conn->query($sql);
$candidatos = $stmt->fetchAll();

jsonResponse(true, 'Candidatos listados com sucesso', $candidatos);