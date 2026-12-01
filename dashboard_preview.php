<?php
declare(strict_types=1);

session_start();

require_once __DIR__ . '/config/database.php';

$statistics = [];
$statQueries = [
    'Airlines' => 'SELECT COUNT(*) FROM airline',
    'Aircraft' => 'SELECT COUNT(*) FROM aircraft',
    'Airports' => 'SELECT COUNT(*) FROM airport',
    'Flights' => 'SELECT COUNT(*) FROM flight',
    'Bookings' => 'SELECT COUNT(*) FROM booking',
    'Passengers' => 'SELECT COUNT(*) FROM passenger'
];

foreach ($statQueries as $label => $sql) {
    $statistics[$label] = (int) $pdo->query($sql)->fetchColumn();
}

$flightStmt = $pdo->query("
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
    ORDER BY f.Scheduled_Departure
    LIMIT 5
");

$upcomingFlights = $flightStmt->fetchAll();
$bookingAnalytics = $pdo->query("
    SELECT
        COUNT(*) AS total_bookings,
        SUM(CASE WHEN Booking_Status = 'Confirmed' THEN 1 ELSE 0 END) AS confirmed_bookings,
        SUM(CASE WHEN Booking_Status = 'Pending' THEN 1 ELSE 0 END) AS pending_bookings,
        SUM(CASE WHEN Booking_Status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_bookings,
        COALESCE(SUM(Total_Amount), 0) AS booking_value
    FROM booking
")->fetch();

$paymentAnalytics = $pdo->query("
    SELECT
        COUNT(*) AS successful_payments,
        COALESCE(SUM(Payment_Amount), 0) AS payment_revenue
    FROM payment
    WHERE Payment_Status = 'Successful'
")->fetch();

$_SESSION['csrf_token'] = bin2hex(random_bytes(32));
$_SESSION['username'] = 'Demo Administrator';
$_SESSION['roles'] = ['System Administrator'];

$username = htmlspecialchars($_SESSION['username'], ENT_QUOTES, 'UTF-8');
$roles = $_SESSION['roles'];

$navigation = [
    ['Overview', 'dashboard_preview.php', 'OV'],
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
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>AeroNexus | Dashboard Preview</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#050b16;color:#e8f1ff;font-family:Arial,sans-serif}
.layout{display:flex;min-height:100vh}
.sidebar{width:250px;background:#07111f;border-right:1px solid #182d45;padding:25px 17px}
.brand{font-size:23px;font-weight:800;letter-spacing:2px;color:#43b9ff;padding:5px 12px}
.brand small{display:block;font-size:9px;color:#8098b3;letter-spacing:3px;margin-top:7px}
.nav-title{font-size:10px;letter-spacing:2px;color:#617b98;margin:35px 12px 13px}
.nav a{display:flex;align-items:center;gap:13px;padding:12px;border-radius:8px;text-decoration:none;color:#91a9c2;font-size:13px;margin:4px 0}
.nav a:hover,.nav a.active{background:#102b46;color:#58bdff}
.nav a.active{border-left:3px solid #43b9ff}
.nav-icon{width:20px;text-align:center}
.main{flex:1;min-width:0}
.topbar{height:76px;border-bottom:1px solid #182d45;display:flex;justify-content:space-between;align-items:center;padding:0 35px;background:#081321}
.topbar-title{font-size:14px;color:#91a9c2}
.profile{display:flex;align-items:center;gap:12px;font-size:13px}
.avatar{width:37px;height:37px;border-radius:50%;background:#123b60;color:#61c5ff;display:grid;place-items:center;font-weight:bold}
.content{padding:35px}
.welcome{padding:28px;border:1px solid #1b3855;border-radius:13px;background:linear-gradient(110deg,#102943,#0b192a)}
.welcome p{color:#91a9c2;font-size:12px;letter-spacing:2px}
.welcome h1{font-size:27px;margin:12px 0}
.roles{display:flex;gap:8px;flex-wrap:wrap;margin-top:20px}
.role{background:#123b60;color:#91d6ff;padding:7px 12px;border-radius:20px;font-size:11px}
.section-title{font-size:16px;margin:30px 0 15px}
.stats-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px}
.stat-card{background:#0a192a;border:1px solid #1b3855;border-radius:12px;padding:22px}
.stat-label{font-size:12px;color:#91a9c2}
.stat-value{font-size:30px;font-weight:700;color:#58bdff;margin-top:12px}
.stat-card:hover{border-color:#43b9ff;transform:translateY(-2px);transition:.2s}
@media(max-width:850px){.stats-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}
.placeholder{padding:24px;border:1px solid #1b3855;border-radius:12px;background:#0a1727;color:#91a9c2;font-size:13px}
.flight-table-wrap{overflow-x:auto;background:#0a1727;border:1px solid #1b3855;border-radius:12px}
.flight-table{width:100%;border-collapse:collapse;min-width:680px;font-size:12px}
.flight-table th,.flight-table td{text-align:left;padding:15px;border-bottom:1px solid #1b3048}
.flight-table th{color:#91a9c2;font-weight:600;background:#0d2034}
.flight-table td{color:#d5e5f7}
.flight-status{color:#69d5a1;background:#10382f;padding:5px 9px;border-radius:15px;font-size:10px}
.flight-number{color:#58bdff;font-weight:bold}
.analytics-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px}
.analytics-card{background:#0a192a;border:1px solid #1b3855;border-radius:12px;padding:20px}
.analytics-label{font-size:12px;color:#91a9c2}
.analytics-value{font-size:25px;font-weight:700;color:#58bdff;margin-top:12px}
.analytics-subtitle{font-size:11px;color:#91a9c2;margin-top:7px}
@media(max-width:850px){.analytics-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:520px){.analytics-grid{grid-template-columns:1fr}}
.preview-note{margin:20px 0;padding:12px;border:1px dashed #43b9ff;color:#91d6ff;border-radius:8px;font-size:12px}
@media(max-width:800px){.sidebar{width:190px}.content{padding:20px}}
@media(max-width:600px){.layout{display:block}.sidebar{width:100%;padding:15px}.nav{display:flex;overflow-x:auto}.nav-title{margin:15px 10px 8px}.nav a{white-space:nowrap}.topbar{height:65px;padding:0 15px}.content{padding:15px}}
</style>
</head>
<body>
<div class="layout">
<aside class="sidebar">
<div class="brand">AERONEXUS<small>AVIATION MANAGEMENT</small></div>
<div class="nav-title">MAIN MENU</div>
<nav class="nav">
<?php foreach ($navigation as $index => $item): ?>
<a href="<?= htmlspecialchars($item[1], ENT_QUOTES, 'UTF-8') ?>" class="<?= $index === 0 ? 'active' : '' ?>">
<span class="nav-icon"><?= $item[2] ?></span>
<span><?= htmlspecialchars($item[0], ENT_QUOTES, 'UTF-8') ?></span>
</a>
<?php endforeach; ?>
</nav>
</aside>
<div class="main">
<header class="topbar">
<div class="topbar-title">Operations / Dashboard</div>
<div class="profile">
<div class="avatar"><?= strtoupper(substr($username, 0, 1)) ?></div>
<span><?= $username ?></span>
</div>
</header>
<main class="content">
<section class="welcome">
<p>AIRLINE & AIRPORT OPERATIONS MANAGEMENT</p>
<h1>Welcome back, <?= $username ?></h1>
<div>Manage your aviation operations from one central platform.</div>
<div class="roles">
<?php foreach ($roles as $role): ?>
<span class="role"><?= htmlspecialchars($role, ENT_QUOTES, 'UTF-8') ?></span>
<?php endforeach; ?>
</div>
</section>
<div class="preview-note">DESIGN PREVIEW - Demo data only. Authentication is not active on this preview page.</div>
<h2 class="section-title">Operations Overview</h2>
<section class="stats-grid">
<?php foreach ($statistics as $label => $value): ?>
    <article class="stat-card">
        <div class="stat-label"><?= htmlspecialchars($label, ENT_QUOTES, 'UTF-8') ?></div>
        <div class="stat-value"><?= number_format($value) ?></div>
    </article>
<?php endforeach; ?>
</section>
<h2 class="section-title">Booking &amp; Revenue Analytics</h2>
<section class="analytics-grid">
    <article class="analytics-card">
        <div class="analytics-label">Total Bookings</div>
        <div class="analytics-value"><?= number_format((int)$bookingAnalytics['total_bookings']) ?></div>
        <div class="analytics-subtitle">All recorded bookings</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Confirmed Bookings</div>
        <div class="analytics-value"><?= number_format((int)$bookingAnalytics['confirmed_bookings']) ?></div>
        <div class="analytics-subtitle">Successfully confirmed</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Pending Bookings</div>
        <div class="analytics-value"><?= number_format((int)$bookingAnalytics['pending_bookings']) ?></div>
        <div class="analytics-subtitle">Awaiting confirmation</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Cancelled Bookings</div>
        <div class="analytics-value"><?= number_format((int)$bookingAnalytics['cancelled_bookings']) ?></div>
        <div class="analytics-subtitle">Cancelled records</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Total Booking Value</div>
        <div class="analytics-value">$<?= number_format((float)$bookingAnalytics['booking_value'], 2) ?></div>
        <div class="analytics-subtitle">Recorded booking amounts</div>
    </article>
    <article class="analytics-card">
        <div class="analytics-label">Successful Payment Revenue</div>
        <div class="analytics-value">$<?= number_format((float)$paymentAnalytics['payment_revenue'], 2) ?></div>
        <div class="analytics-subtitle"><?= number_format((int)$paymentAnalytics['successful_payments']) ?> successful payments</div>
    </article>
</section>

<h2 class="section-title">Dashboard Workspace</h2>
<section class="flight-table-wrap">
<table class="flight-table">
<thead>
<tr>
<th>Flight</th>
<th>Origin</th>
<th>Destination</th>
<th>Departure</th>
<th>Arrival</th>
<th>Status</th>
</tr>
</thead>
<tbody>
<?php foreach ($upcomingFlights as $flight): ?>
<tr>
<td class="flight-number"><?= htmlspecialchars($flight['Flight_Number'], ENT_QUOTES, 'UTF-8') ?></td>
<td><?= htmlspecialchars($flight['Origin'], ENT_QUOTES, 'UTF-8') ?></td>
<td><?= htmlspecialchars($flight['Destination'], ENT_QUOTES, 'UTF-8') ?></td>
<td><?= htmlspecialchars($flight['Scheduled_Departure'], ENT_QUOTES, 'UTF-8') ?></td>
<td><?= htmlspecialchars($flight['Scheduled_Arrival'], ENT_QUOTES, 'UTF-8') ?></td>
<td><span class="flight-status"><?= htmlspecialchars($flight['Flight_Status'], ENT_QUOTES, 'UTF-8') ?></span></td>
</tr>
<?php endforeach; ?>
<?php if (!$upcomingFlights): ?>
<tr><td colspan="6">No flight records available.</td></tr>
<?php endif; ?>
</tbody>
</table>
</section>
</main>
</div>
</div>
</body>
</html>