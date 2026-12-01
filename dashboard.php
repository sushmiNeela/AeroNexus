<?php
declare(strict_types=1);

require_once __DIR__ . '/includes/bootstrap.php';

if (!isset($_SESSION['user_id'])) {
    header('Location: login.php');
    exit;
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}

$usernameRaw = (string)($_SESSION['username'] ?? 'User');
$username = htmlspecialchars($usernameRaw, ENT_QUOTES, 'UTF-8');
$roles = $_SESSION['roles'] ?? [];

function h($value): string {
    return htmlspecialchars((string)($value ?? ''), ENT_QUOTES, 'UTF-8');
}

$navigation = [
    ['Overview', 'dashboard.php', 'OV'],
    ['Airlines', 'modules/airlines/', 'AL'],
    ['Aircraft Fleet', 'modules/aircraft/', 'AF'],
    ['Airports', 'modules/airports/', 'AP'],
    ['Flight Operations', 'modules/flights/', 'FO'],
    ['Crew Management', 'modules/crew/', 'CR'],
    ['Passengers', 'modules/passengers/', 'PA'],
    ['Reservations', 'modules/reservations/', 'RS'],
    ['Payments', 'modules/payments/', 'PY'],
    ['Baggage', 'modules/baggage/', 'BG'],
    ['Maintenance', 'modules/maintenance/', 'MT'],
    ['Reports & Analytics', 'modules/reports/', 'RA']
];

$statistics = [];
$booking = [];
$payments = [];
$flights = [];
$dashboardErrors = [];

$statQueries = [
    'Airlines' => 'SELECT COUNT(*) FROM airline',
    'Aircraft' => 'SELECT COUNT(*) FROM aircraft',
    'Airports' => 'SELECT COUNT(*) FROM airport',
    'Flights' => 'SELECT COUNT(*) FROM flight',
    'Bookings' => 'SELECT COUNT(*) FROM booking',
    'Passengers' => 'SELECT COUNT(*) FROM passenger'
];

foreach ($statQueries as $label => $sql) {
    try {
        $statistics[$label] = (int)$pdo->query($sql)->fetchColumn();
    } catch (Throwable $e) {
        $statistics[$label] = null;
        $dashboardErrors[] = $label;
    }
}

try {
    $booking = $pdo->query("
        SELECT
            COUNT(*) AS total_bookings,
            SUM(CASE WHEN Booking_Status = 'Confirmed' THEN 1 ELSE 0 END) AS confirmed,
            SUM(CASE WHEN Booking_Status = 'Pending' THEN 1 ELSE 0 END) AS pending,
            SUM(CASE WHEN Booking_Status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
            COALESCE(SUM(Total_Amount), 0) AS booking_value
        FROM booking
    ")->fetch(PDO::FETCH_ASSOC) ?: [];
} catch (Throwable $e) {
    $booking = [];
    $dashboardErrors[] = 'Booking analytics';
}

try {
    $payments = $pdo->query("
        SELECT
            COUNT(*) AS successful_count,
            COALESCE(SUM(Payment_Amount), 0) AS revenue
        FROM payment
        WHERE Payment_Status = 'Successful'
    ")->fetch(PDO::FETCH_ASSOC) ?: [];
} catch (Throwable $e) {
    $payments = [];
    $dashboardErrors[] = 'Payment analytics';
}

try {
    $flights = $pdo->query("
        SELECT
            f.Flight_Number,
            ao.Airport_Name AS Origin,
            ad.Airport_Name AS Destination,
            f.Scheduled_Departure,
            f.Scheduled_Arrival,
            f.Flight_Status
        FROM flight f
        INNER JOIN route r ON f.Route_ID = r.Route_ID
        INNER JOIN airport ao ON r.Origin_Airport_ID = ao.Airport_ID
        INNER JOIN airport ad ON r.Destination_Airport_ID = ad.Airport_ID
        ORDER BY f.Scheduled_Departure ASC
        LIMIT 8
    ")->fetchAll(PDO::FETCH_ASSOC);
} catch (Throwable $e) {
    $flights = [];
    $dashboardErrors[] = 'Flight schedule';
}

$confirmed = (int)($booking['confirmed'] ?? 0);
$pending = (int)($booking['pending'] ?? 0);
$cancelled = (int)($booking['cancelled'] ?? 0);
$totalBookings = (int)($booking['total_bookings'] ?? 0);
$bookingValue = (float)($booking['booking_value'] ?? 0);
$revenue = (float)($payments['revenue'] ?? 0);
$successfulPayments = (int)($payments['successful_count'] ?? 0);
$bookingRate = $totalBookings > 0 ? round(($confirmed / $totalBookings) * 100) : 0;
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AeroNexus | Operations Dashboard</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#050b16;color:#e8f1ff;font-family:Arial,sans-serif}
.layout{display:flex;min-height:100vh}
.sidebar{width:250px;background:#07111f;border-right:1px solid #182d45;padding:25px 17px;flex-shrink:0}
.brand{font-size:23px;font-weight:800;letter-spacing:2px;color:#43b9ff;padding:5px 12px}
.brand small{display:block;font-size:9px;color:#8098b3;letter-spacing:3px;margin-top:7px}
.nav-title{font-size:10px;letter-spacing:2px;color:#617b98;margin:35px 12px 13px}
.nav a{display:flex;align-items:center;gap:13px;padding:12px;border-radius:8px;text-decoration:none;color:#91a9c2;font-size:13px;margin:4px 0;transition:.2s}
.nav a:hover,.nav a.active{background:#102b46;color:#58bdff}
.nav a.active{border-left:3px solid #43b9ff}
.nav-icon{width:25px;text-align:center;font-size:12px;font-weight:bold}
.main{flex:1;min-width:0}
.topbar{min-height:76px;border-bottom:1px solid #182d45;display:flex;justify-content:space-between;align-items:center;padding:12px 35px;background:#081321;gap:15px}
.topbar-title{font-size:14px;color:#91a9c2}
.profile{display:flex;align-items:center;gap:12px;font-size:13px}
.avatar{width:37px;height:37px;border-radius:50%;background:#123b60;color:#61c5ff;display:grid;place-items:center;font-weight:bold}
.logout button{background:#123b60;color:#d5eaff;border:1px solid #245077;padding:9px 15px;border-radius:7px;cursor:pointer}
.logout button:hover{background:#1a4b73}
.content{padding:30px 35px;max-width:1600px;margin:auto}
.welcome{padding:28px;border:1px solid #1b3855;border-radius:13px;background:linear-gradient(110deg,#102943,#0b192a)}
.welcome p{color:#58bdff;font-size:11px;letter-spacing:2px;font-weight:bold}
.welcome h1{font-size:27px;margin:12px 0}
.welcome-text{color:#91a9c2;font-size:13px}
.roles{display:flex;gap:8px;flex-wrap:wrap;margin-top:18px}
.role{background:#123b60;color:#91d6ff;padding:7px 12px;border-radius:20px;font-size:11px}
.section-head{display:flex;align-items:center;justify-content:space-between;margin:30px 0 15px;gap:10px}
.section-title{font-size:16px;margin:0}
.section-note{font-size:11px;color:#718ba7}
.stats-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:15px}
.stat-card,.analytics-card{background:#0a192a;border:1px solid #1b3855;border-radius:12px;padding:20px;min-width:0}
.stat-card{position:relative;overflow:hidden}
.stat-card:after{content:"";position:absolute;width:65px;height:65px;border-radius:50%;background:#43b9ff0c;right:-15px;top:-15px}
.stat-label,.analytics-label{font-size:12px;color:#91a9c2}
.stat-value{font-size:30px;font-weight:700;color:#58bdff;margin-top:12px}
.stat-card:hover,.analytics-card:hover{border-color:#43b9ff;transform:translateY(-2px);transition:.2s}
.analytics-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:15px}
.analytics-value{font-size:25px;font-weight:700;color:#58bdff;margin-top:12px;overflow-wrap:anywhere}
.analytics-subtitle{font-size:11px;color:#91a9c2;margin-top:7px}
.progress{height:7px;background:#172b40;border-radius:10px;margin-top:14px;overflow:hidden}
.progress span{display:block;height:100%;background:#43b9ff;border-radius:10px}
.flight-table-wrap{overflow-x:auto;background:#0a1727;border:1px solid #1b3855;border-radius:12px}
.flight-table{width:100%;border-collapse:collapse;min-width:720px;font-size:12px}
.flight-table th,.flight-table td{text-align:left;padding:15px;border-bottom:1px solid #1b3048}
.flight-table th{color:#91a9c2;font-weight:600;background:#0d2034}
.flight-table td{color:#d5e5f7}
.flight-number{color:#58bdff;font-weight:bold}
.flight-status{display:inline-block;color:#69d5a1;background:#10382f;padding:5px 9px;border-radius:15px;font-size:10px}
.status-pending{color:#ffd27a;background:#45351a}
.status-cancelled{color:#ff9b9b;background:#482329}
.empty{padding:25px;text-align:center;color:#91a9c2}
.footer{padding:25px 0 5px;color:#627d99;font-size:11px;text-align:center}
.notice{margin-top:15px;padding:12px 15px;border:1px solid #715a2a;background:#2b2415;color:#f3d58b;border-radius:8px;font-size:12px}
@media(max-width:1050px){.stats-grid,.analytics-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:800px){.sidebar{width:190px}.content{padding:20px}.topbar{padding:12px 20px}}
@media(max-width:600px){.layout{display:block}.sidebar{width:100%;padding:15px}.nav{display:flex;overflow-x:auto}.nav-title{margin:15px 10px 8px}.nav a{white-space:nowrap}.topbar{min-height:65px;padding:10px 15px;flex-wrap:wrap}.content{padding:15px}.welcome h1{font-size:22px}.stats-grid,.analytics-grid{grid-template-columns:1fr 1fr}.stat-card,.analytics-card{padding:15px}.stat-value{font-size:25px}.analytics-value{font-size:21px}}
@media(max-width:380px){.stats-grid,.analytics-grid{grid-template-columns:1fr}.profile{gap:7px;font-size:11px}}
</style>
</head>
<body>
<div class="layout">
<aside class="sidebar">
    <div class="brand">AERONEXUS<small>AVIATION MANAGEMENT</small></div>
    <div class="nav-title">MAIN MENU</div>
    <nav class="nav">
        <?php foreach ($navigation as $index => $item): ?>
        <a href="<?= h($item[1]) ?>" class="<?= $index === 0 ? 'active' : '' ?>">
            <span class="nav-icon"><?= h($item[2]) ?></span>
            <span><?= h($item[0]) ?></span>
        </a>
        <?php endforeach; ?>
    </nav>
</aside>

<div class="main">
<header class="topbar">
    <div class="topbar-title">Operations / Dashboard</div>
    <div class="profile">
        <div class="avatar"><?= h(strtoupper(substr($usernameRaw, 0, 1))) ?></div>
        <span><?= $username ?></span>
        <form class="logout" action="auth/logout.php" method="POST">
            <input type="hidden" name="csrf_token" value="<?= h($_SESSION['csrf_token']) ?>">
            <button type="submit">Logout</button>
        </form>
    </div>
</header>

<main class="content">
<section class="welcome">
    <p>AIRLINE &amp; AIRPORT OPERATIONS MANAGEMENT</p>
    <h1>Welcome back, <?= $username ?></h1>
    <div class="welcome-text">Your aviation operations at a glance. Monitor your fleet, flights, bookings and revenue from one central platform.</div>
    <div class="roles">
        <?php foreach ($roles as $role): ?>
            <span class="role"><?= h($role) ?></span>
        <?php endforeach; ?>
    </div>
</section>

<div class="section-head">
    <h2 class="section-title">Operations Overview</h2>
    <span class="section-note">Live database records</span>
</div>
<section class="stats-grid">
<?php foreach ($statistics as $label => $value): ?>
    <article class="stat-card">
        <div class="stat-label"><?= h($label) ?></div>
        <div class="stat-value"><?= $value === null ? '—' : number_format($value) ?></div>
    </article>
<?php endforeach; ?>
</section>

<div class="section-head">
    <h2 class="section-title">Booking &amp; Revenue Analytics</h2>
    <span class="section-note">Database summary</span>
</div>
<section class="analytics-grid">
    <article class="analytics-card">
        <div class="analytics-label">Total Bookings</div>
        <div class="analytics-value"><?= number_format($totalBookings) ?></div>
        <div class="analytics-subtitle">All recorded bookings</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Confirmed Bookings</div>
        <div class="analytics-value"><?= number_format($confirmed) ?></div>
        <div class="analytics-subtitle"><?= $bookingRate ?>% of all bookings</div>
        <div class="progress"><span style="width:<?= $bookingRate ?>%"></span></div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Pending Bookings</div>
        <div class="analytics-value"><?= number_format($pending) ?></div>
        <div class="analytics-subtitle">Awaiting confirmation</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Cancelled Bookings</div>
        <div class="analytics-value"><?= number_format($cancelled) ?></div>
        <div class="analytics-subtitle">Cancelled records</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Total Booking Value</div>
        <div class="analytics-value">$<?= number_format($bookingValue, 2) ?></div>
        <div class="analytics-subtitle">Recorded booking amounts</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Successful Payment Revenue</div>
        <div class="analytics-value">$<?= number_format($revenue, 2) ?></div>
        <div class="analytics-subtitle"><?= number_format($successfulPayments) ?> successful payments</div>
    </article>
</section>

<div class="section-head">
    <h2 class="section-title">Flight Operations</h2>
    <a href="modules/flights/" style="color:#58bdff;text-decoration:none;font-size:12px">View all flights →</a>
</div>
<section class="flight-table-wrap">
<table class="flight-table">
<thead>
<tr>
    <th>Flight</th><th>Origin</th><th>Destination</th>
    <th>Departure</th><th>Arrival</th><th>Status</th>
</tr>
</thead>
<tbody>
<?php if ($flights): ?>
    <?php foreach ($flights as $flight): ?>
    <?php
        $status = (string)($flight['Flight_Status'] ?? '');
        $statusClass = strtolower($status) === 'pending' ? 'status-pending' :
            (strtolower($status) === 'cancelled' ? 'status-cancelled' : '');
    ?>
    <tr>
        <td class="flight-number"><?= h($flight['Flight_Number']) ?></td>
        <td><?= h($flight['Origin']) ?></td>
        <td><?= h($flight['Destination']) ?></td>
        <td><?= h($flight['Scheduled_Departure']) ?></td>
        <td><?= h($flight['Scheduled_Arrival']) ?></td>
        <td><span class="flight-status <?= h($statusClass) ?>"><?= h($status) ?></span></td>
    </tr>
    <?php endforeach; ?>
<?php else: ?>
    <tr><td colspan="6" class="empty">No flight records available.</td></tr>
<?php endif; ?>
</tbody>
</table>
</section>

<?php if ($dashboardErrors): ?>
<div class="notice">Some dashboard summaries could not be loaded. Please verify the related database tables and permissions.</div>
<?php endif; ?>

<div class="footer">AeroNexus Aviation Management System · Operations Dashboard</div>
</main>
</div>
</div>
<?php require_once __DIR__ . '/dashboard_insights.php'; ?>
</body>
</html>