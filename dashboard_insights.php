<?php
// Dashboard insights: database-backed summaries only.
if (!isset($_SESSION['user_id']) || !isset($pdo) || !($pdo instanceof PDO)) {
    return;
}

$insightBookings = [];
$insightPayments = [];
$insightActivities = [];
$insightError = false;

try {
    $insightBookings = $pdo->query("
        SELECT Booking_Status AS label, COUNT(*) AS total
        FROM booking
        GROUP BY Booking_Status
        ORDER BY Booking_Status
    ")->fetchAll(PDO::FETCH_ASSOC);

    $insightPayments = $pdo->query("
        SELECT Payment_Status AS label, COUNT(*) AS total,
               SUM(Payment_Amount) AS amount,
               Currency_Code AS currency
        FROM payment
        GROUP BY Payment_Status, Currency_Code
        ORDER BY Payment_Status, Currency_Code
    ")->fetchAll(PDO::FETCH_ASSOC);

    $insightActivities = $pdo->query("
        SELECT Audit_ID, Action_Type, Table_Name, Record_ID,
               New_Value, Action_Timestamp
        FROM audit_log
        ORDER BY Audit_ID DESC
        LIMIT 6
    ")->fetchAll(PDO::FETCH_ASSOC);
} catch (Throwable $e) {
    $insightError = true;
}

$bookingMax = 1;
foreach ($insightBookings as $item) {
    $bookingMax = max($bookingMax, (int)$item['total']);
}

$paymentMax = 1;
foreach ($insightPayments as $item) {
    $paymentMax = max($paymentMax, (int)$item['total']);
}

$escInsight = static function ($value): string {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
};
?>

<style>
.aero-insights {
    margin: 28px 0 32px;
    color: #e8f1ff;
}
.aero-insights * { box-sizing: border-box; }
.aero-insights .insight-heading {
    margin-bottom: 18px;
}
.aero-insights .insight-heading h2 {
    margin: 0 0 6px;
    font-size: 21px;
}
.aero-insights .insight-heading p {
    margin: 0;
    color: #91a5bf;
    font-size: 13px;
}
.aero-insights .insight-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 18px;
}
.aero-insights .insight-panel {
    min-width: 0;
    padding: 22px;
    border: 1px solid #1c3048;
    border-radius: 14px;
    background: #0a1627;
}
.aero-insights .insight-panel h3 {
    margin: 0 0 5px;
    font-size: 16px;
}
.aero-insights .insight-subtitle {
    color: #91a5bf;
    font-size: 12px;
    margin-bottom: 22px;
}
.aero-insights .bar-row {
    margin: 17px 0;
}
.aero-insights .bar-meta {
    display: flex;
    justify-content: space-between;
    gap: 12px;
    margin-bottom: 8px;
    font-size: 13px;
}
.aero-insights .bar-meta strong { color: #f1f6ff; }
.aero-insights .bar-track {
    height: 9px;
    overflow: hidden;
    border-radius: 10px;
    background: #17283e;
}
.aero-insights .bar-fill {
    height: 100%;
    min-width: 2px;
    border-radius: 10px;
    background: linear-gradient(90deg, #1685d5, #48c4ff);
}
.aero-insights .payment-fill {
    background: linear-gradient(90deg, #087e83, #39d6b0);
}
.aero-insights .activity-list {
    display: grid;
    gap: 0;
}
.aero-insights .activity-item {
    padding: 14px 0;
    border-bottom: 1px solid #1c3048;
}
.aero-insights .activity-item:last-child { border-bottom: 0; }
.aero-insights .activity-title {
    font-size: 13px;
    font-weight: 600;
    color: #e8f1ff;
}
.aero-insights .activity-detail {
    margin-top: 5px;
    color: #91a5bf;
    font-size: 12px;
    overflow-wrap: anywhere;
}
.aero-insights .empty-state {
    padding: 18px 0;
    color: #91a5bf;
    font-size: 13px;
    line-height: 1.6;
}
.aero-insights .insight-warning {
    color: #ffc66d;
    font-size: 13px;
}
@media(max-width: 760px) {
    .aero-insights .insight-grid { grid-template-columns: 1fr; }
    .aero-insights .insight-panel { padding: 17px; }
}
</style>

<section class="aero-insights">
    <div class="insight-heading">
        <h2>Operational Insights</h2>
        <p>Live summaries generated from the AeroNexus database</p>
    </div>

    <?php if ($insightError): ?>
        <p class="insight-warning">
            Some insight data could not be loaded. Please check the database connection.
        </p>
    <?php else: ?>
        <div class="insight-grid">
            <section class="insight-panel">
                <h3>Booking Status Distribution</h3>
                <div class="insight-subtitle">Recorded bookings by current status</div>

                <?php if (!$insightBookings): ?>
                    <div class="empty-state">No booking records available.</div>
                <?php else: ?>
                    <?php foreach ($insightBookings as $item):
                        $count = (int)$item['total'];
                        $width = ($count / $bookingMax) * 100;
                    ?>
                        <div class="bar-row">
                            <div class="bar-meta">
                                <span><?= $escInsight($item['label']) ?></span>
                                <strong><?= $count ?></strong>
                            </div>
                            <div class="bar-track">
                                <div class="bar-fill"
                                     style="width: <?= $width ?>%"></div>
                            </div>
                        </div>
                    <?php endforeach; ?>
                <?php endif; ?>
            </section>

            <section class="insight-panel">
                <h3>Payment Status Distribution</h3>
                <div class="insight-subtitle">Payment count and recorded amounts by currency</div>

                <?php if (!$insightPayments): ?>
                    <div class="empty-state">No payment records available.</div>
                <?php else: ?>
                    <?php foreach ($insightPayments as $item):
                        $count = (int)$item['total'];
                        $width = ($count / $paymentMax) * 100;
                    ?>
                        <div class="bar-row">
                            <div class="bar-meta">
                                <span><?= $escInsight($item['label']) ?></span>
                                <strong><?= $count ?></strong>
                            </div>
                            <div class="bar-track">
                                <div class="bar-fill payment-fill"
                                     style="width: <?= $width ?>%"></div>
                            </div>
                            <div class="activity-detail">
                                <?= $escInsight($item['currency']) ?>
                                <?= number_format((float)$item['amount'], 2) ?>
                            </div>
                        </div>
                    <?php endforeach; ?>
                <?php endif; ?>
            </section>

            <section class="insight-panel">
                <h3>Recorded Audit Activity</h3>
                <div class="insight-subtitle">
                    Latest entries stored in the audit log
                </div>

                <?php if (!$insightActivities): ?>
                    <div class="empty-state">
                        No audit activities have been recorded yet.
                    </div>
                <?php else: ?>
                    <div class="activity-list">
                        <?php foreach ($insightActivities as $activity):
                            $table = (string)$activity['Table_Name'];
                            $action = strtoupper((string)$activity['Action_Type']);
                            $newValue = json_decode(
                                (string)($activity['New_Value'] ?? ''),
                                true
                            );
                            $username = is_array($newValue)
                                ? ($newValue['username'] ?? null)
                                : null;

                            if ($action === 'INSERT' && strtolower($table) === 'system_user') {
                                $title = 'System account record created';
                            } elseif ($action === 'INSERT') {
                                $title = $table . ' record created';
                            } elseif ($action === 'UPDATE') {
                                $title = $table . ' record updated';
                            } elseif ($action === 'DELETE') {
                                $title = $table . ' record deleted';
                            } else {
                                $title = $action . ' — ' . $table;
                            }
                        ?>
                            <div class="activity-item">
                                <div class="activity-title">
                                    <?= $escInsight($title) ?>
                                </div>
                                <div class="activity-detail">
                                    Record #<?= $escInsight($activity['Record_ID']) ?>
                                    <?php if ($username): ?>
                                        · <?= $escInsight($username) ?>
                                    <?php endif; ?>
                                    · <?= $escInsight($activity['Action_Timestamp']) ?>
                                </div>
                            </div>
                        <?php endforeach; ?>
                    </div>

                    <?php
                    $onlySetupEntries = count(array_filter(
                        $insightActivities,
                        static fn($a) =>
                            strtolower((string)$a['Table_Name']) === 'system_user'
                            && strtoupper((string)$a['Action_Type']) === 'INSERT'
                    )) === count($insightActivities);
                    ?>
                    <?php if ($onlySetupEntries): ?>
                        <div class="empty-state">
                            The currently recorded audit entries are system account
                            setup records. No booking or payment audit events are
                            recorded yet.
                        </div>
                    <?php endif; ?>
                <?php endif; ?>
            </section>
        </div>
    <?php endif; ?>
</section>