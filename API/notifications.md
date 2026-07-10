# API Documentation - Module 9 : Notifications

Ce module gère un centre de notifications In-App couplé à des Push Notifications externes (basées sur la plateforme OneSignal).

Toutes vos requêtes vers `/api/v1/notifications` nécessitent un jeton d'authentification valide `Bearer`.

---

## 1. Historique des Notifications (In-App)

Tous les types d'alertes listées dans les différents use-case (Vaccinations, Rendez-vous, Abonnements, Campagnes) retombent dans cet inbox central de l'utilisateur.

*(Note: Concernant OneSignal, le Backend n'a plus besoin d'enregistrer les player_ids. Le client mobile/web doit simplement s'identifier auprès de l'API de OneSignal en effectuant un `OneSignal.login("UUID_DE_LUTILISATEUR")`).*

### 1.1 Lister ses notifications
**Endpoint:** `GET /api/v1/notifications`
**Rôles:** Tous
**Description:** Récupère de façon chronologique, l'historique complet, les non-lues apparaissent avec `is_read = false`.
**Réponse Succès (200 OK):**
```json
{
  "success": true,
  "data": {
    "unread_count": 5,
    "notifications": [
      {
        "id": "uuid",
        "event_type": "APPOINTMENT_CONFIRMED",
        "channel": "in_app",
        "title_fr": "Rendez-vous Confirmé 🎉",
        "title_en": "Appointment Confirmed 🎉",
        "body_fr": "Votre rendez-vous pour Rex le 18/04/2026 a été confirmé.",
        "body_en": "Your appointment for Rex on 04/18/2026 has been confirmed.",
        "data": {
            "appointment_id": "uuid",
            "animal_name": "Rex"
        },
        "is_read": false,
        "created_at": "2026-04-18T10:00:23.000000Z"
      }
    ]
  }
}
```

### 1.2 Marquer une notification spécifique comme lue
**Endpoint:** `PATCH /api/v1/notifications/{id}/read`
**Rôles:** Tous
**Body:** Aucun.

**Réponse Succès (200 OK):**
```json
{
  "success": true,
  "message": "Notification marquée comme lue."
}
```

### 1.3 Marquer la totalité de sa boîte de réception comme lue
**Endpoint:** `PATCH /api/v1/notifications/read-all`
**Rôles:** Tous
**Body:** Aucun.

**Réponse Succès (200 OK):**
```json
{
  "success": true,
  "message": "Toutes les notifications ont été marquées comme lues."
}
```

---

## 2. Campagnes et Annonces (Marketing & B2B)

Ce système permet aux vétérinaires de communiquer avec leurs clients (Campagnes) et aux fournisseurs de cibler les vétérinaires (Annonces). Contrairement aux notifications classiques, une campagne possède une période de validité et peut contenir une image.

### 2.1 Envoyer une campagne / annonce
**Endpoint:** `POST /api/v1/notifications/campaigns`  
**Rôles:** Vétérinaire (`VET`), Super Admin (`SUPER_ADMIN`), Fournisseur (`SUPPLIER`)

**Body attendu :**
```json
{
  "scope": "ALL_CLIENTS", // ALL_CLIENTS | ALL_SUBSCRIBERS | ALL_VETS | SINGLE_USER | SPECIFIC_USERS
  "title": "Offre spéciale", // Requis, max 120 caractères
  "description": "Une offre réservée à quelques clients...", // Requis, max 1000 caractères
  "image_url": "https://...", // Optionnel
  "start_date": "2026-05-16 10:00:00",
  "end_date": "2026-05-30 23:59:59",
  "clinic_id": "uuid", // Requis si scope = ALL_CLIENTS
  "target_user_id": "uuid", // Requis si scope = SINGLE_USER
  "target_user_ids": ["uuid1", "uuid2"] // Requis si scope = SPECIFIC_USERS
}
```

**Réponse Succès (201 Created):**
```json
{
  "success": true,
  "message": "Campagne de notification envoyée avec succès.",
  "data": {
    "campaign": {
      "id": "uuid",
      "scope": "ALL_CLIENTS",
      "status": "sent",
      "recipients_count": 45,
      "title": "Campagne de vaccination",
      "description": "Venez faire vacciner vos animaux...",
      "image_url": "https://...",
      "start_date": "2026-05-16T10:00:00.000000Z",
      "end_date": "2026-05-30T23:59:59.000000Z",
      "created_at": "2026-05-16T09:00:00.000000Z"
    }
  }
}
```

> **Règles métier :**
> - **Multi-langue** : Comme le contenu est rédigé par l'utilisateur, un seul champ `title` et `description` est utilisé. Le système duplique automatiquement ces valeurs pour les notifications push/in-app (FR/EN).
> - **Image** : L'URL de l'image est retournée dans l'objet campagne et incluse dans les métadonnées de la notification.
> - **Période** : Une campagne n'est plus visible pour les destinataires une fois la date `end_date` passée.

### 2.2 Lister les campagnes (Interface Dashboard)
**Endpoint:** `GET /api/v1/notifications/campaigns`  
**Rôles:** Tous

Le comportement et les résultats de ce endpoint varient selon le rôle de l'utilisateur connecté :

#### A. Cas du rôle CLIENT
- **Visibilité** : Ne voit que les campagnes **actives** (période en cours).
- **Contenu** : Campagnes de sa clinique actuelle (`ALL_CLIENTS`), campagnes globales (`ALL_SUBSCRIBERS`) ou ciblées (`SINGLE_USER` ou `SPECIFIC_USERS`).
- **Pagination** : 20 par page.

#### B. Cas du rôle VET / SUPERVISOR
- **Visibilité** : Voit toutes les campagnes (passées et futures).
- **Contenu** : Campagnes créées par lui ou sa clinique + **Annonces des fournisseurs** (`ALL_VETS`).
- **Pagination** : 50 par page.
- **Filtres** : `?start_date=...&end_date=...` (optionnels) pour filtrer son historique.

#### C. Cas du rôle SUPPLIER
- **Visibilité** : Voit son propre historique d'annonces.
- **Pagination** : 50 par page.

**Réponse Succès (200 OK):**
```json
{
  "success": true,
  "data": {
    "campaigns": [
      {
        "id": "uuid",
        "scope": "ALL_CLIENTS",
        "title": "Promo Croquettes !",
        "description": "Profitez de -20% toute la semaine.",
        "image_url": "https://cdn.example.com/promo.jpg",
        "start_date": "2026-05-16T10:00:00.000000Z",
        "end_date": "2026-05-23T23:59:59.000000Z",
        "status": "sent",
        "recipients_count": 45,
        "created_at": "2026-05-16T09:00:00.000000Z"
      }
    ],
    "meta": {
      "total": 12,
      "per_page": 20,
      "current_page": 1,
      "last_page": 1
    }
  }
}
```

---

## 3. Référentiel des types de notifications (Enum)

Ce tableau liste tous les types de notifications que le frontend peut recevoir dans le champ `event_type` ou `type` de la réponse API. 
Chaque notification est bilingue par défaut (`title_fr`, `title_en`, etc.).

### 3.1 Notifications pour le rôle CLIENT
| Type (Event) | Catégorie | Description |
| :--- | :--- | :--- |
| `APPOINTMENT_CONFIRMED` | MEDICAL | Le rendez-vous a été validé par la clinique. |
| `APPOINTMENT_MODIFIED` | MEDICAL | Le vétérinaire a changé la date/heure du RDV. |
| `APPOINTMENT_CANCELED` | MEDICAL | Le RDV est annulé (avec motif). |
| `APPOINTMENT_REMINDER` | MEDICAL | Rappel automatique avant le RDV. Envoyé 24h avant, puis 1h avant. Le champ `hours_before` indique le délai exact. |
| `APPOINTMENT_COMPLETED` | MEDICAL | Consultation terminée (déclenche souvent une demande d'avis). |
| `APPOINTMENT_PROPOSAL_RESCHEDULED` | MEDICAL | Le vétérinaire propose une nouvelle date suite à une demande du client. |
| `VACCINE_REMINDER` | MEDICAL | Rappel de vaccination. Envoyé aux heures saisies par le vétérinaire lors de la complétion du rapport vaccinal. Le champ `hours_before` indique le délai avant le RDV. |
| `REVIEW_INVITATION`     | MEDICAL | Invitation à noter la clinique (ouvre généralement une modale). |
| `SUBSCRIPTION_REMOVED`  | SYSTEM | Le vétérinaire a mis fin à l'abonnement du client. |
| `CAMPAIGN_RECEIVED`     | MARKETING | Notification manuelle envoyée via le module Campagne. |

### 3.2 Notifications pour les rôles VET / SUPERVISOR
| Type (Event) | Catégorie | Description |
| :--- | :--- | :--- |
| `APPOINTMENT_PROPOSAL_SENT` | MEDICAL | Un client a envoyé une demande de RDV. |
| `SIGNALEMENT_RECEIVED`     | MEDICAL | Un client a envoyé un signalement médical (Urgent ou Normal). |
| `SUBSCRIPTION_NEW`         | SYSTEM  | Nouveau client abonné à la clinique. |
| `SUBSCRIPTION_ENDED`       | SYSTEM  | Un client s'est désabonné de la clinique. |
| `SUBSCRIPTION_CHANGED_VET` | SYSTEM  | Un client a migré vers un autre vétérinaire (notifie l'ancien). |
| `STOCK_LOW_ALERT`          | STOCK   | Le stock d'un produit est inférieur au seuil d'alerte. |
| `STOCK_EXPIRY_ALERT`       | STOCK   | Un produit arrive à la date de péremption. |
| `SUPPLIER_ANNOUNCEMENT`    | B2B     | Un fournisseur a publié une nouvelle offre/annonce. |
| `ORDER_SHIPPED`            | B2B     | Une commande passée au fournisseur a été expédiée. |
| `LICENSE_RENEWAL_REMINDER_J7`| SYSTEM | La licence VetCompagnon de la clinique expire dans 7 jours. |
| `LICENSE_RENEWAL_REMINDER_J3`| SYSTEM | La licence VetCompagnon de la clinique expire dans 3 jours. |
| `LICENSE_RENEWAL_REMINDER_J1`| SYSTEM | La licence VetCompagnon de la clinique expire demain. |
| `LICENSE_RENEWAL_REMINDER_J0`| SYSTEM | La licence VetCompagnon de la clinique expire aujourd'hui. |

### 3.3 Notifications pour le rôle SUPPLIER
| Type (Event) | Catégorie | Description |
| :--- | :--- | :--- |
| `ORDER_VALIDATED_BY_VET`   | B2B | Une nouvelle commande vient d'être validée et payée par un VET. |
| `ORDER_DELIVERED`          | B2B | Le vétérinaire a confirmé la réception de la commande. |
| `SUPPLIER_ACCOUNT_APPROVED`| B2B | Le Super Admin a validé le compte du fournisseur. |
| `SUPPLIER_ACCOUNT_REJECTED`| B2B | Le compte fournisseur a été refusé par l'administration. |
| `SUPPLIER_LICENSE_RENEWAL_REMINDER_J7`| SYSTEM | La licence VetCompagnon du fournisseur expire dans 7 jours. |
| `SUPPLIER_LICENSE_RENEWAL_REMINDER_J3`| SYSTEM | La licence VetCompagnon du fournisseur expire dans 3 jours. |
| `SUPPLIER_LICENSE_RENEWAL_REMINDER_J1`| SYSTEM | La licence VetCompagnon du fournisseur expire demain. |
| `SUPPLIER_LICENSE_RENEWAL_REMINDER_J0`| SYSTEM | La licence VetCompagnon du fournisseur expire aujourd'hui. |
