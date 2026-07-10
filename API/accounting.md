# API Documentation — Module 11 : Comptabilité Clinique (Facturation, Devis & Dépenses)

> **Rôles** : `VET` | `SUPERVISOR`
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur** : `{ status, message, data: null }`
> **Format erreur validation** : `{ status, message, errors }`
>
> ⚡ **Note de Performance** : La liste de documents est paginée (20 par page). La réponse inclut `current_page`, `last_page`, et un tableau `data`.
>
> Toutes les routes requièrent un `Bearer Token` JWT.

---

## 📌 Règles de Gestion (CDC)

| Rôle          | Droits                                                                              |
| ------------- | ----------------------------------------------------------------------------------- |
| `VET`         | Peut créer des devis, facturer ses consultations, valider et enregistrer un paiement |
| `SUPERVISOR`  | Mêmes droits que le VET + accès au reporting global de la clinique                  |

> ⚠️ **Règle d'or (CDC §21.3)** : Les opérations comptables ne sont **jamais supprimées**, uniquement **annulées avec motif**. Toutes les annulations sont irréversibles.
>
> 💡 **Facturation Automatique Intégrée** : 
> 1. **Actes Cliniques** : Lors de la complétion d'un acte médical via `POST /api/v1/medical-acts/{id}/report`, si un `billing_price` est spécifié, une facture brouillon (`DRAFT`) est automatiquement créée ou mise à jour pour le client et le rendez-vous concerné, y ajoutant une ligne pour la prestation.
> 2. **Délivrance de Prescriptions** : Lors de la confirmation physique de délivrance de médicaments prescrits via `POST /api/v1/prescriptions/{id}/dispense`, les articles de stock délivrés sont déduits de l'inventaire et automatiquement rajoutés comme lignes de facturation sur la facture brouillon (`DRAFT`) associée au rendez-vous.

**Flux de vie d'un document financier :**

```
DRAFT  →  VALIDATED  →  PAID
  ↓            ↓
CANCELLED    CANCELLED  (stock restauré automatiquement)
```

*Note : Un `QUOTE` (Devis) validé peut être converti en `INVOICE` (Facture).*

---

## 📦 Enums de Référence

| Champ             | Valeurs                                                                        |
| ----------------- | ------------------------------------------------------------------------------ |
| `document_type`   | `INVOICE` (Facture), `QUOTE` (Devis)                                           |
| `document_status` | `DRAFT`, `VALIDATED`, `PAID`, `CANCELLED`                                      |
| `payment_method`  | `CASH`, `CARD`, `TRANSFER`, `MOBILE_MONEY`                                     |

---

## 📊 1.0 Dashboard Comptabilité

**Endpoint** : `GET /api/v1/accounting/dashboard`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Récupère les KPI vitaux de la facturation et les 5 derniers documents récents en un seul appel (pattern BFF). Par défaut, les statistiques portent sur **le mois en cours**.

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `from` | date | Date de début de la période (YYYY-MM-DD). Défaut : 1er du mois. |
| `to` | date | Date de fin de la période (YYYY-MM-DD). Défaut : dernier jour du mois. |

**Réponse 200 — Succès :**

```json
{
    "status": 200,
    "message": "Tableau de bord financier récupéré avec succès.",
    "data": {
        "period": {
            "from": "2026-05-01",
            "to": "2026-05-31"
        },
        "stats": {
            "revenue": 1450000,                  // CA encaissé (factures PAID sur la période)
            "expenses": 320000,                  // Dépenses réglées sur la période
            "net_balance": 1130000,              // revenue - expenses
            "revenue_by_source": {               // Répartition du CA encaissé par origine
                "MANUAL": 800000,               // Facture créée manuellement
                "MEDICAL_ACT": 500000,          // Générée automatiquement par un acte médical
                "PRESCRIPTION": 150000,         // Générée par la délivrance d'une ordonnance
                "PHARMACY_SALE": 0              // Générée par une vente comptoir (POST /clinic/sales)
            },
            "pending_invoices_amount": 200000,  // Montant total des factures VALIDATED non soldées (global, hors période)
            "unpaid_invoices_count": 5,         // Nombre de factures VALIDATED non soldées (global)
            "pending_quotes_count": 2           // Devis en statut DRAFT ou VALIDATED (global)
        },
        "recent_documents": [
            {
                "id": "uuid-doc-xxx",
                "number": "FACT-2026-0001",
                "document_type": "INVOICE",
                "source": "MEDICAL_ACT",
                "client": { "id": "uuid-client-1", "name": "Alice Mbarga", "photo_url": "users/uuid/photo.jpg" },
                "animal": { "id": "uuid-animal", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
                "total_amount": 50000,
                "amount_paid": 50000,
                "document_status": "PAID",
                "issued_at": "2026-04-24T10:00:00Z"
            }
        ]
    }
}
```

> 💡 **Champ `source`** : Indique l'origine de la création du document. Valeurs : `MANUAL` (créé par le vétérinaire), `MEDICAL_ACT` (auto-créé lors d'un rapport d'acte médical), `PRESCRIPTION` (auto-créé lors de la délivrance d'une ordonnance), `PHARMACY_SALE` (auto-créé lors d'une vente comptoir).

**Réponse 401 — Non authentifié :**

```json
{
    "status": 401,
    "message": "Non authentifié. Veuillez vous connecter.",
    "data": null
}
```

---

## 📄 1.1 Lister les documents (Factures & Devis)

**Endpoint** : `GET /api/v1/accounting/documents`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`

**Query Parameters :**

| Paramètre   | Description                                          |
| ----------- | ---------------------------------------------------- |
| `type`      | Filtrer par type : `INVOICE`, `QUOTE`                |
| `status`    | Filtrer par statut : `DRAFT`, `VALIDATED`, `PAID`... |
| `client_id` | Récupérer les documents d'un client précis           |

**Réponse 200 (Paginée — 20 par page) :**

```json
{
    "status": 200,
    "message": "Documents récupérés avec succès.",
    "data": {
        "current_page": 1,
        "data": [
            {
                "id": "uuid-doc-xxx",
                "number": "FACT-2026-0001",
                "document_type": "INVOICE",
                "source": "MANUAL",
                "client": { "id": "uuid-client-1", "name": "Alice Mbarga", "photo_url": "users/uuid/photo.jpg" },
                "animal": { "id": "uuid-animal", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
                "total_amount": 50000,
                "amount_paid": 50000,
                "document_status": "PAID",
                "issued_at": "2026-04-24T10:00:00Z"
            }
        ],
        "first_page_url": "...",
        "from": 1,
        "last_page": 3,
        "last_page_url": "...",
        "next_page_url": "...",
        "path": "...",
        "per_page": 20,
        "prev_page_url": null,
        "to": 20,
        "total": 52
    }
}
```

**Réponse 401 — Non authentifié :**

```json
{
    "status": 401,
    "message": "Non authentifié. Veuillez vous connecter.",
    "data": null
}
```

---

## ➕ 1.2 Créer un Brouillon (Devis ou Facture)

**Endpoint** : `POST /api/v1/accounting/documents`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Crée un document en statut `DRAFT`. Le numéro est généré automatiquement. Les totaux (`subtotal`, `tax_total`, `total_amount`) sont calculés par le backend.

**Body :**

```json
{
    "document_type": "INVOICE",
    "client_id": "uuid-client-xxx",
    "animal_id": "uuid-animal-xxx",
    "notes": "Consultation générale et vaccins",
    "items": [
        {
            "description": "Consultation Chien",
            "quantity": 1.0,
            "unit_price": 15000,
            "tax_rate": 0.0
        },
        {
            "inventory_item_id": "uuid-inventory-xxx",
            "description": "Vaccin Rage",
            "quantity": 1.0,
            "unit_price": 20000,
            "tax_rate": 0.0
        }
    ]
}
```

> `animal_id`, `notes`, `inventory_item_id` et `tax_rate` sont optionnels.

**Réponse 201 — Brouillon créé :**

```json
{
    "status": 201,
    "message": "Brouillon créé avec succès.",
    "data": {
        "document": {
            "id": "uuid-doc-xxx",
            "number": "FACT-2026-0002",
            "document_status": "DRAFT",
            "total_amount": 35000,
            "tax_total": 0
        }
    }
}
```

**Réponse 422 — Données invalides :**

```json
{
    "status": 422,
    "message": "Les données fournies sont invalides.",
    "errors": {
        "document_type": ["Le type de document est invalide."],
        "client_id": ["Le client sélectionné est introuvable."],
        "items": ["La liste des lignes est requise."],
        "items.0.unit_price": ["Le prix unitaire est requis."]
    }
}
```

---

## 📑 1.3 Détail d'un Document

**Endpoint** : `GET /api/v1/accounting/documents/{id}`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Détails du document récupérés avec succès.",
    "data": {
        "document": {
            "id": "uuid-doc-xxx",
            "number": "FACT-2026-0002",
            "document_type": "INVOICE",
            "document_status": "VALIDATED",
            "source": "MANUAL",
            "cancel_reason": null,
            "cancelled_at": null,
            "client": {
                "id": "uuid-client-1",
                "name": "Alice Mbarga",
                "phone": "+237699999999",
                "photo_url": "users/uuid/photo.jpg"
            },
            "animal": { 
                "id": "uuid-animal", 
                "name": "Rex",
                "photo_url": "animals/uuid/photo.jpg"
            },
            "items": [
                {
                    "id": "uuid-item-1",
                    "description": "Consultation Chien",
                    "quantity": 1.0,
                    "unit_price": 15000,
                    "tax_rate": 0.0,
                    "total_line": 15000
                }
            ],
            "payments": [
                {
                    "id": "uuid-payment-1",
                    "amount": 10000,
                    "payment_method": "CASH",
                    "reference": null,
                    "recorded_by": "Dr. Jean Dupont",
                    "created_at": "2026-04-25T14:00:00Z"
                }
            ],
            "subtotal": 15000,
            "tax_total": 0,
            "total_amount": 15000,
            "amount_paid": 10000,
            "amount_due": 5000,
            "notes": "Consultation générale.",
            "issued_at": "2026-04-24T11:00:00Z"
        }
    }
}
```

> 💡 **Champs `source`, `cancel_reason`, `cancelled_at`** : `source` indique l'origine de création (`MANUAL | MEDICAL_ACT | PRESCRIPTION | PHARMACY_SALE`). `cancel_reason` et `cancelled_at` sont renseignés uniquement si le statut est `CANCELLED`.

**Réponse 404 — Document introuvable :**

```json
{
    "status": 404,
    "message": "Document comptable introuvable.",
    "data": null
}
```

---

## ✏️ 1.4 Modifier un Brouillon

**Endpoint** : `PATCH /api/v1/accounting/documents/{id}`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Uniquement possible si le statut est `DRAFT`. L'ensemble des lignes (`items`) est remplacé par le nouveau payload.

**Body :**

```json
{
    "document_type": "INVOICE",
    "client_id": "uuid-client-xxx",
    "animal_id": null,
    "notes": "Correction : ajout d'un vaccin supplémentaire",
    "items": [
        {
            "description": "Consultation Chien",
            "quantity": 1.0,
            "unit_price": 15000,
            "tax_rate": 0.0
        },
        {
            "description": "Vaccin Rage",
            "quantity": 1.0,
            "unit_price": 20000,
            "tax_rate": 0.0
        }
    ]
}
```

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Brouillon mis à jour avec succès.",
    "data": null
}
```

**Réponse 400 — Document non modifiable :**

```json
{
    "status": 400,
    "message": "Seuls les documents en brouillon peuvent être modifiés.",
    "data": null
}
```

---

## ✔️ 1.5 Valider un Document (DRAFT → VALIDATED)

**Endpoint** : `PATCH /api/v1/accounting/documents/{id}/validate`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Fige le document. Un document validé ne peut plus être modifié. Si des lignes sont liées à l'inventaire, **les quantités en stock sont automatiquement décrémentées** (mouvement `OUT`, raison `SALE`).

**Réponse 200 — Succès :**

```json
{
    "status": 200,
    "message": "Document validé de manière définitive. Le stock a été mis à jour si applicable.",
    "data": {
        "document_status": "VALIDATED"
    }
}
```

**Réponse 400 — Document non en brouillon :**

```json
{
    "status": 400,
    "message": "Seuls les documents en brouillon peuvent être validés.",
    "data": null
}
```

**Réponse 422 — Stock insuffisant :**

```json
{
    "status": 422,
    "message": "Stock insuffisant pour l'article : Vaccin Rage.",
    "data": null
}
```

---

## 💰 1.6 Enregistrer un Paiement

**Endpoint** : `POST /api/v1/accounting/documents/{id}/payments`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Ajoute un paiement à une facture `VALIDATED`. Si le paiement solde intégralement la facture, son statut passe automatiquement à `PAID`. Impossible sur un `QUOTE`.

**Body :**

```json
{
    "amount": 15000,
    "payment_method": "CASH",
    "reference": "MTN MoMo 1234455",
    "notes": "Payé à la caisse"
}
```

> `reference` et `notes` sont optionnels.

**Réponse 201 — Paiement enregistré :**

```json
{
    "status": 201,
    "message": "Paiement enregistré avec succès.",
    "data": {
        "payment_id": "uuid-payment-xxx",
        "new_document_status": "PAID",
        "amount_paid_total": 15000,
        "amount_due": 0
    }
}
```

**Réponse 400 — Document déjà soldé :**

```json
{
    "status": 400,
    "message": "Ce document est déjà entièrement payé.",
    "data": null
}
```

**Réponse 400 — Paiement sur un Devis :**

```json
{
    "status": 400,
    "message": "Impossible d'enregistrer un paiement sur un devis. Convertissez-le d'abord en facture.",
    "data": null
}
```

**Réponse 422 — Montant invalide :**

```json
{
    "status": 422,
    "message": "Le montant du paiement est invalide ou dépasse le solde restant.",
    "data": null
}
```

---

## 🔄 1.7 Convertir un Devis en Facture

**Endpoint** : `POST /api/v1/accounting/documents/{id}/convert-to-invoice`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Crée une nouvelle `INVOICE` en `DRAFT` à partir d'un `QUOTE` (n'importe quel statut sauf `CANCELLED`). Les lignes sont dupliquées. Le devis source est automatiquement passé à `CANCELLED`.

**Réponse 200 — Conversion réussie :**

```json
{
    "status": 200,
    "message": "Devis converti en Facture.",
    "data": {
        "new_invoice_id": "uuid-doc-yyy",
        "document_type": "INVOICE",
        "number": "FACT-2026-0003"
    }
}
```

**Réponse 400 — Document non un devis :**

```json
{
    "status": 400,
    "message": "Ce document n'est pas un devis.",
    "data": null
}
```

**Réponse 400 — Devis annulé :**

```json
{
    "status": 400,
    "message": "Impossible de convertir un devis annulé.",
    "data": null
}
```

---

## ❌ 1.8 Annuler un Document

**Endpoint** : `PATCH /api/v1/accounting/documents/{id}/cancel`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Passe le statut à `CANCELLED`. Si la facture était `VALIDATED`, le stock est automatiquement recruté via un mouvement `IN` (`MANUAL_ADJUSTMENT`). **Opération irréversible** (CDC §21.3).

> ⚠️ **Body obligatoire** : Un motif d'annulation est requis.

**Body :**

```json
{
    "cancel_reason": "Erreur de saisie — doublon avec FACT-2026-0001."
}
```

> `cancel_reason` : **obligatoire**, string, max 500 caractères.

**Réponse 200 — Annulation réussie :**

```json
{
    "status": 200,
    "message": "Document annulé de manière permanente. Les stocks ont été restaurés si applicable.",
    "data": null
}
```

**Réponse 400 — Facture déjà payée :**

```json
{
    "status": 400,
    "message": "Une facture déjà payée ne peut pas être annulée.",
    "data": null
}
```

**Réponse 400 — Déjà annulé :**

```json
{
    "status": 400,
    "message": "Ce document est déjà annulé.",
    "data": null
}
```

**Réponse 422 — Motif manquant :**

```json
{
    "status": 422,
    "message": "Les données fournies sont invalides.",
    "errors": {
        "cancel_reason": ["Le motif d'annulation est obligatoire."]
    }
}
```

**Réponse 404 — Document introuvable :**

```json
{
    "status": 404,
    "message": "Document comptable introuvable.",
    "data": null
}
```

---

## 📥 1.9 Export CSV Comptable

**Endpoint** : `GET /api/v1/accounting/export`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`
**Description** : Génère et télécharge un fichier **CSV** (encodé UTF-8 avec BOM pour compatibilité Excel) contenant toutes les **factures/devis** et toutes les **dépenses** de la clinique sur une période donnée. Par défaut, la période est **le mois en cours**.

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `from` | date | Date de début (YYYY-MM-DD). Défaut : 1er du mois. |
| `to` | date | Date de fin (YYYY-MM-DD). Défaut : dernier jour du mois. |

**Réponse — Fichier CSV (HTTP 200) :**

> Le serveur retourne un fichier en streaming, **pas un JSON**. Le frontend doit déclencher un téléchargement.
>
> **Content-Type** : `text/csv; charset=UTF-8`  
> **Content-Disposition** : `attachment; filename="export_compta_YYYYMMDD_YYYYMMDD.csv"`

Structure du CSV (séparateur `;`) :

| Type | Numéro | Date | Tiers | Animal | Source | Montant | Statut | Motif d'annulation |
|---|---|---|---|---|---|---|---|---|
| `INVOICE` | `FACT-2026-0001` | `24/04/2026` | `Alice Mbarga` | `Rex` | `MANUAL` | `50000,00` | `PAID` | |
| `QUOTE` | `DEVIS-2026-0002` | `23/04/2026` | `Paul Biya` | `-` | `MEDICAL_ACT` | `15000,00` | `CANCELLED` | `Doublon` |
| `DEPENSE` | `FAC-2026-99` | `21/05/2026` | `Centravet (Seringues)` | `-` | `SUPPLIES` | `-5000,00` | `PARTIAL` | |

> 💡 **Intégration frontend** : Pour déclencher le téléchargement, faire une requête avec `Authorization: Bearer <token>` et utiliser `URL.createObjectURL()` ou un tag `<a download>`.

---

## 💸 2. Gestion des Dépenses de Clinique

> ⚠️ **Note sur les routes** : Les dépenses sont accessibles via **deux URLs équivalentes** selon le contexte d'intégration :
> - `GET|POST /api/v1/clinic/expenses` — route principale (décrite dans ce module)
> - `GET|POST /api/v1/accounting/expenses` — alias comptable, même comportement
>
> **Recommandation frontend** : Utilisez `GET /api/v1/clinic/expenses` pour la gestion directe du stock, et `GET /api/v1/accounting/expenses` pour l'intégration dans les vues comptables.

> **Règles fonctionnelles (CDC) :**
> - Le montant payé (`amount_paid`) est obligatoire uniquement si le statut est `PARTIAL`.
> - Si le statut est `PAID`, le montant payé est automatiquement égal au montant total.
> - Si le statut est `PENDING` ou `OVERDUE`, le montant payé est forcé à `0`.
> - Si la catégorie `OTHER` est choisie, la catégorie personnalisée (`custom_category`) doit être renseignée manuellement.
> - Tout paiement effectué débite automatiquement le solde de la clinique (`balance`) et génère une écriture comptable de sortie (`OUT`).

### 📦 Enums de Dépenses de Clinique
- **Statut de dépense (`ClinicExpenseStatusEnum`)** : `PAID`, `PENDING`, `PARTIAL`, `OVERDUE`
- **Catégorie de dépense (`ClinicExpenseCategoryEnum`)** : `TRANSPORT`, `SUPPLIES`, `EQUIPMENT`, `PERSONNEL`, `MEDICATIONS`, `MAINTENANCE`, `TRAINING`, `OTHER`

---

### 2.1 Lister les dépenses de la clinique

**Endpoint** : `GET /api/v1/clinic/expenses` (alias : `GET /api/v1/accounting/expenses`)
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`

**Query Parameters :**
| Paramètre | Type | Description |
|---|---|---|
| `status` | string | Filtrer par statut (`PAID`, `PENDING`, `PARTIAL`, `OVERDUE`). |
| `category` | string | Filtrer par catégorie de dépense. |
| `from` | date | Date de début (YYYY-MM-DD). |
| `to` | date | Date de fin (YYYY-MM-DD). |

**Réponse 200 (Paginée) :**

```json
{
    "status": 200,
    "message": "Dépenses récupérées avec succès.",
    "data": {
        "current_page": 1,
        "data": [
            {
                "id": "uuid-expense-1",
                "amount": 15000.0,
                "amount_paid": 5000.0,
                "amount_remaining": 10000.0,
                "category": "SUPPLIES",
                "custom_category": null,
                "description": "Achat de seringues et compresses",
                "expense_date": "2026-05-21",
                "status": "PARTIAL",
                "supplier_name": "Centravet",
                "invoice_number": "FAC-2026-99",
                "payment_method": "CASH",
                "notes": "Acompte payé à la livraison.",
                "creator": {
                    "id": "uuid-vet-1",
                    "first_name": "Jean",
                    "last_name": "Dupont"
                },
                "created_at": "2026-05-21T18:14:16.000000Z"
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

### 2.2 Enregistrer une dépense

**Endpoint** : `POST /api/v1/clinic/expenses`
**Auth** : `Bearer Token` requis
**Rôle requis** : `VET` | `SUPERVISOR`

**Body :**

```json
{
    "amount": 15000,
    "status": "PARTIAL",
    "amount_paid": 5000,
    "category": "SUPPLIES",
    "description": "Achat de seringues et compresses",
    "expense_date": "2026-05-21",
    "supplier_name": "Centravet",
    "invoice_number": "FAC-2026-99",
    "payment_method": "CASH",
    "notes": "Acompte payé à la livraison."
}
```

> **Contraintes de validation :**
> - Si `status` est `PARTIAL`, `amount_paid` est **obligatoire** et doit être compris entre 0 et `amount`.
> - Si `category` est `OTHER`, `custom_category` est **obligatoire** (string, max 100).

**Réponse 201 — Dépense enregistrée :**

```json
{
    "status": 201,
    "message": "Dépense enregistrée avec succès.",
    "data": {
        "expense": {
            "id": "uuid-expense-1",
            "amount": 15000.0,
            "amount_paid": 5000.0,
            "amount_remaining": 10000.0,
            "category": "SUPPLIES",
            "custom_category": null,
            "description": "Achat de seringues et compresses",
            "expense_date": "2026-05-21",
            "status": "PARTIAL",
            "supplier_name": "Centravet",
            "invoice_number": "FAC-2026-99",
            "payment_method": "CASH",
            "notes": "Acompte payé à la livraison.",
            "creator": {
                "id": "uuid-vet-1",
                "first_name": "Jean",
                "last_name": "Dupont"
            },
            "created_at": "2026-05-21T18:14:16.000000Z"
        }
    }
}
```

