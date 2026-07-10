# API Documentation — Module 8 : Gestion des Stocks

> **Rôles autorisés** : `VET` | `SUPERVISOR` | `SELLER` (partiel)
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur** : `{ status, message, data: null }`
> **Format erreur validation** : `{ status, message, errors }`
>
> Toutes les routes requièrent un `Bearer Token` JWT.

---

## 📌 Règles de Gestion (CDC)

| Rôle | Accès |
|---|---|
| `VET` / `SUPERVISOR` | Accès complet : CRUD produits, lecture mouvements, ajustements manuels |
| `SELLER` | Aucun accès au stock — peut uniquement déclarer ses ventes via `POST /clinic/sales` |

- Le stock est attaché à la pharmacie de la clinique (sous-entité de la structure vétérinaire).
- Chaque mouvement est tracé : utilisateur, date/heure, quantité, motif.
- Aucun produit n'est jamais supprimé physiquement : on l'archive (`status = ARCHIVED`).
- Une alerte est déclenchée quand `quantity <= alert_threshold`.

---

## 📦 Enums de Référence

| Champ | Valeurs possibles | Description |
|---|---|---|
| `status` (InventoryItem) | `ACTIVE`, `ARCHIVED` | Statut du produit |
| `movement_type` (StockMovement) | `IN`, `OUT` | Sens du mouvement de stock |
| `reason` (StockMovement) | `PURCHASE`, `MANUAL_ADJUSTMENT`, `SALE`, `INTERNAL_USE`, `LOSS`, `EXPIRY` | Motif du mouvement |

---

## 📋 1. Catalogue des Produits

### 1.1 Lister les produits du stock

**Endpoint** : `GET /api/v1/clinic/inventory`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Retourne tous les produits du catalogue de la clinique.

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `status` | string | Filtrer par statut : `ACTIVE`, `ARCHIVED`. Défaut : `ACTIVE`. |
| `category` | string | Filtrer par catégorie (ex: `medicament`, `materiel`). |
| `low_stock` | bool | Si `true`, retourne uniquement les produits sous le seuil d'alerte. |
| `q` | string | **Recherche textuelle** : Filtre les articles dont le nom ou le code-barres contient ce texte. |

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Catalogue des produits récupéré.",
    "data": {
        "items": [
            {
                "id": "uuid-item-xxx",
                "name": "Amoxicilline 250mg",
                "description": "Antibiotique à large spectre",
                "category": "medicament",
                "category_id": "uuid-cat-1",
                "category_details": {
                    "id": "uuid-cat-1",
                    "name_fr": "Antibiotique",
                    "name_en": "Antibiotic"
                },
                "supplier_id": "uuid-supplier-1",
                "supplier_details": {
                    "id": "uuid-supplier-1",
                    "name": "Centravet"
                },
                "barcode": "1234567890123",
                "unit": "boîte",
                "quantity": 45.0,
                "purchase_price": 12.5,
                "sale_price": 18.0,
                "packaging_type": "flacon",
                "packaging_price": 12.5,
                "packaging_content": 100.0,
                "unit_type": "ml",
                "unit_price": 0.125,
                "alert_threshold": 10.0,
                "expiry_date": "2027-03-15",
                "status": "ACTIVE",
                "is_low_stock": false,
                "created_at": "2026-04-22T10:00:00.000000Z",
                "lots": [
                    {
                        "id": "uuid-lot-1",
                        "batch_number": "LOT-12345",
                        "quantity": 45.0,
                        "expiry_date": "2027-03-15"
                    }
                ]
            }
        ]
    }
}
```

---

### 1.2 Détail d'un produit

**Endpoint** : `GET /api/v1/clinic/inventory/{id}`
**Rôle** : `VET`, `SUPERVISOR`

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Produit récupéré.",
    "data": {
        "item": {
            "id": "uuid-item-xxx",
            "name": "Amoxicilline 250mg",
            "description": "Antibiotique à large spectre",
            "category": "medicament",
            "category_id": "uuid-cat-1",
            "category_details": {
                "id": "uuid-cat-1",
                "name_fr": "Antibiotique",
                "name_en": "Antibiotic"
            },
            "supplier_id": "uuid-supplier-1",
            "supplier_details": {
                "id": "uuid-supplier-1",
                "name": "Centravet"
            },
            "barcode": "1234567890123",
            "unit": "boîte",
            "quantity": 45.0,
            "purchase_price": 12.5,
            "sale_price": 18.0,
            "packaging_type": "flacon",
            "packaging_price": 12.5,
            "packaging_content": 100.0,
            "unit_type": "ml",
            "unit_price": 0.125,
            "alert_threshold": 10.0,
            "expiry_date": "2027-03-15",
            "status": "ACTIVE",
            "is_low_stock": false,
            "created_at": "2026-04-22T10:00:00.000000Z",
            "lots": [
                {
                    "id": "uuid-lot-1",
                    "batch_number": "LOT-12345",
                    "quantity": 45.0,
                    "expiry_date": "2027-03-15"
                }
            ],
            "recent_movements": [
                {
                    "id": "uuid-mvt-xxx",
                    "movement_type": "IN",
                    "quantity": 20.0,
                    "reason": "PURCHASE",
                    "performed_by": { "id": "uuid-user", "first_name": "Dr. Jean" },
                    "created_at": "2026-04-20T09:00:00Z"
                }
            ]
        }
    }
}
```

---

### 1.3 Ajouter un produit

**Endpoint** : `POST /api/v1/clinic/inventory`
**Rôle** : `VET`, `SUPERVISOR`

**Body :**

```json
{
    "name": "Amoxicilline 250mg",
    "description": "Antibiotique à large spectre",
    "category": "medicament",
    "category_id": "uuid-cat-1",
    "supplier_id": "uuid-supplier-1",
    "barcode": "1234567890123",
    "unit": "boîte",
    "initial_quantity": 30.0,
    "purchase_price": 12.5,
    "sale_price": 18.0,
    "packaging_type": "flacon",
    "packaging_price": 12.5,
    "packaging_content": 100.0,
    "unit_type": "ml",
    "unit_price": 0.125,
    "alert_threshold": 10.0,
    "expiry_date": "2027-03-15",
    "lots": [
        {
            "batch_number": "LOT-12345",
            "quantity": 30.0,
            "expiry_date": "2027-03-15"
        }
    ]
}
```

> `category_id` est obligatoire (doit exister dans la table `inventory_categories`).
> `description`, `category` (nom textuel libre), `supplier_id`, `barcode`, `purchase_price`, `sale_price`, `packaging_type`, `packaging_price`, `packaging_content`, `unit_type`, `unit_price`, `expiry_date` et `lots` sont optionnels.
> `initial_quantity` ou la somme des quantités de `lots` est enregistrée comme un mouvement `IN` de motif `PURCHASE`.

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Produit ajouté au stock.",
    "data": {
        "item": {
            "id": "uuid-item-xxx",
            "name": "Amoxicilline 250mg",
            "quantity": 30.0,
            "status": "ACTIVE",
            "purchase_price": 12.5,
            "sale_price": 18.0
        }
    }
}
```

---

### 1.4 Modifier un produit

**Endpoint** : `PATCH /api/v1/clinic/inventory/{id}`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Permet de modifier les informations descriptives d'un produit (nom, description, seuil d'alerte, date de péremption). Ne modifie pas directement la quantité (passer par `stock-movements`).

**Body (tous champs optionnels) :**

```json
{
    "name": "Amoxicilline 500mg",
    "description": "Antibiotique à large spectre, version forte",
    "category": "medicament",
    "category_id": "uuid-cat-1",
    "supplier_id": "uuid-supplier-1",
    "barcode": "1234567890123",
    "unit": "boîte",
    "purchase_price": 14.0,
    "sale_price": 20.0,
    "packaging_type": "flacon",
    "packaging_price": 14.0,
    "packaging_content": 100.0,
    "unit_type": "ml",
    "unit_price": 0.14,
    "alert_threshold": 5.0,
    "expiry_date": "2028-01-01"
}
```

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Produit mis à jour.",
    "data": {
        "item": {
            "id": "uuid-item-xxx",
            "name": "Amoxicilline 500mg",
            "purchase_price": 14.0,
            "sale_price": 20.0
        }
    }
}
```

---

### 1.5 Archiver un produit

**Endpoint** : `PATCH /api/v1/clinic/inventory/{id}/archive`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Marque un produit comme `ARCHIVED`. Il n'apparaît plus dans la liste par défaut mais les mouvements restent tracés.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Produit archivé avec succès.",
    "data": null
}
```

---

### 1.6 Lister les catégories d'inventaire

**Endpoint** : `GET /api/v1/clinic/inventory/categories`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Retourne la liste ordonnée de toutes les catégories d'inventaire disponibles (ex: Antiparasitaire, Antibiotique, Vaccin).

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Catégories d'inventaire récupérées avec succès.",
    "data": {
        "categories": [
            {
                "id": "uuid-category-1",
                "name_fr": "Antibiotique",
                "name_en": "Antibiotic"
            }
        ]
    }
}
```

---

### 1.7 Rechercher dans le catalogue de référence

**Endpoint** : `GET /api/v1/clinic/inventory/reference`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Permet de rechercher des produits dans le catalogue de référence global.

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `q` | string | Recherche par nom ou code-barres (partiel). |
| `category_id` | uuid | Filtrer par catégorie d'inventaire spécifique. |
| `all` | boolean/mixed | Si présent ou à true, renvoie tous les produits de référence en une seule page (désactive la pagination classique de 20). |

**Réponse 200 (Paginée) :**

```json
{
    "status": 200,
    "message": "Recherche dans le catalogue de référence réussie.",
    "data": {
        "current_page": 1,
        "data": [
            {
                "id": "uuid-ref-product",
                "name": "AD3 FORTE",
                "description": "AD3 FORTE de référence pour clinique vétérinaire.",
                "barcode": null,
                "packaging_type": "flacon",
                "packaging_content": 100,
                "unit_type": "ml",
                "unit": "ml",
                "category": {
                    "id": "uuid-category-1",
                    "name_fr": "Supplément nutritionnel / Vitamine",
                    "name_en": "Nutritional supplement / Vitamin"
                }
            }
        ],
        "first_page_url": "...",
        "from": 1,
        "last_page": 1,
        "last_page_url": "...",
        "next_page_url": null,
        "path": "...",
        "per_page": 20,
        "prev_page_url": null,
        "to": 1,
        "total": 1
    }
}
```

---

### 1.8 Importer un produit de référence (Unitaire)

**Endpoint** : `POST /api/v1/clinic/inventory/reference/{id}/import`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Importation unitaire d'un produit de référence dans le stock de la clinique, avec possibilité de surcharger ses champs de prix, son code-barres et son seuil d'alerte.

**Body (Optionnel) :**
```json
{
    "purchase_price": 12.5,
    "sale_price": 18.0,
    "alert_threshold": 5.0,
    "supplier_id": "uuid-fournisseur",
    "barcode": "1234567890123"
}
```

**Réponse 201 :**
```json
{
    "status": 201,
    "message": "Produit importé avec succès.",
    "data": {
        "item": {
            "id": "uuid-item-cree",
            "name": "AD3 FORTE",
            "quantity": 0,
            "purchase_price": 12.5,
            "sale_price": 18.0,
            "alert_threshold": 5.0,
            "status": "ACTIVE"
        }
    }
}
```

---

### 1.9 Importer des produits de référence en masse (Bulk)

**Endpoint** : `POST /api/v1/clinic/inventory/reference/import-bulk`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Importation groupée de produits de référence choisis par l'utilisateur. Les produits existant déjà dans le stock de la clinique ne sont pas dupliqués. Les produits sont initialisés avec une quantité de stock à 0 et les prix à null.

**Body (Requis) :**
```json
{
    "reference_product_ids": [
        "uuid-ref-1",
        "uuid-ref-2"
    ]
}
```

**Réponse 201 :**
```json
{
    "status": 201,
    "message": "Importation en masse réussie.",
    "data": {
        "items": [
            {
                "id": "uuid-item-1",
                "name": "AD3 FORTE",
                "quantity": 0,
                "status": "ACTIVE"
            },
            {
                "id": "uuid-item-2",
                "name": "ALBEN 2500",
                "quantity": 0,
                "status": "ACTIVE"
            }
        ]
    }
}
```

---

## 📊 2. Mouvements de Stock

### 2.1 Enregistrer un ajustement manuel (IN ou OUT)

**Endpoint** : `POST /api/v1/clinic/inventory/{id}/adjustments`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Enregistre une entrée ou une sortie manuelle de stock (hors vente). Met à jour la quantité du produit et trace le mouvement.

**Body :**

```json
{
    "movement_type": "OUT",
    "quantity": 3.0,
    "reason": "INTERNAL_USE",
    "notes": "Utilisé lors de la consultation du 22/04"
}
```

> `movement_type` : `IN` | `OUT`
> `reason` (valeurs pour `IN`) : `PURCHASE`, `MANUAL_ADJUSTMENT`
> `reason` (valeurs pour `OUT`) : `INTERNAL_USE`, `LOSS`, `EXPIRY`, `MANUAL_ADJUSTMENT`
> `notes` : optionnel

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Mouvement de stock enregistré.",
    "data": {
        "movement": {
            "id": "uuid-mvt-yyy",
            "movement_type": "OUT",
            "quantity": 3.0,
            "reason": "INTERNAL_USE",
            "notes": "Utilisé lors de la consultation du 22/04",
            "new_quantity": 27.0,
            "performed_by": { "id": "uuid-user", "first_name": "Dr. Jean", "last_name": "Dupont" },
            "created_at": "2026-04-22T11:00:00Z"
        }
    }
}
```

**Réponse 400 — Stock insuffisant :**

```json
{
    "status": 400,
    "message": "Stock insuffisant. Quantité disponible : 2.0.",
    "data": null
}
```

---

### 2.2 Historique des mouvements d'un produit

**Endpoint** : `GET /api/v1/clinic/inventory/{id}/movements`
**Rôle** : `VET`, `SUPERVISOR`

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `movement_type` | string | Filtrer par `IN` ou `OUT`. |
| `from` | date | Date de début (format: `YYYY-MM-DD`). |
| `to` | date | Date de fin (format: `YYYY-MM-DD`). |

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Historique des mouvements.",
    "data": {
        "item": { "id": "uuid-item-xxx", "name": "Amoxicilline 250mg" },
        "movements": [
            {
                "id": "uuid-mvt-xxx",
                "movement_type": "IN",
                "quantity": 20.0,
                "reason": "PURCHASE",
                "notes": null,
                "performed_by": { "id": "uuid-vet", "first_name": "Dr. Jean", "last_name": "Dupont" },
                "created_at": "2026-04-20T09:00:00Z"
            }
        ]
    }
}
```

---

## 🛒 3. Déclaration de Ventes (Côté Vendeur)

> Le `SELLER` ne voit pas le stock. Il déclare simplement avoir vendu X unités d'un produit. Le superviseur peut surveiller et signaler des anomalies.

### 3.1 Déclarer une vente

**Endpoint** : `POST /api/v1/clinic/sales`
**Rôle** : `VET`, `SUPERVISOR`, `SELLER`
**Description** : Enregistre une vente de produit. Décrémente automatiquement le stock et crée un mouvement `OUT` de raison `SALE`.
> ⚡ **Intégration Comptable & Facturation (Option A) :** Cette action génère automatiquement une facture de type `INVOICE` au statut `PAID` dans la comptabilité, rattachée au produit et au montant saisi.
>
> ⚡ **Alerte Automatique :** Si la soustraction réduit le stock sous le `alert_threshold`, une notification (Push + In-App) `STOCK_LOW_ALERT` est déclenchée vers tous les Administrateurs VET et SUPERVISOR de la clinique.

**Body :**

```json
{
    "item_id": "uuid-item-xxx",
    "quantity_sold": 2.0,
    "amount_paid": 5000,
    "client_id": "uuid-client-xxx",
    "animal_id": "uuid-animal-xxx",
    "date": "2026-04-22T10:30:00"
}
```

> `client_id`, `animal_id` sont optionnels. Si non renseignés, la vente est considérée comme un **achat comptoir anonyme / externe** (la facture comptable sera générée sans `client_id`, évitant ainsi de polluer la base de données avec des comptes fictifs).

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Vente enregistrée avec succès.",
    "data": {
        "sale": {
            "id": "uuid-sale-xxx",
            "item": { "id": "uuid-item-xxx", "name": "Amoxicilline 250mg" },
            "quantity_sold": 2.0,
            "amount_paid": 5000,
            "seller": { "id": "uuid-seller", "first_name": "Pierre" },
            "date": "2026-04-22T10:30:00Z"
        }
    }
}
```

**Réponse 400 — Stock insuffisant :**

```json
{
    "status": 400,
    "message": "Stock insuffisant pour effectuer cette vente.",
    "data": null
}
```

---

### 3.2 Historique des ventes de la clinique

**Endpoint** : `GET /api/v1/clinic/sales`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Liste toutes les ventes de la clinique. Le `SELLER` n'y a pas accès.

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `seller_id` | uuid | Filtrer par vendeur. |
| `item_id` | uuid | Filtrer par produit. |
| `from` | date | Date de début. |
| `to` | date | Date de fin. |

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Historique des ventes.",
    "data": {
        "sales": [
            {
                "id": "uuid-sale-xxx",
                "item": { "id": "uuid-item-xxx", "name": "Amoxicilline 250mg" },
                "quantity_sold": 2.0,
                "amount_paid": 5000,
                "has_anomaly_flag": false,
                "anomaly_notes": null,
                "seller": { "id": "uuid-seller", "first_name": "Pierre", "last_name": "Ndo" },
                "date": "2026-04-22T10:30:00Z"
            }
        ]
    }
}
```

---

### 3.3 Signaler une anomalie sur une vente

**Endpoint** : `PATCH /api/v1/clinic/sales/{id}/flag-anomaly`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Permet au vétérinaire ou superviseur de signaler une vente suspecte.

**Body :**

```json
{
    "anomaly_notes": "Quantité élevée sans consultation associée."
}
```

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Anomalie signalée sur la vente.",
    "data": null
}
```

---

## 🔔 4. Alertes & Tableau de Bord Stock

### 4.1 Tableau de bord — Produits en alerte

**Endpoint** : `GET /api/v1/clinic/inventory/alerts`
**Rôle** : `VET`, `SUPERVISOR`
**Description** : Retourne les produits nécessitant une attention immédiate (sous le seuil d'alerte ou dont la date de péremption est dans les **30 prochains jours**).

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Alertes de stock récupérées.",
    "data": {
        "low_stock": [
            {
                "id": "uuid-item-yyy",
                "name": "Seringues 5ml",
                "quantity": 5.0,
                "alert_threshold": 20.0,
                "unit": "pièce"
            }
        ],
        "expiring_soon": [
            {
                "id": "uuid-item-zzz",
                "name": "Vaccin Rage",
                "quantity": 10.0,
                "expiry_date": "2026-05-01",
                "days_until_expiry": 9
            }
        ]
    }
}
```
