<?php
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit('Not Found');
}
require __DIR__ . '/../app/bootstrap.php';
$check = $pdo->prepare('SELECT id_akun FROM akun WHERE username=?');
$check->execute(['pemilik']);
if (!$check->fetch()) {
    $hash = password_hash('GantiPassword123!', PASSWORD_DEFAULT);
    $pdo->prepare("INSERT INTO akun(username,nama,password_hash,peran) VALUES(?,?,?,'PEMILIK')")->execute(['pemilik', 'Pemilik Bengkel', $hash]);
    echo "Akun Pemilik dibuat. Username: pemilik | Password awal: GantiPassword123!\nSegera ubah password setelah login.\n";
} else
    echo "Akun pemilik sudah tersedia.\n";
