<?php
require_once __DIR__ . '/includes/auth.php';
requireLogin();
$db = getDB();
$pageTitle = 'Dashboard';

// Stats
$total      = $db->query("SELECT COUNT(*) FROM computers")->fetchColumn();
$active     = $db->query("SELECT COUNT(*) FROM computers WHERE status='Active'")->fetchColumn();
$repair     = $db->query("SELECT COUNT(*) FROM computers WHERE status='Under Repair'")->fetchColumn();
$retired    = $db->query("SELECT COUNT(*) FROM computers WHERE status='Retired'")->fetchColumn();
$inStorage  = $db->query("SELECT COUNT(*) FROM computers WHERE status='In Storage'")->fetchColumn();
$totalValue = $db->query("SELECT COALESCE(SUM(purchase_price),0) FROM computers")->fetchColumn();
$etrCount   = $db->query("SELECT COUNT(*) FROM computers WHERE type='ETR Machine'")->fetchColumn();
$laptops    = $db->query("SELECT COUNT(*) FROM computers WHERE type='Laptop'")->fetchColumn();
$expiring   = $db->query("SELECT COUNT(*) FROM computers WHERE warranty_expiry BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 90 DAY)")->fetchColumn();
$expired    = $db->query("SELECT COUNT(*) FROM computers WHERE warranty_expiry < CURDATE() AND warranty_expiry IS NOT NULL")->fetchColumn();

// By type
$byType = $db->query("SELECT type, COUNT(*) as cnt FROM computers GROUP BY type ORDER BY cnt DESC")->fetchAll();

// By status
$byStatus = $db->query("SELECT status, COUNT(*) as cnt FROM computers GROUP BY status")->fetchAll();

// Recent computers
$recent = $db->query("SELECT c.*, d.name as dept_name FROM computers c LEFT JOIN departments d ON c.department_id=d.id ORDER BY c.created_at DESC LIMIT 8")->fetchAll();

// Warranty expiring in 90 days
$expiringList = $db->query("SELECT c.*, d.name as dept_name FROM computers c LEFT JOIN departments d ON c.department_id=d.id WHERE c.warranty_expiry BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 90 DAY) ORDER BY c.warranty_expiry ASC LIMIT 5")->fetchAll();

// Recent maintenance
$recentMaint = $db->query("SELECT m.*, c.asset_tag, c.brand, c.model, c.type FROM maintenance_logs m JOIN computers c ON m.computer_id=c.id ORDER BY m.maintenance_date DESC LIMIT 6")->fetchAll();

// Dept breakdown
$deptBreakdown = $db->query("SELECT d.name, COUNT(c.id) as cnt FROM departments d LEFT JOIN computers c ON c.department_id=d.id GROUP BY d.id ORDER BY cnt DESC LIMIT 7")->fetchAll();

require_once __DIR__ . '/includes/header.php';
?>

<!-- ── Stat Cards ── -->
<div class="stats-grid">
    <a href="pages/computers.php" class="stat-card" style="text-decoration:none;color:inherit;">
        <div class="stat-card-top">
            <div class="stat-icon-wrap orange"><i class="fa fa-desktop"></i></div>
            <span class="stat-trend up">&uarr; <?= $total ?></span>
        </div>
        <div class="stat-value" data-target="<?= $total ?>"><?= $total ?></div>
        <div class="stat-label">Total Assets</div>
    </a>
    <a href="pages/computers.php?status=Active" class="stat-card" style="text-decoration:none;color:inherit;">
        <div class="stat-card-top">
            <div class="stat-icon-wrap green"><i class="fa fa-circle-check"></i></div>
        </div>
        <div class="stat-value" data-target="<?= $active ?>"><?= $active ?></div>
        <div class="stat-label">Active</div>
    </a>
    <a href="pages/computers.php?status=Under+Repair" class="stat-card" style="text-decoration:none;color:inherit;">
        <div class="stat-card-top">
            <div class="stat-icon-wrap amber"><i class="fa fa-wrench"></i></div>
            <?php if ($repair > 0): ?><span class="stat-trend warn"><?= $repair ?> unit<?= $repair>1?'s':'' ?></span><?php endif; ?>
        </div>
        <div class="stat-value" data-target="<?= $repair ?>"><?= $repair ?></div>
        <div class="stat-label">Under Repair</div>
    </a>
    <a href="pages/computers.php?type=ETR+Machine" class="stat-card" style="text-decoration:none;color:inherit;">
        <div class="stat-card-top">
            <div class="stat-icon-wrap black"><i class="fa fa-receipt"></i></div>
        </div>
        <div class="stat-value" data-target="<?= $etrCount ?>"><?= $etrCount ?></div>
        <div class="stat-label">ETR Machines</div>
    </a>
    <div class="stat-card">
        <div class="stat-card-top">
            <div class="stat-icon-wrap blue"><i class="fa fa-money-bill-wave"></i></div>
        </div>
        <div class="stat-value compact">KES <?= number_format((float)$totalValue/1000, 0) ?>K</div>
        <div class="stat-label">Total Asset Value</div>
    </div>
    <a href="pages/reports.php" class="stat-card" style="text-decoration:none;color:inherit;">
        <div class="stat-card-top">
            <div class="stat-icon-wrap red"><i class="fa fa-triangle-exclamation"></i></div>
            <?php if ($expiring > 0): ?><span class="stat-trend warn"><?= $expiring ?> expiring</span><?php endif; ?>
        </div>
        <div class="stat-value" data-target="<?= $expired ?>"><?= $expired ?></div>
        <div class="stat-label">Expired Warranties</div>
    </a>
</div>

<?php if (!empty($expiringList)): ?>
<!-- Warranty alert banner -->
<div class="alert alert-warning" style="margin-bottom:24px;">
    <span class="alert-icon"><i class="fa fa-clock"></i></span>
    <div class="alert-content">
        <strong><?= count($expiringList) ?> warranty<?= count($expiringList)>1?'ies':'', ''?> expiring within 90 days</strong>
        <div style="display:flex;flex-wrap:wrap;gap:8px;margin-top:8px;">
            <?php foreach ($expiringList as $w): ?>
            <a href="pages/computers.php?view=<?= $w['id'] ?>" style="background:#fff;border:1px solid #f59e0b;border-radius:6px;padding:5px 10px;font-size:12.5px;text-decoration:none;color:var(--warning);font-weight:600;">
                <i class="fa fa-tag"></i> <?= htmlspecialchars($w['asset_tag']) ?> — <?= date('d M Y', strtotime($w['warranty_expiry'])) ?>
            </a>
            <?php endforeach; ?>
        </div>
    </div>
</div>
<?php endif; ?>

<!-- ── Main grid ── -->
<div style="display:grid;grid-template-columns:3fr 2fr;gap:22px;margin-bottom:22px;">

    <!-- Recent equipment -->
    <div class="card">
        <div class="card-header">
            <h3>
                <span class="ch-icon"><i class="fa fa-clock"></i></span>
                Recently Added
            </h3>
            <a href="pages/computers.php" class="btn btn-secondary btn-sm">View All</a>
        </div>
        <div class="table-responsive">
        <table>
            <thead><tr><th>Asset Tag</th><th>Equipment</th><th>Type</th><th>Status</th></tr></thead>
            <tbody>
            <?php if (empty($recent)): ?>
            <tr><td colspan="4" class="empty-state" style="padding:28px;"><i class="fa fa-desktop" style="font-size:24px;display:block;margin:0 auto 8px;"></i>No assets yet</td></tr>
            <?php endif; ?>
            <?php foreach ($recent as $r):
                $typeLower = strtolower(str_replace(' ', '', $r['type'] ?? ''));
                $typeClass = in_array($typeLower, ['desktop','laptop','server','workstation','tablet','etrmachine','printer','networkdevice','ups','phone','scanner']) ? $typeLower : 'other';
                $statusMap = ['Active'=>'badge-active','In Storage'=>'badge-storage','Under Repair'=>'badge-repair','Retired'=>'badge-retired','Stolen'=>'badge-stolen'];
            ?>
            <tr>
                <td><span class="td-mono"><?= htmlspecialchars($r['asset_tag']) ?></span></td>
                <td>
                    <div style="font-weight:600;font-size:13px;"><?= htmlspecialchars(($r['brand']??'').' '.($r['model']??'')) ?: htmlspecialchars($r['computer_name']??'—') ?></div>
                    <div style="font-size:11.5px;color:var(--muted);"><?= htmlspecialchars($r['dept_name'] ?? 'No department') ?></div>
                </td>
                <td><span class="type-tag <?= $typeClass ?>"><?= htmlspecialchars($r['type']) ?></span></td>
                <td><span class="badge <?= $statusMap[$r['status']] ?? 'badge-storage' ?>"><?= $r['status'] ?></span></td>
            </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
        </div>
    </div>

    <!-- Charts -->
    <div style="display:flex;flex-direction:column;gap:18px;">
        <!-- By type -->
        <div class="card" style="margin-bottom:0;">
            <div class="card-header">
                <h3><span class="ch-icon"><i class="fa fa-chart-bar"></i></span> By Type</h3>
            </div>
            <div class="card-body">
                <div class="chart-bar-group">
                <?php
                $maxType = max(array_column($byType, 'cnt') ?: [1]);
                $typeColors = ['Laptop'=>'blue','Desktop'=>'orange','Server'=>'black','ETR Machine'=>'black','Workstation'=>'green','Tablet'=>'blue','Printer'=>'','Other'=>''];
                foreach ($byType as $r):
                    $pct = round($r['cnt'] / $maxType * 100);
                    $cls = $typeColors[$r['type']] ?? '';
                ?>
                    <div class="chart-bar-item">
                        <span class="bar-label"><?= htmlspecialchars($r['type']) ?></span>
                        <div class="bar-track">
                            <div class="bar-fill <?= $cls ?>" style="width:<?= $pct ?>%"><?= $r['cnt'] ?></div>
                        </div>
                    </div>
                <?php endforeach; ?>
                <?php if (empty($byType)): ?>
                <p style="color:var(--muted);font-size:13px;text-align:center;padding:16px 0;">No data yet</p>
                <?php endif; ?>
                </div>
            </div>
        </div>

        <!-- By dept -->
        <div class="card" style="margin-bottom:0;">
            <div class="card-header">
                <h3><span class="ch-icon"><i class="fa fa-building"></i></span> By Department</h3>
            </div>
            <div class="card-body">
                <div class="chart-bar-group">
                <?php
                $maxDept = max(array_column($deptBreakdown, 'cnt') ?: [1]);
                foreach ($deptBreakdown as $r):
                    $pct = $r['cnt'] > 0 ? round($r['cnt'] / $maxDept * 100) : 0;
                ?>
                    <div class="chart-bar-item">
                        <span class="bar-label" style="font-size:11.5px;"><?= htmlspecialchars(substr($r['name'],0,16)) ?><?= strlen($r['name'])>16?'…':'' ?></span>
                        <div class="bar-track">
                            <div class="bar-fill orange" style="width:<?= $pct ?>%"><?= $r['cnt'] ?></div>
                        </div>
                    </div>
                <?php endforeach; ?>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Recent Maintenance -->
<div class="card">
    <div class="card-header">
        <h3><span class="ch-icon"><i class="fa fa-wrench"></i></span> Recent Maintenance</h3>
        <a href="pages/maintenance.php" class="btn btn-secondary btn-sm">View All</a>
    </div>
    <?php if (empty($recentMaint)): ?>
    <div class="empty-state">
        <i class="fa fa-wrench"></i>
        <h4>No maintenance records</h4>
        <p>Maintenance logs will appear here once added.</p>
    </div>
    <?php else: ?>
    <div class="table-responsive">
    <table>
        <thead><tr><th>Date</th><th>Asset</th><th>Device</th><th>Type</th><th>Performed By</th><th>Cost</th></tr></thead>
        <tbody>
        <?php foreach ($recentMaint as $m): ?>
        <tr>
            <td style="font-size:12.5px;white-space:nowrap;"><?= date('d M Y', strtotime($m['maintenance_date'])) ?></td>
            <td><span class="td-mono"><?= htmlspecialchars($m['asset_tag']) ?></span></td>
            <td style="font-size:13px;"><?= htmlspecialchars(($m['brand']??'').' '.($m['model']??'')) ?: htmlspecialchars($m['type']??'') ?></td>
            <td><span class="badge badge-repair"><?= $m['maintenance_type'] ?></span></td>
            <td style="font-size:13px;color:var(--muted);"><?= htmlspecialchars($m['performed_by'] ?? '—') ?></td>
            <td style="font-weight:600;"><?= $m['cost'] > 0 ? 'KES '.number_format($m['cost']) : '—' ?></td>
        </tr>
        <?php endforeach; ?>
        </tbody>
    </table>
    </div>
    <?php endif; ?>
</div>

<?php require_once __DIR__ . '/includes/footer.php'; ?>
