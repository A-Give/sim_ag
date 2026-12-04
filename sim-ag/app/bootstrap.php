<?php
declare(strict_types=1);
ini_set('session.use_strict_mode', '1');
ini_set('session.use_only_cookies', '1');
ini_set('session.cookie_httponly', '1');
ini_set('session.cookie_samesite', 'Lax');
$isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
session_set_cookie_params(['lifetime' => 0, 'path' => '/', 'secure' => $isHttps, 'httponly' => true, 'samesite' => 'Lax']);
session_start();
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: SAMEORIGIN');
header('Referrer-Policy: strict-origin-when-cross-origin');
const APP_NAME = 'SIM AG';
$cfg = require __DIR__ . '/config.php';
try {
    $pdo = new PDO('mysql:host=' . $cfg['db_host'] . ';dbname=' . $cfg['db_name'] . ';charset=utf8mb4', $cfg['db_user'], $cfg['db_pass'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    exit('Koneksi database gagal. Periksa app/config.php dan pastikan database sudah diimpor.');
}
function e($v): string
{
    return htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
}
function url(string $page = 'home', array $extra = []): string
{
    return 'index.php?' . http_build_query(['page' => $page] + $extra);
}
function go(string $page, array $extra = []): never
{
    header('Location: ' . url($page, $extra));
    exit;
}
function csrf_field(): string
{
    return '<input type="hidden" name="csrf" value="' . e($_SESSION['csrf'] ?? '') . '">';
}
function verify_csrf(): void
{
    if (!hash_equals($_SESSION['csrf'] ?? '', $_POST['csrf'] ?? '')) {
        http_response_code(419);
        exit('Token keamanan tidak valid. Muat ulang halaman.');
    }
}
if (empty($_SESSION['csrf']))
    $_SESSION['csrf'] = bin2hex(random_bytes(32));
function user(): ?array
{
    return $_SESSION['user'] ?? null;
}
function require_login(): void
{
    if (!user())
        go('login');
    global $pdo;
    $q = $pdo->prepare('SELECT aktif,versi_sesi FROM akun WHERE id_akun=?');
    $q->execute([user()['id_akun']]);
    $a = $q->fetch();
    if (!$a || !$a['aktif'] || (int) $a['versi_sesi'] !== (int) user()['versi_sesi']) {
        $_SESSION = [];
        session_destroy();
        go('login', ['expired' => 1]);
    }
}
function require_owner(): void
{
    require_login();
    if (user()['peran'] !== 'PEMILIK') {
        http_response_code(403);
        exit('403 - Akses khusus Pemilik.');
    }
}
function flash(string $msg, string $type = 'ok'): void
{
    $_SESSION['flash'] = ['msg' => $msg, 'type' => $type];
}
function code12(PDO $pdo, string $table, string $column): string
{
    do {
        $c = strtoupper(bin2hex(random_bytes(6)));
        $s = $pdo->prepare("SELECT 1 FROM {$table} WHERE {$column}=?");
        $s->execute([$c]);
    } while ($s->fetchColumn());
    return $c;
}
function rupiah($n): string
{
    return 'Rp' . number_format((float) $n, 0, ',', '.');
}
function stock_label(array $b): string
{
    if ((int) $b['stok'] === 0)
        return 'Habis';
    return ((int) $b['stok'] <= (int) $b['stok_minimum']) ? 'Menipis' : 'Tersedia';
}
function uuid4(): string
{
    $d = random_bytes(16);
    $d[6] = chr((ord($d[6]) & 0x0f) | 0x40);
    $d[8] = chr((ord($d[8]) & 0x3f) | 0x80);
    $h = bin2hex($d);
    return substr($h, 0, 8) . '-' . substr($h, 8, 4) . '-' . substr($h, 12, 4) . '-' . substr($h, 16, 4) . '-' . substr($h, 20, 12);
}
function normalize_maps_link(string $input): ?string
{
    $input = trim($input);
    if ($input === '')
        return null;
    if (preg_match('/^(-?\d{1,2}(?:\.\d+)?)\s*,\s*(-?\d{1,3}(?:\.\d+)?)$/', $input, $m)) {
        $lat = (float) $m[1];
        $lng = (float) $m[2];
        if ($lat < -90 || $lat > 90 || $lng < -180 || $lng > 180)
            return null;
        return 'https://www.google.com/maps?q=' . rawurlencode($lat . ',' . $lng);
    }
    if (strlen($input) > 500 || !filter_var($input, FILTER_VALIDATE_URL))
        return null;
    if (!preg_match('~^https?://(www\.)?(google\.[^/]+/maps|maps\.google\.[^/]+|maps\.app\.goo\.gl|goo\.gl/maps)~i', $input))
        return null;
    return $input;
}
function wa_number(string $n): string
{
    $n = preg_replace('/[^0-9]/', '', $n);
    if (str_starts_with($n, '0'))
        $n = '62' . substr($n, 1);
    return $n;
}
