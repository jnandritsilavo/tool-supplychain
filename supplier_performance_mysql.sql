-- =============================================
-- ANALYSEUR DE PERFORMANCE FOURNISSEURS
-- Script MySQL
-- Version: 1.0
-- =============================================

-- Création de la base de données
CREATE DATABASE IF NOT EXISTS supplier_performance_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE supplier_performance_db;

-- =============================================
-- TABLE: suppliers
-- Stockage des informations fournisseurs
-- =============================================
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_code VARCHAR(20) NOT NULL UNIQUE,
    company_name VARCHAR(200) NOT NULL,
    contact_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    city VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    category VARCHAR(50),
    certification_level VARCHAR(50),
    payment_terms INT DEFAULT 30,
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',
    registration_date DATE NOT NULL,
    last_evaluation_date DATE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_category (category),
    INDEX idx_company_name (company_name)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: products
-- Catalogue des produits/services
-- =============================================
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_code VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(200) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    unit_of_measure VARCHAR(20),
    standard_price DECIMAL(15, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_product_code (product_code)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: purchase_orders
-- Gestion des commandes d'achat
-- =============================================
CREATE TABLE purchase_orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_number VARCHAR(50) NOT NULL UNIQUE,
    supplier_id INT NOT NULL,
    order_date DATE NOT NULL,
    expected_delivery_date DATE NOT NULL,
    actual_delivery_date DATE,
    total_amount DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    status ENUM('pending', 'confirmed', 'delivered', 'cancelled') DEFAULT 'pending',
    priority ENUM('low', 'medium', 'high', 'urgent') DEFAULT 'medium',
    delivery_delay_days INT DEFAULT 0,
    notes TEXT,
    created_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE RESTRICT,
    INDEX idx_supplier_id (supplier_id),
    INDEX idx_order_date (order_date),
    INDEX idx_status (status),
    INDEX idx_expected_delivery (expected_delivery_date)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: order_items
-- Détail des lignes de commande
-- =============================================
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity DECIMAL(15, 3) NOT NULL,
    unit_price DECIMAL(15, 2) NOT NULL,
    line_total DECIMAL(15, 2) NOT NULL,
    received_quantity DECIMAL(15, 3) DEFAULT 0,
    rejected_quantity DECIMAL(15, 3) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES purchase_orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT,
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: quality_controls
-- Contrôles qualité à la réception
-- =============================================
CREATE TABLE quality_controls (
    control_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    control_date DATE NOT NULL,
    inspector_name VARCHAR(100),
    items_inspected INT NOT NULL,
    items_passed INT NOT NULL,
    items_failed INT NOT NULL,
    conformity_rate DECIMAL(5, 2) GENERATED ALWAYS AS (
        CASE 
            WHEN items_inspected > 0 THEN (items_passed / items_inspected * 100)
            ELSE 0 
        END
    ) STORED,
    defect_category VARCHAR(100),
    severity ENUM('minor', 'major', 'critical') DEFAULT 'minor',
    corrective_action_required BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES purchase_orders(order_id) ON DELETE CASCADE,
    INDEX idx_order_id (order_id),
    INDEX idx_control_date (control_date),
    INDEX idx_severity (severity)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: incidents
-- Enregistrement des incidents fournisseurs
-- =============================================
CREATE TABLE incidents (
    incident_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    order_id INT,
    incident_date DATE NOT NULL,
    incident_type VARCHAR(100) NOT NULL,
    severity ENUM('low', 'medium', 'high', 'critical') DEFAULT 'medium',
    description TEXT NOT NULL,
    root_cause TEXT,
    resolution_status ENUM('open', 'in_progress', 'resolved', 'closed') DEFAULT 'open',
    resolution_date DATE,
    resolution_time_days INT,
    corrective_actions TEXT,
    financial_impact DECIMAL(15, 2),
    reported_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE RESTRICT,
    FOREIGN KEY (order_id) REFERENCES purchase_orders(order_id) ON DELETE SET NULL,
    INDEX idx_supplier_id (supplier_id),
    INDEX idx_incident_date (incident_date),
    INDEX idx_status (resolution_status),
    INDEX idx_severity (severity)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: performance_metrics
-- Calcul et stockage des métriques de performance
-- =============================================
CREATE TABLE performance_metrics (
    metric_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    evaluation_period_start DATE NOT NULL,
    evaluation_period_end DATE NOT NULL,
    total_orders INT DEFAULT 0,
    on_time_deliveries INT DEFAULT 0,
    late_deliveries INT DEFAULT 0,
    average_delay_days DECIMAL(10, 2) DEFAULT 0,
    on_time_delivery_rate DECIMAL(5, 2) DEFAULT 0,
    total_items_received INT DEFAULT 0,
    total_items_passed INT DEFAULT 0,
    total_items_failed INT DEFAULT 0,
    quality_conformity_rate DECIMAL(5, 2) DEFAULT 0,
    total_incidents INT DEFAULT 0,
    critical_incidents INT DEFAULT 0,
    average_resolution_time_days DECIMAL(10, 2) DEFAULT 0,
    price_variance_percentage DECIMAL(5, 2) DEFAULT 0,
    overall_performance_score DECIMAL(5, 2) DEFAULT 0,
    performance_grade ENUM('A', 'B', 'C', 'D', 'F') DEFAULT 'C',
    calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE CASCADE,
    INDEX idx_supplier_id (supplier_id),
    INDEX idx_period (evaluation_period_start, evaluation_period_end),
    INDEX idx_score (overall_performance_score),
    INDEX idx_grade (performance_grade),
    UNIQUE KEY unique_supplier_period (supplier_id, evaluation_period_start, evaluation_period_end)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: performance_weights
-- Pondération des critères de performance
-- =============================================
CREATE TABLE performance_weights (
    weight_id INT AUTO_INCREMENT PRIMARY KEY,
    criteria_name VARCHAR(100) NOT NULL UNIQUE,
    weight_percentage DECIMAL(5, 2) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_weight_range CHECK (weight_percentage >= 0 AND weight_percentage <= 100)
) ENGINE=InnoDB;

-- =============================================
-- TABLE: alerts
-- Système d'alertes automatiques
-- =============================================
CREATE TABLE alerts (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    alert_type VARCHAR(100) NOT NULL,
    severity ENUM('info', 'warning', 'critical') DEFAULT 'warning',
    message TEXT NOT NULL,
    alert_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN DEFAULT FALSE,
    acknowledged_by VARCHAR(100),
    acknowledged_at TIMESTAMP NULL,
    related_order_id INT,
    related_incident_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE CASCADE,
    FOREIGN KEY (related_order_id) REFERENCES purchase_orders(order_id) ON DELETE SET NULL,
    FOREIGN KEY (related_incident_id) REFERENCES incidents(incident_id) ON DELETE SET NULL,
    INDEX idx_supplier_id (supplier_id),
    INDEX idx_alert_date (alert_date),
    INDEX idx_is_read (is_read),
    INDEX idx_severity (severity)
) ENGINE=InnoDB;

-- =============================================
-- INSERTION DES DONNÉES DE RÉFÉRENCE
-- =============================================

-- Pondération par défaut des critères
INSERT INTO performance_weights (criteria_name, weight_percentage, description) VALUES
('on_time_delivery', 30.00, 'Taux de livraison à temps'),
('quality_conformity', 35.00, 'Taux de conformité qualité'),
('incident_management', 20.00, 'Gestion des incidents et réactivité'),
('price_stability', 15.00, 'Respect des prix convenus');

-- =============================================
-- VUES UTILES
-- =============================================

-- Vue: Classement des fournisseurs par performance
CREATE OR REPLACE VIEW v_supplier_ranking AS
SELECT 
    s.supplier_id,
    s.supplier_code,
    s.company_name,
    s.category,
    s.status,
    pm.overall_performance_score,
    pm.performance_grade,
    pm.on_time_delivery_rate,
    pm.quality_conformity_rate,
    pm.total_orders,
    pm.total_incidents,
    pm.evaluation_period_start,
    pm.evaluation_period_end,
    RANK() OVER (ORDER BY pm.overall_performance_score DESC) as performance_rank
FROM suppliers s
LEFT JOIN (
    SELECT supplier_id, 
           overall_performance_score,
           performance_grade,
           on_time_delivery_rate,
           quality_conformity_rate,
           total_orders,
           total_incidents,
           evaluation_period_start,
           evaluation_period_end,
           ROW_NUMBER() OVER (PARTITION BY supplier_id ORDER BY evaluation_period_end DESC) as rn
    FROM performance_metrics
) pm ON s.supplier_id = pm.supplier_id AND pm.rn = 1
WHERE s.status = 'active'
ORDER BY pm.overall_performance_score DESC;

-- Vue: Résumé des commandes en cours
CREATE OR REPLACE VIEW v_active_orders_summary AS
SELECT 
    po.order_id,
    po.order_number,
    s.company_name as supplier_name,
    po.order_date,
    po.expected_delivery_date,
    po.actual_delivery_date,
    po.total_amount,
    po.status,
    po.priority,
    DATEDIFF(CURDATE(), po.expected_delivery_date) as days_overdue,
    CASE 
        WHEN po.actual_delivery_date IS NULL AND CURDATE() > po.expected_delivery_date THEN 'Overdue'
        WHEN po.actual_delivery_date IS NULL THEN 'On Track'
        WHEN po.actual_delivery_date <= po.expected_delivery_date THEN 'Delivered On Time'
        ELSE 'Delivered Late'
    END as delivery_status
FROM purchase_orders po
INNER JOIN suppliers s ON po.supplier_id = s.supplier_id
WHERE po.status IN ('pending', 'confirmed')
ORDER BY po.expected_delivery_date;

-- Vue: Incidents non résolus
CREATE OR REPLACE VIEW v_open_incidents AS
SELECT 
    i.incident_id,
    s.company_name as supplier_name,
    i.incident_date,
    i.incident_type,
    i.severity,
    i.description,
    i.resolution_status,
    DATEDIFF(CURDATE(), i.incident_date) as days_open,
    po.order_number
FROM incidents i
INNER JOIN suppliers s ON i.supplier_id = s.supplier_id
LEFT JOIN purchase_orders po ON i.order_id = po.order_id
WHERE i.resolution_status IN ('open', 'in_progress')
ORDER BY i.severity DESC, i.incident_date;

-- =============================================
-- PROCÉDURES STOCKÉES
-- =============================================

DELIMITER //

-- Procédure: Calculer les métriques de performance d'un fournisseur
CREATE PROCEDURE sp_calculate_supplier_performance(
    IN p_supplier_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    DECLARE v_total_orders INT DEFAULT 0;
    DECLARE v_on_time INT DEFAULT 0;
    DECLARE v_late INT DEFAULT 0;
    DECLARE v_avg_delay DECIMAL(10,2) DEFAULT 0;
    DECLARE v_total_items INT DEFAULT 0;
    DECLARE v_passed_items INT DEFAULT 0;
    DECLARE v_failed_items INT DEFAULT 0;
    DECLARE v_total_incidents INT DEFAULT 0;
    DECLARE v_critical_incidents INT DEFAULT 0;
    DECLARE v_avg_resolution DECIMAL(10,2) DEFAULT 0;
    DECLARE v_on_time_rate DECIMAL(5,2) DEFAULT 0;
    DECLARE v_quality_rate DECIMAL(5,2) DEFAULT 0;
    DECLARE v_overall_score DECIMAL(5,2) DEFAULT 0;
    DECLARE v_grade VARCHAR(1) DEFAULT 'C';
    
    -- Calcul des livraisons
    SELECT 
        COUNT(*),
        SUM(CASE WHEN actual_delivery_date <= expected_delivery_date THEN 1 ELSE 0 END),
        SUM(CASE WHEN actual_delivery_date > expected_delivery_date THEN 1 ELSE 0 END),
        AVG(CASE WHEN actual_delivery_date > expected_delivery_date 
            THEN DATEDIFF(actual_delivery_date, expected_delivery_date) 
            ELSE 0 END)
    INTO v_total_orders, v_on_time, v_late, v_avg_delay
    FROM purchase_orders
    WHERE supplier_id = p_supplier_id
        AND order_date BETWEEN p_start_date AND p_end_date
        AND actual_delivery_date IS NOT NULL;
    
    -- Calcul du taux de ponctualité
    IF v_total_orders > 0 THEN
        SET v_on_time_rate = (v_on_time / v_total_orders) * 100;
    END IF;
    
    -- Calcul de la qualité
    SELECT 
        COALESCE(SUM(items_inspected), 0),
        COALESCE(SUM(items_passed), 0),
        COALESCE(SUM(items_failed), 0)
    INTO v_total_items, v_passed_items, v_failed_items
    FROM quality_controls qc
    INNER JOIN purchase_orders po ON qc.order_id = po.order_id
    WHERE po.supplier_id = p_supplier_id
        AND qc.control_date BETWEEN p_start_date AND p_end_date;
    
    -- Calcul du taux de conformité
    IF v_total_items > 0 THEN
        SET v_quality_rate = (v_passed_items / v_total_items) * 100;
    END IF;
    
    -- Calcul des incidents
    SELECT 
        COUNT(*),
        SUM(CASE WHEN severity = 'critical' THEN 1 ELSE 0 END),
        AVG(CASE WHEN resolution_time_days IS NOT NULL THEN resolution_time_days ELSE NULL END)
    INTO v_total_incidents, v_critical_incidents, v_avg_resolution
    FROM incidents
    WHERE supplier_id = p_supplier_id
        AND incident_date BETWEEN p_start_date AND p_end_date;
    
    -- Calcul du score global (basé sur les pondérations)
    SET v_overall_score = (
        (v_on_time_rate * 0.30) + 
        (v_quality_rate * 0.35) + 
        (CASE WHEN v_total_incidents = 0 THEN 100 
              WHEN v_total_incidents <= 2 THEN 80
              WHEN v_total_incidents <= 5 THEN 60
              ELSE 40 END * 0.20) +
        (100 * 0.15) -- Prix (simplifié pour cet exemple)
    );
    
    -- Attribution du grade
    SET v_grade = CASE
        WHEN v_overall_score >= 90 THEN 'A'
        WHEN v_overall_score >= 80 THEN 'B'
        WHEN v_overall_score >= 70 THEN 'C'
        WHEN v_overall_score >= 60 THEN 'D'
        ELSE 'F'
    END;
    
    -- Insertion ou mise à jour des métriques
    INSERT INTO performance_metrics (
        supplier_id, evaluation_period_start, evaluation_period_end,
        total_orders, on_time_deliveries, late_deliveries, average_delay_days,
        on_time_delivery_rate, total_items_received, total_items_passed,
        total_items_failed, quality_conformity_rate, total_incidents,
        critical_incidents, average_resolution_time_days, overall_performance_score,
        performance_grade
    ) VALUES (
        p_supplier_id, p_start_date, p_end_date,
        v_total_orders, v_on_time, v_late, v_avg_delay,
        v_on_time_rate, v_total_items, v_passed_items,
        v_failed_items, v_quality_rate, v_total_incidents,
        v_critical_incidents, v_avg_resolution, v_overall_score,
        v_grade
    )
    ON DUPLICATE KEY UPDATE
        total_orders = v_total_orders,
        on_time_deliveries = v_on_time,
        late_deliveries = v_late,
        average_delay_days = v_avg_delay,
        on_time_delivery_rate = v_on_time_rate,
        total_items_received = v_total_items,
        total_items_passed = v_passed_items,
        total_items_failed = v_failed_items,
        quality_conformity_rate = v_quality_rate,
        total_incidents = v_total_incidents,
        critical_incidents = v_critical_incidents,
        average_resolution_time_days = v_avg_resolution,
        overall_performance_score = v_overall_score,
        performance_grade = v_grade,
        calculated_at = CURRENT_TIMESTAMP;
        
END //

-- Procédure: Générer des alertes automatiques
CREATE PROCEDURE sp_generate_alerts()
BEGIN
    -- Alerte: Livraisons en retard
    INSERT INTO alerts (supplier_id, alert_type, severity, message, related_order_id)
    SELECT 
        po.supplier_id,
        'late_delivery',
        CASE 
            WHEN DATEDIFF(CURDATE(), po.expected_delivery_date) > 7 THEN 'critical'
            WHEN DATEDIFF(CURDATE(), po.expected_delivery_date) > 3 THEN 'warning'
            ELSE 'info'
        END,
        CONCAT('Commande ', po.order_number, ' en retard de ', 
               DATEDIFF(CURDATE(), po.expected_delivery_date), ' jours'),
        po.order_id
    FROM purchase_orders po
    WHERE po.status IN ('pending', 'confirmed')
        AND CURDATE() > po.expected_delivery_date
        AND NOT EXISTS (
            SELECT 1 FROM alerts a 
            WHERE a.related_order_id = po.order_id 
                AND a.alert_type = 'late_delivery'
                AND DATE(a.alert_date) = CURDATE()
        );
    
    -- Alerte: Performance en baisse
    INSERT INTO alerts (supplier_id, alert_type, severity, message)
    SELECT 
        pm.supplier_id,
        'performance_drop',
        'warning',
        CONCAT('Performance du fournisseur en baisse: Score ', 
               ROUND(pm.overall_performance_score, 1), ' (Grade ', pm.performance_grade, ')')
    FROM performance_metrics pm
    WHERE pm.overall_performance_score < 70
        AND pm.evaluation_period_end = (
            SELECT MAX(evaluation_period_end) 
            FROM performance_metrics 
            WHERE supplier_id = pm.supplier_id
        )
        AND NOT EXISTS (
            SELECT 1 FROM alerts a 
            WHERE a.supplier_id = pm.supplier_id 
                AND a.alert_type = 'performance_drop'
                AND DATE(a.alert_date) = CURDATE()
        );
        
END //

DELIMITER ;

-- =============================================
-- TRIGGERS
-- =============================================

DELIMITER //

-- Trigger: Calcul automatique du retard de livraison
CREATE TRIGGER trg_calculate_delivery_delay
BEFORE UPDATE ON purchase_orders
FOR EACH ROW
BEGIN
    IF NEW.actual_delivery_date IS NOT NULL AND OLD.actual_delivery_date IS NULL THEN
        IF NEW.actual_delivery_date > NEW.expected_delivery_date THEN
            SET NEW.delivery_delay_days = DATEDIFF(NEW.actual_delivery_date, NEW.expected_delivery_date);
        ELSE
            SET NEW.delivery_delay_days = 0;
        END IF;
    END IF;
END //

-- Trigger: Calcul automatique du temps de résolution d'incident
CREATE TRIGGER trg_calculate_incident_resolution_time
BEFORE UPDATE ON incidents
FOR EACH ROW
BEGIN
    IF NEW.resolution_date IS NOT NULL AND OLD.resolution_date IS NULL THEN
        SET NEW.resolution_time_days = DATEDIFF(NEW.resolution_date, NEW.incident_date);
    END IF;
END //

DELIMITER ;

-- =============================================
-- INDEX SUPPLÉMENTAIRES POUR PERFORMANCE
-- =============================================

CREATE INDEX idx_po_supplier_date ON purchase_orders(supplier_id, order_date);
CREATE INDEX idx_qc_order_date ON quality_controls(order_id, control_date);
CREATE INDEX idx_incident_supplier_date ON incidents(supplier_id, incident_date, resolution_status);

-- =============================================
-- FIN DU SCRIPT
-- =============================================
