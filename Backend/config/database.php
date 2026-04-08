<?php
header('Content-Type: application/json; charset=utf-8');

class Database {
    private $host = '127.0.0.1';
    private $port = '5432';
    private $db_name = 'sistema_votacao';
    private $username = 'postgres';
    private $password = '';
    public $conn;

    public function getConnection() {
        $this->conn = null;
        try {
            $dsn = "pgsql:host={$this->host};port={$this->port};dbname={$this->db_name}";
            $this->conn = new PDO($dsn, $this->username, $this->password, [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            ]);
        } catch (PDOException $e) {
            echo json_encode([
                'success' => false,
                'message' => 'Erro de conexão com o banco',
                'error' => $e->getMessage()
            ]);
            exit;
        }
        return $this->conn;
    }
}