# Diagramme de Base de Données - Analyseur de Performance Fournisseurs

## Diagramme Mermaid (Entity Relationship Diagram)

```mermaid
erDiagram
    SUPPLIERS ||--o{ PURCHASE_ORDERS : "passe"
    SUPPLIERS ||--o{ INCIDENTS : "génère"
    SUPPLIERS ||--o{ PERFORMANCE_METRICS : "évalué_par"
    SUPPLIERS ||--o{ ALERTS : "reçoit"
    
    PURCHASE_ORDERS ||--|{ ORDER_ITEMS : "contient"
    PURCHASE_ORDERS ||--o{ QUALITY_CONTROLS : "inspecté_par"
    PURCHASE_ORDERS ||--o{ INCIDENTS : "peut_avoir"
    PURCHASE_ORDERS ||--o{ ALERTS : "peut_déclencher"
    
    PRODUCTS ||--o{ ORDER_ITEMS : "commandé_dans"
    
    INCIDENTS ||--o{ ALERTS : "génère"
    
    SUPPLIERS {
        int supplier_id PK
        string supplier_code UK
        string company_name
        string contact_name
        string email
        string phone
        text address
        string city
        string country
        string postal_code
        string category
        string certification_level
        int payment_terms
        enum status
        date registration_date
        date last_evaluation_date
        text notes
        timestamp created_at
        timestamp updated_at
    }
    
    PRODUCTS {
        int product_id PK
        string product_code UK
        string product_name
        text description
        string category
        string unit_of_measure
        decimal standard_price
        timestamp created_at
        timestamp updated_at
    }
    
    PURCHASE_ORDERS {
        int order_id PK
        string order_number UK
        int supplier_id FK
        date order_date
        date expected_delivery_date
        date actual_delivery_date
        decimal total_amount
        string currency
        enum status
        enum priority
        int delivery_delay_days
        text notes
        string created_by
        timestamp created_at
        timestamp updated_at
    }
    
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        decimal quantity
        decimal unit_price
        decimal line_total
        decimal received_quantity
        decimal rejected_quantity
        timestamp created_at
    }
    
    QUALITY_CONTROLS {
        int control_id PK
        int order_id FK
        date control_date
        string inspector_name
        int items_inspected
        int items_passed
        int items_failed
        decimal conformity_rate
        string defect_category
        enum severity
        boolean corrective_action_required
        text notes
        timestamp created_at
    }
    
    INCIDENTS {
        int incident_id PK
        int supplier_id FK
        int order_id FK
        date incident_date
        string incident_type
        enum severity
        text description
        text root_cause
        enum resolution_status
        date resolution_date
        int resolution_time_days
        text corrective_actions
        decimal financial_impact
        string reported_by
        timestamp created_at
        timestamp updated_at
    }
    
    PERFORMANCE_METRICS {
        int metric_id PK
        int supplier_id FK
        date evaluation_period_start
        date evaluation_period_end
        int total_orders
        int on_time_deliveries
        int late_deliveries
        decimal average_delay_days
        decimal on_time_delivery_rate
        int total_items_received
        int total_items_passed
        int total_items_failed
        decimal quality_conformity_rate
        int total_incidents
        int critical_incidents
        decimal average_resolution_time_days
        decimal price_variance_percentage
        decimal overall_performance_score
        enum performance_grade
        timestamp calculated_at
    }
    
    PERFORMANCE_WEIGHTS {
        int weight_id PK
        string criteria_name UK
        decimal weight_percentage
        text description
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }
    
    ALERTS {
        int alert_id PK
        int supplier_id FK
        string alert_type
        enum severity
        text message
        timestamp alert_date
        boolean is_read
        string acknowledged_by
        timestamp acknowledged_at
        int related_order_id FK
        int related_incident_id FK
    }
```

## Diagramme ASCII (Alternative simplifiée)

```
┌─────────────────┐
│   SUPPLIERS     │
├─────────────────┤
│ supplier_id PK  │───┐
│ supplier_code   │   │
│ company_name    │   │
│ status          │   │
│ category        │   │
└─────────────────┘   │
                      │
        ┌─────────────┴────────────────────┬──────────────┐
        │                                  │              │
        ▼                                  ▼              ▼
┌─────────────────┐            ┌─────────────────┐  ┌─────────────────┐
│PURCHASE_ORDERS  │            │   INCIDENTS     │  │PERFORMANCE_     │
├─────────────────┤            ├─────────────────┤  │  METRICS        │
│ order_id PK     │───┐        │ incident_id PK  │  ├─────────────────┤
│ supplier_id FK  │   │        │ supplier_id FK  │  │ metric_id PK    │
│ order_date      │   │        │ order_id FK     │  │ supplier_id FK  │
│ expected_date   │   │        │ incident_date   │  │ period_start    │
│ actual_date     │   │        │ severity        │  │ period_end      │
│ total_amount    │   │        │ status          │  │ overall_score   │
│ status          │   │        └─────────────────┘  │ grade           │
└─────────────────┘   │                             └─────────────────┘
        │             │
        ▼             ▼
┌─────────────────┐  ┌─────────────────┐
│  ORDER_ITEMS    │  │QUALITY_CONTROLS │
├─────────────────┤  ├─────────────────┤
│ item_id PK      │  │ control_id PK   │
│ order_id FK     │  │ order_id FK     │
│ product_id FK   │  │ control_date    │
│ quantity        │  │ items_inspected │
│ unit_price      │  │ items_passed    │
└─────────────────┘  │ conformity_rate │
        │            └─────────────────┘
        │
        ▼
┌─────────────────┐           ┌─────────────────┐
│   PRODUCTS      │           │     ALERTS      │
├─────────────────┤           ├─────────────────┤
│ product_id PK   │           │ alert_id PK     │
│ product_code    │           │ supplier_id FK  │
│ product_name    │           │ alert_type      │
│ category        │           │ severity        │
│ standard_price  │           │ message         │
└─────────────────┘           │ is_read         │
                              └─────────────────┘

┌────────────────────┐
│PERFORMANCE_WEIGHTS │
├────────────────────┤
│ weight_id PK       │
│ criteria_name UK   │
│ weight_percentage  │
│ is_active          │
└────────────────────┘
```

## Relations et Cardinalités

### Relations Principales

1. **SUPPLIERS → PURCHASE_ORDERS** (1:N)
   - Un fournisseur peut avoir plusieurs commandes
   - Clé étrangère: `purchase_orders.supplier_id`

2. **SUPPLIERS → INCIDENTS** (1:N)
   - Un fournisseur peut avoir plusieurs incidents
   - Clé étrangère: `incidents.supplier_id`

3. **SUPPLIERS → PERFORMANCE_METRICS** (1:N)
   - Un fournisseur a plusieurs évaluations périodiques
   - Clé étrangère: `performance_metrics.supplier_id`

4. **SUPPLIERS → ALERTS** (1:N)
   - Un fournisseur reçoit plusieurs alertes
   - Clé étrangère: `alerts.supplier_id`

5. **PURCHASE_ORDERS → ORDER_ITEMS** (1:N)
   - Une commande contient plusieurs lignes d'articles
   - Clé étrangère: `order_items.order_id`

6. **PURCHASE_ORDERS → QUALITY_CONTROLS** (1:N)
   - Une commande peut avoir plusieurs contrôles qualité
   - Clé étrangère: `quality_controls.order_id`

7. **PURCHASE_ORDERS → INCIDENTS** (1:N) - Optionnel
   - Une commande peut générer des incidents
   - Clé étrangère: `incidents.order_id` (nullable)

8. **PRODUCTS → ORDER_ITEMS** (1:N)
   - Un produit apparaît dans plusieurs lignes de commande
   - Clé étrangère: `order_items.product_id`

### Index Critiques

- `suppliers(status, category)` - Filtrage des fournisseurs actifs
- `purchase_orders(supplier_id, order_date)` - Requêtes de performance
- `performance_metrics(supplier_id, evaluation_period_end)` - Dernières évaluations
- `incidents(supplier_id, incident_date, resolution_status)` - Suivi d'incidents
- `quality_controls(order_id, control_date)` - Analyses qualité
- `alerts(supplier_id, is_read, alert_date)` - Gestion des alertes

### Contraintes d'Intégrité

- **Clés primaires**: Auto-incrémentées sur toutes les tables
- **Clés uniques**: 
  - `suppliers.supplier_code`
  - `products.product_code`
  - `purchase_orders.order_number`
  - `performance_weights.criteria_name`
  - `performance_metrics(supplier_id, evaluation_period_start, evaluation_period_end)`
  
- **Contraintes CHECK**:
  - `performance_weights.weight_percentage` BETWEEN 0 AND 100
  - Énumérations pour status, severity, grade, etc.

- **Colonnes calculées**:
  - `quality_controls.conformity_rate` - Calculé automatiquement
  - `purchase_orders.delivery_delay_days` - Calculé par trigger
  - `incidents.resolution_time_days` - Calculé par trigger
