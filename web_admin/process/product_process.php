<?php
session_start();
error_reporting(E_ALL);
ini_set('display_errors', 1);
header('Content-Type: application/json');

// Log semua request
error_log("=== PRODUCT PROCESS DEBUG ===");
error_log("POST: " . print_r($_POST, true));
error_log("FILES: " . print_r($_FILES, true));
error_log("SESSION: " . print_r($_SESSION, true));

if (!isset($_SESSION['admin_id'])) {
    error_log("ERROR: No admin session");
    echo json_encode(['success' => false, 'message' => 'Unauthorized']);
    exit;
}

require_once '../../backend_api/config/database.php';
$database = new Database();
$db = $database->getConnection();

$action = isset($_POST['action']) ? $_POST['action'] : '';
error_log("Action: $action");

try {
    if ($action === 'add') {
        error_log("Processing ADD action");
        // Add new product
        $name = isset($_POST['name']) ? trim($_POST['name']) : '';
        $description = isset($_POST['description']) ? trim($_POST['description']) : '';
        $price = isset($_POST['price']) ? floatval($_POST['price']) : 0;
        $stock = isset($_POST['stock']) ? intval($_POST['stock']) : 0;
        $category = isset($_POST['category']) ? trim($_POST['category']) : '';
        
        error_log("Data - Name: $name, Category: $category, Price: $price, Stock: $stock");
        
        if (empty($name) || empty($description) || empty($category)) {
            error_log("ERROR: Data tidak lengkap - Name: '$name', Desc: '$description', Category: '$category'");
            echo json_encode(['success' => false, 'message' => 'Data tidak lengkap']);
            exit;
        }
        
        error_log("Validation passed, processing image...");
        
        // Handle image upload (optional)
        $image = 'default.jpg';
        if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
            error_log("Image file detected, processing upload...");
            $target_dir = "../../uploads/products/";
            if (!file_exists($target_dir)) {
                mkdir($target_dir, 0777, true);
                error_log("Created directory: $target_dir");
            }
            
            $file_extension = strtolower(pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION));
            $allowed_extensions = ['jpg', 'jpeg', 'png', 'gif'];
            
            if (in_array($file_extension, $allowed_extensions)) {
                $new_filename = uniqid() . '.' . $file_extension;
                $target_file = $target_dir . $new_filename;
                
                if (move_uploaded_file($_FILES['image']['tmp_name'], $target_file)) {
                    $image = 'uploads/products/' . $new_filename;
                    error_log("Image uploaded successfully: $image");
                } else {
                    error_log("ERROR: Failed to move uploaded file");
                }
            } else {
                error_log("ERROR: Invalid file extension: $file_extension");
            }
        } else {
            error_log("No image uploaded or upload error, using default.jpg");
        }
        
        error_log("Inserting to database with image: $image");
        
        $query = "INSERT INTO products (name, description, price, stock, category, image) 
                  VALUES (:name, :description, :price, :stock, :category, :image)";
        $stmt = $db->prepare($query);
        $stmt->bindParam(':name', $name);
        $stmt->bindParam(':description', $description);
        $stmt->bindParam(':price', $price);
        $stmt->bindParam(':stock', $stock);
        $stmt->bindParam(':category', $category);
        $stmt->bindParam(':image', $image);
        
        if ($stmt->execute()) {
            error_log("SUCCESS: Product added successfully");
            echo json_encode(['success' => true, 'message' => 'Produk berhasil ditambahkan']);
        } else {
            error_log("ERROR: Failed to execute query - " . print_r($stmt->errorInfo(), true));
            echo json_encode(['success' => false, 'message' => 'Gagal menambahkan produk']);
        }
        
    } elseif ($action === 'edit') {
        // Edit existing product
        $id = $_POST['id'];
        $name = $_POST['name'];
        $description = $_POST['description'];
        $price = $_POST['price'];
        $stock = $_POST['stock'];
        $category = $_POST['category'];
        
        // Handle image upload
        $image_update = '';
        if (isset($_FILES['image']) && $_FILES['image']['error'] === 0) {
            $target_dir = "../../uploads/products/";
            if (!file_exists($target_dir)) {
                mkdir($target_dir, 0777, true);
            }
            
            $file_extension = pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION);
            $new_filename = uniqid() . '.' . $file_extension;
            $target_file = $target_dir . $new_filename;
            
            if (move_uploaded_file($_FILES['image']['tmp_name'], $target_file)) {
                $image_update = ", image = 'uploads/products/" . $new_filename . "'";
            }
        }
        
        $query = "UPDATE products SET 
                  name = :name, 
                  description = :description, 
                  price = :price, 
                  stock = :stock, 
                  category = :category
                  $image_update
                  WHERE id = :id";
        $stmt = $db->prepare($query);
        $stmt->bindParam(':name', $name);
        $stmt->bindParam(':description', $description);
        $stmt->bindParam(':price', $price);
        $stmt->bindParam(':stock', $stock);
        $stmt->bindParam(':category', $category);
        $stmt->bindParam(':id', $id);
        
        if ($stmt->execute()) {
            echo json_encode(['success' => true, 'message' => 'Produk berhasil diupdate']);
        } else {
            echo json_encode(['success' => false, 'message' => 'Gagal mengupdate produk']);
        }
        
    } elseif ($action === 'delete') {
        // Delete product
        $id = $_POST['id'];
        
        $query = "DELETE FROM products WHERE id = :id";
        $stmt = $db->prepare($query);
        $stmt->bindParam(':id', $id);
        
        if ($stmt->execute()) {
            echo json_encode(['success' => true, 'message' => 'Produk berhasil dihapus']);
        } else {
            echo json_encode(['success' => false, 'message' => 'Gagal menghapus produk']);
        }
    } else {
        error_log("ERROR: Invalid action - '$action'");
        echo json_encode(['success' => false, 'message' => 'Action tidak valid']);
    }
    
} catch (PDOException $e) {
    error_log("PDO ERROR: " . $e->getMessage());
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
} catch (Exception $e) {
    error_log("GENERAL ERROR: " . $e->getMessage());
    echo json_encode(['success' => false, 'message' => $e->getMessage()]);
}
?>
