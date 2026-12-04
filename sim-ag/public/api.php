<?php
require __DIR__ . '/../app/bootstrap.php';
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
header('X-Content-Type-Options: nosniff');
$code = strtoupper(preg_replace('/[^A-Z0-9]/', '', $_GET['kode'] ?? ''));
if (strlen($code) !== 12) {
    http_response_code(400);
    echo json_encode(['ok' => false, 'message' => 'Masukkan kode cek sebanyak 12 karakter.']);
    exit;
}
$q = $pdo->prepare('SELECT kode_cek,status,diperbarui_pada FROM servis WHERE kode_cek=?');
$q->execute([$code]);
$s = $q->fetch();
if (!$s) {
    http_response_code(404);
    echo json_encode(['ok' => false, 'message' => 'Kode cek tidak ditemukan. Periksa kembali kode dari petugas.']);
    exit;
}
echo json_encode(['ok' => true, 'kode' => $s['kode_cek'], 'status' => $s['status'] === 'SIAP_DIAMBIL' ? 'Siap Diambil' : 'Belum Siap', 'updated' => $s['diperbarui_pada']]);
