<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/bootstrap.php';

if (empty($_SESSION['user_id'])) {
    header('Location: ' . APP_URL . '/login.php');
    exit;
}

$modules = [
    'airlines' => ['Airlines Management', 'airline', 'AIRLINE_MANAGE_ACCESS', false],
    'aircraft' => ['Aircraft Fleet', 'aircraft', 'FLEET_VIEW_ACCESS', true],
    'airports' => ['Airport Management', 'airport', 'AIRPORT_MANAGE_ACCESS', false],
    'flights' => ['Flight Operations', 'flight', 'FLIGHT_MANAGE_ACCESS', false],
    'crew' => ['Crew Management', 'crew', 'CREW_MANAGE_ACCESS', false],
    'passengers' => ['Passenger Management', 'passenger', 'SUPPORT_VIEW_ACCESS', true],
    'reservations' => ['Reservations & Bookings', 'booking', 'RESERVATION_MANAGE_ACCESS', false],
    'payments' => ['Payment Records', 'payment', 'PAYMENT_AUDIT_ACCESS', true],
    'baggage' => ['Baggage Management', 'baggage', 'BAGGAGE_MANAGE_ACCESS', false],
    'maintenance' => ['Maintenance Management', 'maintenance_record', 'MAINTENANCE_MANAGE_ACCESS', false],
    'reports' => ['Reports & Analytics', null, 'REPORT_VIEW_ACCESS', true],
];

$slug = basename(dirname($_SERVER['SCRIPT_FILENAME']));
if (!isset($modules[$slug])) {
    http_response_code(404);
    exit('Module not found.');
}

[$title, $table, $permission, $readOnly] = $modules[$slug];

$isAdmin = in_array('System Administrator', $_SESSION['roles'] ?? [], true);

if (!$isAdmin) {
    require_once __DIR__ . '/../middleware/permission_middleware.php';
    requirePermission($permission);
}

if (empty($_SESSION['csrf_token'])) {
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
}

function h(mixed $value): string {
    return htmlspecialchars((string)($value ?? ''), ENT_QUOTES, 'UTF-8');
}

$error = '';
$notice = '';
$columns = [];
$primaryKeys = [];
$rows = [];
$editRow = null;

if ($slug === 'reports') {
    $reportData = [
        'Airlines' => (int)$pdo->query('SELECT COUNT(*) FROM airline')->fetchColumn(),
        'Aircraft' => (int)$pdo->query('SELECT COUNT(*) FROM aircraft')->fetchColumn(),
        'Airports' => (int)$pdo->query('SELECT COUNT(*) FROM airport')->fetchColumn(),
        'Flights' => (int)$pdo->query('SELECT COUNT(*) FROM flight')->fetchColumn(),
        'Bookings' => (int)$pdo->query('SELECT COUNT(*) FROM booking')->fetchColumn(),
        'Passengers' => (int)$pdo->query('SELECT COUNT(*) FROM passenger')->fetchColumn(),
        'Successful Payments' => (int)$pdo->query("SELECT COUNT(*) FROM payment WHERE Payment_Status='Successful'")->fetchColumn(),
        'Payment Revenue' => (float)$pdo->query("SELECT COALESCE(SUM(Payment_Amount),0) FROM payment WHERE Payment_Status='Successful'")->fetchColumn(),
    ];
} else {
    $meta = $pdo->prepare("
        SELECT COLUMN_NAME, DATA_TYPE, COLUMN_TYPE, IS_NULLABLE,
               COLUMN_DEFAULT, COLUMN_KEY, EXTRA
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?
        ORDER BY ORDINAL_POSITION
    ");
    $meta->execute([$table]);
    $columns = $meta->fetchAll();

    if (!$columns) {
        http_response_code(500);
        exit('Configured database table was not found.');
    }

    foreach ($columns as $column) {
        if ($column['COLUMN_KEY'] === 'PRI') {
            $primaryKeys[] = $column['COLUMN_NAME'];
        }
    }

    // Reviewed Foreign Key dropdowns for writable modules.
    $foreignSql = [
        'flights' => [
            'Aircraft_ID' => "SELECT Aircraft_ID, CONCAT(Registration_Number, ' - ', Aircraft_Model) FROM aircraft ORDER BY Registration_Number",
            'Route_ID' => "SELECT r.Route_ID, CONCAT(o.IATA_Code, ' -> ', d.IATA_Code, ' (Route ', r.Route_ID, ')') FROM route r JOIN airport o ON o.Airport_ID = r.Origin_Airport_ID JOIN airport d ON d.Airport_ID = r.Destination_Airport_ID ORDER BY o.IATA_Code, d.IATA_Code"
        ],
        'crew' => [
            'Airline_ID' => "SELECT Airline_ID, CONCAT(Airline_Name, ' (', IATA_Code, ')') FROM airline ORDER BY Airline_Name"
        ],
        'reservations' => [
            'Flight_ID' => "SELECT Flight_ID, CONCAT(Flight_Number, ' - ', DATE_FORMAT(Scheduled_Departure, '%Y-%m-%d %H:%i')) FROM flight ORDER BY Scheduled_Departure",
            'Created_By' => "SELECT User_ID, Username FROM system_user ORDER BY Username"
        ],
        'baggage' => [
            'Booking_Passenger_ID' => "SELECT bp.Booking_Passenger_ID, CONCAT(p.First_Name, ' ', p.Last_Name, ' - ', b.Booking_Reference) FROM booking_passenger bp JOIN passenger p ON p.Passenger_ID = bp.Passenger_ID JOIN booking b ON b.Booking_ID = bp.Booking_ID ORDER BY b.Booking_Reference"
        ],
        'maintenance' => [
            'Aircraft_ID' => "SELECT Aircraft_ID, CONCAT(Registration_Number, ' - ', Aircraft_Model) FROM aircraft ORDER BY Registration_Number",
            'Created_By' => "SELECT User_ID, Username FROM system_user ORDER BY Username"
        ]
    ];

    $foreignOptions = [];
    foreach (($foreignSql[$slug] ?? []) as $fieldName => $lookupSql) {
        $foreignOptions[$fieldName] = $pdo->query($lookupSql)->fetchAll(PDO::FETCH_KEY_PAIR);
    }
    $editableColumns = array_values(array_filter($columns, static function ($c) use ($readOnly) {
        return !$readOnly
            && !str_contains(strtolower($c['EXTRA']), 'generated')
            && !str_contains(strtolower($c['EXTRA']), 'auto_increment');
    }));

    $makeWhere = static function (array $keys, array $values): array {
        $parts = [];
        $params = [];
        foreach ($keys as $key) {
            if (!array_key_exists($key, $values)) {
                throw new RuntimeException('Missing record key.');
            }
            $parts[] = '`' . str_replace('`', '``', $key) . '` = ?';
            $params[] = $values[$key];
        }
        return [implode(' AND ', $parts), $params];
    };

    try {
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!hash_equals($_SESSION['csrf_token'], (string)($_POST['csrf_token'] ?? ''))) {
                throw new RuntimeException('Security token validation failed. Refresh the page.');
            }

            $action = (string)($_POST['action'] ?? '');

            if (!in_array($action, ['create', 'update', 'delete'], true)) {
                throw new RuntimeException('Invalid action requested.');
            }

            if ($readOnly || !$primaryKeys) {
                throw new RuntimeException('This module is read-only.');
            }

            if ($action === 'create' || $action === 'update') {
                $fields = $_POST['fields'] ?? [];
                if (!is_array($fields)) {
                    throw new RuntimeException('Invalid form data.');
                }

                $allowed = [];
                foreach ($editableColumns as $column) {
                    $name = $column['COLUMN_NAME'];
                    if ($action === 'update' && in_array($name, $primaryKeys, true)) {
                        continue;
                    }
                    if (array_key_exists($name, $fields)) {
                        if (!is_scalar($fields[$name]) && $fields[$name] !== null) {
                            throw new RuntimeException('Invalid field value submitted.');
                        }
                        $allowed[$name] = trim((string)($fields[$name] ?? ''));
                    }
                }

                if (!$allowed) {
                    throw new RuntimeException('No editable fields were submitted.');
                }

                foreach ($allowed as $key => $value) {
                    if ($value === '') {
                        $metaColumn = current(array_filter($columns, fn($c) => $c['COLUMN_NAME'] === $key));
                        if ($metaColumn && $metaColumn['IS_NULLABLE'] === 'YES') {
                            $allowed[$key] = null;
                        }
                    }
                }

                if ($action === 'create') {
                    $names = array_keys($allowed);
                    $quoted = array_map(fn($n) => '`' . str_replace('`', '``', $n) . '`', $names);
                    $marks = implode(',', array_fill(0, count($names), '?'));
                    $sql = 'INSERT INTO `' . $table . '` (' . implode(',', $quoted) . ') VALUES (' . $marks . ')';
                    $pdo->prepare($sql)->execute(array_values($allowed));
                    $notice = 'Record created successfully.';
                } else {
                    $pk = $_POST['pk'] ?? [];
                    [$where, $keyValues] = $makeWhere($primaryKeys, is_array($pk) ? $pk : []);
                    $sets = [];
                    foreach (array_keys($allowed) as $name) {
                        $sets[] = '`' . str_replace('`', '``', $name) . '` = ?';
                    }
                    $sql = 'UPDATE `' . $table . '` SET ' . implode(',', $sets) . ' WHERE ' . $where;
                    $pdo->prepare($sql)->execute(array_merge(array_values($allowed), $keyValues));
                    $notice = 'Record updated successfully.';
                }
            } elseif ($action === 'delete') {
                if (in_array($slug, ['reservations', 'payments'], true)) {
                    throw new RuntimeException('Financial and booking history cannot be deleted from this interface.');
                }
                $pk = $_POST['pk'] ?? [];
                [$where, $keyValues] = $makeWhere($primaryKeys, is_array($pk) ? $pk : []);
                $pdo->prepare('DELETE FROM `' . $table . '` WHERE ' . $where)->execute($keyValues);
                $notice = 'Delete request completed. Database constraints remain enforced.';
            }

            header('Location: ' . $_SERVER['PHP_SELF'] . '?notice=' . rawurlencode($notice));
            exit;
        }

        $notice = (string)($_GET['notice'] ?? '');

        if (isset($_GET['edit']) && $primaryKeys) {
            $decoded = json_decode(base64_decode((string)$_GET['edit'], true) ?: '', true);
            if (is_array($decoded)) {
                [$where, $values] = $makeWhere($primaryKeys, $decoded);
                $stmt = $pdo->prepare('SELECT * FROM `' . $table . '` WHERE ' . $where . ' LIMIT 1');
                $stmt->execute($values);
                $editRow = $stmt->fetch() ?: null;
            }
        }

        $search = trim((string)($_GET['q'] ?? ''));
        $textColumns = array_values(array_filter($columns, fn($c) =>
            in_array($c['DATA_TYPE'], ['char','varchar','text','tinytext','mediumtext','longtext','enum'], true)
        ));

        $sql = 'SELECT * FROM `' . $table . '`';
        $params = [];
        if ($search !== '' && $textColumns) {
            $conditions = [];
            foreach ($textColumns as $column) {
                $conditions[] = 'CAST(`' . str_replace('`', '``', $column['COLUMN_NAME']) . '` AS CHAR) LIKE ?';
                $params[] = '%' . $search . '%';
            }
            $sql .= ' WHERE ' . implode(' OR ', $conditions);
        }
        $sql .= ' LIMIT 100';
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $rows = $stmt->fetchAll();

    } catch (Throwable $e) {
        error_log('AeroNexus module error: ' . $e->getMessage());
        $error = $e instanceof RuntimeException
            ? $e->getMessage()
            : 'The operation could not be completed. Check required fields, references, and database constraints.';
    }
}

function recordKey(array $row, array $keys): string {
    $values = [];
    foreach ($keys as $key) {
        $values[$key] = $row[$key] ?? null;
    }
    return base64_encode((string)json_encode($values));
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= h($title) ?> | AeroNexus</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#050b16;color:#e5eef9;font-family:Arial,sans-serif}
header{background:#09182a;border-bottom:1px solid #1b3855;padding:18px 24px;display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap}
header a,.actions a{color:#58bdff;text-decoration:none}
main{max-width:1400px;margin:auto;padding:24px}
h1{font-size:24px;margin:0 0 8px}.muted{color:#91a9c2;font-size:13px}
.panel{background:#0a192a;border:1px solid #1b3855;border-radius:12px;padding:20px;margin:18px 0;overflow-x:auto}
input,select,button{background:#071426;border:1px solid #294968;color:#e5eef9;border-radius:7px;padding:10px}
button{background:#12639a;cursor:pointer}.danger{background:#71343b}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:14px}
.metric{background:#10243a;padding:18px;border-radius:10px}.metric strong{display:block;font-size:26px;color:#58bdff;margin-top:10px}
table{border-collapse:collapse;width:100%;font-size:13px;min-width:700px}th,td{text-align:left;padding:12px;border-bottom:1px solid #1b3855;vertical-align:top}th{color:#91a9c2}
.form-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:12px}.field{display:flex;flex-direction:column;gap:7px}.field label{font-size:12px;color:#91a9c2}
.actions{display:flex;gap:10px;align-items:center;flex-wrap:wrap}.notice{color:#70d8a7}.error{color:#ff9b9b}
@media(max-width:600px){main{padding:12px}.panel{padding:14px}h1{font-size:20px}}
</style>
</head>
<body>
<header>
<div><strong>AERONEXUS</strong><div class="muted">Aviation Management System</div></div>
<nav class="actions">
<a href="<?= h(APP_URL) ?>/dashboard.php">Dashboard</a>
<form method="post" action="<?= h(APP_URL) ?>/auth/logout.php">
<input type="hidden" name="csrf_token" value="<?= h($_SESSION['csrf_token']) ?>">
<button type="submit">Logout</button>
</form>
</nav>
</header>
<main>
<h1><?= h($title) ?></h1>
<p class="muted">Database-connected module · maximum 100 records per view</p>
<?php if ($notice): ?><p class="notice"><?= h($notice) ?></p><?php endif; ?>
<?php if ($error): ?><p class="error"><?= h($error) ?></p><?php endif; ?>

<?php if ($slug === 'reports'): ?>
<section class="grid">
<?php foreach ($reportData as $label => $value): ?>
<div class="metric"><?= h($label) ?><strong><?= $label === 'Payment Revenue' ? '$' . number_format((float)$value,2) : number_format((int)$value) ?></strong></div>
<?php endforeach; ?>
</section>
<?php else: ?>

<?php if (!$readOnly && $primaryKeys): ?>
<section class="panel">
<h2><?= $editRow ? 'Edit Record' : 'Add Record' ?></h2>
<form method="post">
<input type="hidden" name="csrf_token" value="<?= h($_SESSION['csrf_token']) ?>">
<input type="hidden" name="action" value="<?= $editRow ? 'update' : 'create' ?>">
<?php if ($editRow): foreach ($primaryKeys as $pk): ?>
<input type="hidden" name="pk[<?= h($pk) ?>]" value="<?= h($editRow[$pk]) ?>">
<?php endforeach; endif; ?>
<div class="form-grid">
<?php foreach ($columns as $column):
$name = $column['COLUMN_NAME'];
if (str_contains(strtolower($column['EXTRA']), 'generated')) continue;
if (str_contains(strtolower($column['EXTRA']), 'auto_increment')) continue;
if ($editRow && in_array($name, $primaryKeys, true)) continue;
$type = $column['DATA_TYPE'];
$inputType = in_array($type,['date'],true) ? 'date' : (in_array($type,['datetime','timestamp'],true) ? 'text' : (in_array($type,['int','bigint','smallint','decimal','float','double'],true) ? 'number' : 'text'));
?>
<div class="field">
<label><?= h($name) ?><?= $column['IS_NULLABLE'] === 'NO' && $column['COLUMN_DEFAULT'] === null ? ' *' : '' ?></label>
<?php if (isset($foreignOptions[$name])): ?>
<select name="fields[<?= h($name) ?>]" <?= $column['IS_NULLABLE'] === 'NO' && $column['COLUMN_DEFAULT'] === null ? 'required' : '' ?>>
<option value="">-- Select reference --</option>
<?php foreach ($foreignOptions[$name] as $optionId => $optionLabel): ?>
<option value="<?= h($optionId) ?>" <?= isset($editRow[$name]) && (string)$editRow[$name] === (string)$optionId ? 'selected' : '' ?>><?= h($optionLabel) ?> (ID: <?= h($optionId) ?>)</option>
<?php endforeach; ?>
<?php if ($editRow && isset($editRow[$name]) && !array_key_exists((string)$editRow[$name], $foreignOptions[$name])): ?>
<option value="<?= h($editRow[$name]) ?>" selected>Current reference (ID: <?= h($editRow[$name]) ?>)</option>
<?php endif; ?>
</select>
<?php else: ?>
<input
 name="fields[<?= h($name) ?>]"
 type="<?= h($inputType) ?>"
 <?= $inputType === 'number' ? 'step="any"' : '' ?>
 value="<?= h($editRow[$name] ?? '') ?>"
 <?= $column['IS_NULLABLE'] === 'NO' && $column['COLUMN_DEFAULT'] === null ? 'required' : '' ?>
>
<?php endif; ?>
</div>
<?php endforeach; ?>
</div>
<div class="actions" style="margin-top:16px">
<button type="submit"><?= $editRow ? 'Save Changes' : 'Create Record' ?></button>
<?php if ($editRow): ?><a href="<?= h($_SERVER['PHP_SELF']) ?>">Cancel edit</a><?php endif; ?>
</div>
</form>
</section>
<?php endif; ?>

<section class="panel">
<div class="actions" style="justify-content:space-between">
<h2>Records</h2>
<form method="get" class="actions">
<input name="q" placeholder="Search records..." value="<?= h($_GET['q'] ?? '') ?>">
<button type="submit">Search</button>
</form>
</div>
<table>
<thead><tr>
<?php foreach ($columns as $column): ?><th><?= h($column['COLUMN_NAME']) ?></th><?php endforeach; ?>
<?php if ($primaryKeys): ?><th>Actions</th><?php endif; ?>
</tr></thead>
<tbody>
<?php foreach ($rows as $row): ?>
<tr>
<?php foreach ($columns as $column): ?><td><?= h($row[$column['COLUMN_NAME']]) ?></td><?php endforeach; ?>
<?php if ($primaryKeys): ?>
<td class="actions">
<?php if (!$readOnly): ?>
<a href="?edit=<?= rawurlencode(recordKey($row,$primaryKeys)) ?>">Edit</a>
<?php if (!in_array($slug,['reservations','payments'],true)): ?>
<form method="post" onsubmit="return confirm('Delete this record? Related database constraints will be enforced.');">
<input type="hidden" name="csrf_token" value="<?= h($_SESSION['csrf_token']) ?>">
<input type="hidden" name="action" value="delete">
<?php foreach ($primaryKeys as $pk): ?><input type="hidden" name="pk[<?= h($pk) ?>]" value="<?= h($row[$pk]) ?>"><?php endforeach; ?>
<button class="danger" type="submit">Delete</button>
</form>
<?php endif; ?>
<?php else: ?><span class="muted">View only</span><?php endif; ?>
</td>
<?php endif; ?>
</tr>
<?php endforeach; ?>
<?php if (!$rows): ?><tr><td colspan="<?= count($columns)+1 ?>">No records found.</td></tr><?php endif; ?>
</tbody>
</table>
</section>
<?php endif; ?>
<p class="muted">AeroNexus · Protected database interface</p>
</main>
</body>
</html>