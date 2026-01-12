<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
    <meta http-equiv="Pragma" content="no-cache">
    <meta http-equiv="Expires" content="0">
    <title>Dashboard - Warung Ajib Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="assets/css/style.css?v=<?php echo time(); ?>">
</head>
<body>
    <div class="d-flex">
        <!-- Sidebar -->
        <div class="sidebar" style="width: 250px;">
            <div class="p-4 text-center">
                <img src="assets/images/logo.png" alt="Warung Ajib" style="width: 120px; height: 120px; object-fit: contain; margin-bottom: 16px;">
                <h5 class="text-white fw-bold mb-0">Warung Ajib Admin</h5>
            </div>
            <nav class="nav flex-column">
                <a class="nav-link active" href="dashboard.php">
                    <i class="bi bi-speedometer2"></i> Dashboard
                </a>
                <a class="nav-link" href="products.php">
                    <i class="bi bi-box-seam"></i> Produk
                </a>
                <a class="nav-link" href="orders.php">
                    <i class="bi bi-cart-check"></i> Pesanan
                </a>
                <a class="nav-link" href="customers.php">
                    <i class="bi bi-people"></i> Pelanggan
                </a>
                <a class="nav-link" href="reports.php">
                    <i class="bi bi-file-earmark-text"></i> Laporan
                </a>
                <hr class="my-3 mx-3 bg-white">
                <a class="nav-link" href="process/logout.php">
                    <i class="bi bi-box-arrow-right"></i> Logout
                </a>
            </nav>
        </div>

        <!-- Main Content -->
        <div class="flex-grow-1">
            <!-- Top Bar -->
            <nav class="navbar navbar-light bg-white shadow-sm">
                <div class="container-fluid">
                    <span class="navbar-text">
                        Selamat datang, <strong><?php echo $_SESSION['admin_name']; ?></strong>
                    </span>
                    <div class="d-flex align-items-center">
                        <span class="me-3 text-muted">
                            <i class="bi bi-person-circle fs-5"></i>
                        </span>
                    </div>
                </div>
            </nav>

            <!-- Page Content -->
            <div class="p-4">
