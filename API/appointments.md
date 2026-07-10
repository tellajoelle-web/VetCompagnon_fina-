# API Documentation — Module 3 : Rendez-vous & Signalements

> **Auth** : Toutes les routes requièrent un `Bearer Token` JWT.
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur 400/403/404** : `{ status, message, data: null }`
> **Format réponse erreur 422** : `{ status, message, errors }`

---

## 📌 Enums

| Champ                   | Valeurs possibles                                       |
| ----------------------- | ------------------------------------------------------- |
| `urgency` (Signalement) | `NORMAL` \| `URGENT`                                    |
| `status` (Signalement)  | `NEW` \| `IN_PROGRESS` \| `RESOLVED`                    |
| `type` (Rendez-vous)    | `CONSULTATION` \| `VACCINATION` \| `SURGERY` \| `EMERGENCY` \| `FOLLOW_UP` \| `GROOMING` \| `RADIOLOGY` \| `ANALYSIS` \| `OTHER` |
| `status` (Rendez-vous)  | `PENDING` \| `CONFIRMED` \| `IN_PROGRESS` \| `COMPLETED` \| `CANCELED`   |
| `status` (Proposition)  | `PENDING` \| `ACCEPTED` \| `RESCHEDULED` \| `REJECTED`  |

---

## 🚨 SIGNALEMENTS

### 1. Envoyer un signalement

**Endpoint** : `POST /api/v1/signalements`
**Auth** : Bearer Token requis — Rôle `CLIENT`
**Description** : Le client signale un problème concernant un de ses animaux à son vétérinaire abonné. Le client doit avoir un abonnement actif. Les médias (photos) sont optionnels.

**Body (multipart/form-data) :**

| Champ         | Type   | Requis | Description                              |
| ------------- | ------ | ------ | ---------------------------------------- |
| `animal_id`   | uuid   | ✅     | UUID de l'animal concerné                |
| `description` | string | ✅     | Description du problème (max 2000 chars) |
| `urgency`     | string | ✅     | `NORMAL` ou `URGENT`                     |
| `media[]`     | file   | ❌     | Photos/vidéos (max 5 fichiers)           |

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Votre signalement a été envoyé avec succès.",
    "data": {
        "signalement": {
            "id": "uuid-signalement-xxx",
            "animal": { "id": "uuid-animal-xxx", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
            "description": "Il boite depuis ce matin",
            "urgency": "URGENT",
            "status": "NEW",
            "media_urls": ["signalements/uuid/photo1.jpg"],
            "created_at": "2026-04-17T10:00:00Z"
        }
    }
}
```

**Réponse 403 — Pas d'abonnement actif :**

```json
{
    "status": 403,
    "message": "Vous devez être abonné à une clinique pour envoyer un signalement.",
    "data": null
}
```

---

### 2. Lister mes signalements (Client)

**Endpoint** : `GET /api/v1/signalements`
**Auth** : Bearer Token requis — Rôle `CLIENT`
**Description** : Retourne la liste de tous les signalements envoyés par le client.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Signalements récupérés.",
    "data": {
        "signalements": [
            {
                "id": "uuid-signalement-xxx",
                "animal": { "id": "uuid-animal-xxx", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
                "description": "Il boite depuis ce matin",
                "urgency": "URGENT",
                "status": "IN_PROGRESS",
                "media_urls": ["signalements/uuid/photo1.jpg"],
                "created_at": "2026-04-17T10:00:00Z"
            }
        ]
    }
}
```

---

### 3. Lister les signalements reçus (Vétérinaire)

**Endpoint** : `GET /api/v1/clinic/signalements`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Retourne tous les signalements reçus par la clinique, triés par urgence et date.

**Query params :**

- `status` (optionnel) : Filtrer par statut (`NEW`, `IN_PROGRESS`, `RESOLVED`).

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Signalements récupérés.",
    "data": {
        "signalements": [
            {
                "id": "uuid-signalement-xxx",
                "client": { "id": "uuid-user-xxx", "full_name": "Jean Dupont", "photo_url": "users/uuid/photo.jpg" },
                "animal": {
                    "id": "uuid-animal-xxx",
                    "name": "Rex",
                    "species": "Chien",
                    "photo_url": "animals/uuid/photo.jpg"
                },
                "description": "Il boite depuis ce matin",
                "urgency": "URGENT",
                "status": "NEW",
                "media_urls": ["signalements/uuid/photo1.jpg"],
                "created_at": "2026-04-17T10:00:00Z"
            }
        ]
    }
}
```

---

### 4. Détail d'un signalement

**Endpoint** : `GET /api/v1/signalements/{id}`
**Auth** : Bearer Token requis — Rôle `CLIENT` (ses propres signalements), `VET`, `SUPERVISOR`
**Description** : Retourne les détails complets d'un signalement.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Signalement récupéré.",
    "data": {
        "signalement": {
            "id": "uuid-signalement-xxx",
            "client": {
                "id": "uuid-user-xxx",
                "full_name": "Jean Dupont",
                "phone": "+237699000000",
                "photo_url": "users/uuid/photo.jpg"
            },
            "animal": {
                "id": "uuid-animal-xxx",
                "name": "Rex",
                "species": "Chien",
                "breed": "Labrador",
                "photo_url": "animals/uuid/photo.jpg"
            },
            "description": "Il boite depuis ce matin",
            "urgency": "URGENT",
            "status": "NEW",
            "media_urls": ["signalements/uuid/photo1.jpg"],
            "appointment": null,
            "created_at": "2026-04-17T10:00:00Z"
        }
    }
}
```

---

### 5. Mettre à jour le statut d'un signalement (Vétérinaire)

**Endpoint** : `PATCH /api/v1/clinic/signalements/{id}/status`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Permet au vétérinaire de changer le statut du signalement.

**Body :**

```json
{
    "status": "IN_PROGRESS"
}
```

> Valeurs de `status` : `IN_PROGRESS` | `RESOLVED`

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Statut du signalement mis à jour.",
    "data": null
}
```

---

## 📅 RENDEZ-VOUS (AGENDA)

### 6. Créer un rendez-vous (Vétérinaire)

**Endpoint** : `POST /api/v1/appointments`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Le vétérinaire ou superviseur crée un RDV pour un de ses clients abonnés. Peut être lié à un signalement existant (si lié, le signalement passe automatiquement à `IN_PROGRESS`).

**Body :**

```json
{
    "animal_id": "uuid-animal-xxx",
    "date": "2026-04-20T10:00:00Z",
    "motif": "Examen suite à signalement de boiterie",
    "type": "CONSULTATION",
    "signalement_id": "uuid-signalement-xxx"
}
```

| Champ            | Type     | Requis | Description                                             |
| ---------------- | -------- | ------ | ------------------------------------------------------- |
| `animal_id`      | uuid     | ✅     | UUID de l'animal concerné                               |
| `date`           | datetime | ✅     | Date et heure du RDV (ISO 8601)                         |
| `motif`          | string   | ✅     | Raison du RDV (max 500 chars)                           |
| `type`           | string   | ✅     | `CONSULTATION` \| `VACCINATION` \| `SURGERY` \| `EMERGENCY` \| `FOLLOW_UP` \| `GROOMING` \| `RADIOLOGY` \| `ANALYSIS` \| `OTHER` |
| `signalement_id` | uuid     | ❌     | Lier ce RDV à un signalement existant                   |

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Rendez-vous créé avec succès.",
    "data": {
        "appointment": {
            "id": "uuid-appointment-xxx",
            "animal": { "id": "uuid-animal-xxx", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
            "client": { "id": "uuid-user-xxx", "full_name": "Jean Dupont", "photo_url": "users/uuid/photo.jpg" },
            "date": "2026-04-20T10:00:00Z",
            "motif": "Examen suite à signalement de boiterie",
            "type": "CONSULTATION",
            "status": "CONFIRMED",
            "created_at": "2026-04-17T10:00:00Z"
        }
    }
}
```

---

### 7. Modifier un rendez-vous (Vétérinaire)

**Endpoint** : `PATCH /api/v1/appointments/{id}`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Modifie la date, l'heure, le motif ou le type d'un RDV existant. Déclenche une notification push au client.

**Body (tous les champs sont optionnels) :**

```json
{
    "date": "2026-04-21T14:00:00Z",
    "motif": "Examen général",
    "type": "CONSULTATION"
}
```

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rendez-vous mis à jour avec succès.",
    "data": {
        "appointment": {
            "id": "uuid-appointment-xxx",
            "date": "2026-04-21T14:00:00Z",
            "motif": "Examen général",
            "type": "CONSULTATION",
            "status": "CONFIRMED"
        }
    }
}
```

---

### 8. Annuler un rendez-vous (Vétérinaire)

**Endpoint** : `PATCH /api/v1/appointments/{id}/cancel`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Annule un rendez-vous. La saisie d'un motif d'annulation est **obligatoire**. Déclenche une notification push au client.

**Body :**

```json
{
    "cancel_reason": "Le vétérinaire est indisponible à cette date."
}
```

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rendez-vous annulé.",
    "data": null
}
```

---

### 9. Clôturer un rendez-vous (Vétérinaire)

**Endpoint** : `PATCH /api/v1/appointments/{id}/complete`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Marque un rendez-vous comme terminé (statut `COMPLETED`). Le rendez-vous doit être au statut `CONFIRMED` ou `IN_PROGRESS` pour pouvoir être clôturé. Si le RDV est lié à un signalement, celui-ci passe automatiquement à `RESOLVED`. Déclenche également une invitation d'évaluation push au client.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rendez-vous clôturé avec succès.",
    "data": null
}
```

---

### 10. Lister les rendez-vous de la clinique (Vétérinaire)

**Endpoint** : `GET /api/v1/appointments`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Retourne les rendez-vous de la clinique, triés par date. Utile pour la vue calendrier / liste du jour.

**Query params :**

- `start_date` (optionnel) : Date de début (ex: `2026-04-20` ou `2026-04-20T00:00:00Z`).
- `end_date` (optionnel) : Date de fin (ex: `2026-04-20` ou `2026-04-20T23:59:59Z`).
- `status` (optionnel) : Filtrer par statut (`PENDING`, `CONFIRMED`, `IN_PROGRESS`, `COMPLETED`, `CANCELED`).

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rendez-vous récupérés.",
    "data": {
        "appointments": [
            {
                "id": "uuid-appointment-xxx",
                "animal": {
                    "id": "uuid-animal-xxx",
                    "name": "Rex",
                    "species": "Chien",
                    "photo_url": "animals/uuid/photo.jpg"
                },
                "client": { "id": "uuid-user-xxx", "full_name": "Jean Dupont", "photo_url": "users/uuid/photo.jpg" },
                "date": "2026-04-20T10:00:00Z",
                "motif": "Examen suite à boiterie",
                "type": "CONSULTATION",
                "status": "CONFIRMED"
            }
        ]
    }
}
```

---

### 11. Détail d'un rendez-vous

**Endpoint** : `GET /api/v1/appointments/{id}`
**Auth** : Bearer Token requis — Rôle `CLIENT` (ses propres RDV), `VET`, `SUPERVISOR`
**Description** : Retourne les informations complètes d'un rendez-vous.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rendez-vous récupéré.",
    "data": {
        "appointment": {
            "id": "uuid-appointment-xxx",
            "animal": {
                "id": "uuid-animal-xxx",
                "name": "Rex",
                "species": "Chien",
                "breed": "Labrador",
                "photo_url": "animals/uuid/photo.jpg"
            },
            "client": {
                "id": "uuid-user-xxx",
                "full_name": "Jean Dupont",
                "phone": "+237699000000",
                "photo_url": "users/uuid/photo.jpg"
            },
            "clinic": { "id": "uuid-clinic-xxx", "name": "Clinique du Sud" },
            "signalement": {
                "id": "uuid-signalement-xxx",
                "description": "Il boite"
            },
            "date": "2026-04-20T10:00:00Z",
            "motif": "Examen suite à boiterie",
            "type": "CONSULTATION",
            "status": "CONFIRMED",
            "cancel_reason": null,
            "created_at": "2026-04-17T10:00:00Z"
        }
    }
}
```

---

### 12. Mes rendez-vous (Client)

**Endpoint** : `GET /api/v1/me/appointments`
**Auth** : Bearer Token requis — Rôle `CLIENT`
**Description** : Retourne les RDV du client, séparés en deux groupes : à venir et passés.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rendez-vous récupérés.",
    "data": {
        "upcoming": [
            {
                "id": "uuid-appointment-xxx",
                "animal": { "id": "uuid-animal-xxx", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
                "date": "2026-04-20T10:00:00Z",
                "motif": "Examen général",
                "type": "CONSULTATION",
                "status": "CONFIRMED"
            }
        ],
        "past": []
    }
}
```

---

## 💡 PROPOSITIONS DE RENDEZ-VOUS (Côté Client)

### 13. Soumettre une proposition de RDV

**Endpoint** : `POST /api/v1/appointment-proposals`
**Auth** : Bearer Token requis — Rôle `CLIENT`
**Description** : Le client soumet une suggestion de date pour un rendez-vous. Le vétérinaire conserve le pouvoir de décision final (accepter ou reprogrammer).

**Body :**

```json
{
    "animal_id": "uuid-animal-xxx",
    "proposed_date": "2026-04-22T09:00:00Z",
    "motif": "Contrôle post-opératoire"
}
```

| Champ           | Type     | Requis | Description                             |
| --------------- | -------- | ------ | --------------------------------------- |
| `animal_id`     | uuid     | ✅     | UUID de l'animal concerné               |
| `proposed_date` | datetime | ✅     | Date souhaitée par le client (ISO 8601) |
| `motif`         | string   | ✅     | Raison de la demande (max 500 chars)    |

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Votre proposition de rendez-vous a été envoyée.",
    "data": {
        "proposal": {
            "id": "uuid-proposal-xxx",
            "animal": { "id": "uuid-animal-xxx", "name": "Rex", "photo_url": "animals/uuid/photo.jpg" },
            "proposed_date": "2026-04-22T09:00:00Z",
            "motif": "Contrôle post-opératoire",
            "status": "PENDING"
        }
    }
}
```

---

### 14. Lister les propositions reçues (Vétérinaire)

**Endpoint** : `GET /api/v1/clinic/appointment-proposals`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Retourne les propositions de RDV envoyées par les clients, filtrables par statut.

**Query params :**

- `status` (optionnel) : `PENDING`, `ACCEPTED`, `RESCHEDULED`, `REJECTED`.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Propositions récupérées.",
    "data": {
        "proposals": [
            {
                "id": "uuid-proposal-xxx",
                "client": { "id": "uuid-user-xxx", "full_name": "Jean Dupont", "photo_url": "users/uuid/photo.jpg" },
                "animal": {
                    "id": "uuid-animal-xxx",
                    "name": "Rex",
                    "species": "Chien",
                    "photo_url": "animals/uuid/photo.jpg"
                },
                "proposed_date": "2026-04-22T09:00:00Z",
                "motif": "Contrôle post-opératoire",
                "status": "PENDING"
            }
        ]
    }
}
```

---

### 15. Répondre à une proposition (Vétérinaire)

**Endpoint** : `PATCH /api/v1/clinic/appointment-proposals/{id}/respond`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Le vétérinaire accepte la proposition ou reprogramme à une autre date. Si accepté, un RDV est automatiquement créé. Si reprogrammé, le client reçoit une notification avec la nouvelle date.

**Body :**

```json
{
    "action": "ACCEPT"
}
```

_OU (si reprogrammation) :_

```json
{
    "action": "RESCHEDULE",
    "new_date": "2026-04-23T10:00:00Z"
}
```

| Champ      | Type     | Requis          | Description                               |
| ---------- | -------- | --------------- | ----------------------------------------- |
| `action`   | string   | ✅              | `ACCEPT` \| `RESCHEDULE`                  |
| `new_date` | datetime | Si `RESCHEDULE` | Nouvelle date proposée par le vétérinaire |

**Réponse 200 (ACCEPT) :**

```json
{
    "status": 200,
    "message": "Proposition acceptée. Rendez-vous créé.",
    "data": {
        "appointment": {
            "id": "uuid-appointment-xxx",
            "date": "2026-04-22T09:00:00Z",
            "status": "CONFIRMED"
        }
    }
}
```

**Réponse 200 (RESCHEDULE) :**

```json
{
    "status": 200,
    "message": "Le client a été notifié de la nouvelle date.",
    "data": {
        "proposal": {
            "id": "uuid-proposal-xxx",
            "new_date": "2026-04-23T10:00:00Z",
            "status": "RESCHEDULED"
        }
    }
}
```

---

### 16. Commencer un rendez-vous (Vétérinaire)

**Endpoint** : `PATCH /api/v1/appointments/{id}/start`
**Auth** : Bearer Token requis — Rôle `VET`, `SUPERVISOR`
**Description** : Démarre le rendez-vous. Son statut passe à `IN_PROGRESS`, la date et heure de début (`started_at`) sont enregistrées. Le premier acte médical principal (ex: Consultation, Chirurgie...) et son rapport clinique (le tronc commun pour le poids, la température, etc.) sont automatiquement initialisés en base avec le statut `IN_PROGRESS`.

**Path Variable** : `id` — UUID du rendez-vous (`appointments`).

**Réponse 200 — Rendez-vous démarré :**

```json
{
    "status": 200,
    "message": "Rendez-vous démarré avec succès.",
    "data": {
        "appointment": {
            "id": "uuid-appointment-xxx",
            "date": "2026-04-22T09:00:00Z",
            "status": "IN_PROGRESS"
        },
        "medical_acts": [
            {
                "id": "uuid-act-xxx",
                "act_type": "CONSULTATION",
                "status": "IN_PROGRESS",
                "medical_report_id": "uuid-report-xxx"
            }
        ]
    }
}
```

**Réponse 400 — Statut invalide :**

```json
{
    "status": 400,
    "message": "Un rendez-vous terminé ou annulé ne peut pas être démarré.",
    "data": null
}
```

---

### 17. Résumé consolidé du rendez-vous / dossier médical (Client / Vétérinaire)

**Endpoint** : `GET /api/v1/appointments/{id}/summary`
**Auth** : Bearer Token requis — Tous les rôles autorisés (filtrage par propriétaire pour le `CLIENT`)
**Description** : Récupère la vue consolidée complète d'un rendez-vous : informations de l'animal, du client, de la clinique, tous les actes médicaux effectués avec leurs rapports cliniques spécialisés (consultation, chirurgie, vaccination, etc.), les pièces jointes, et toutes les prescriptions émises avec leurs détails.

**Path Variable** : `id` — UUID du rendez-vous (`appointments`).

**Réponse 200 — Résumé récupéré :**

```json
{
    "status": 200,
    "message": "Résumé du rendez-vous récupéré avec succès.",
    "data": {
        "appointment": {
            "id": "uuid-appointment-xxx",
            "animal": {
                "id": "uuid-animal-xxx",
                "name": "Rex",
                "species": "Chien",
                "breed": "Labrador",
                "photo_url": "animals/uuid/photo.jpg"
            },
            "client": {
                "id": "uuid-user-xxx",
                "full_name": "Jean Dupont",
                "phone": "0600000000",
                "photo_url": "users/uuid/photo.jpg"
            },
            "date": "2026-04-22T09:00:00Z",
            "motif": "Contrôle post-opératoire",
            "type": "SURGERY",
            "status": "COMPLETED"
        },
        "medical_acts": [
            {
                "id": "uuid-act-xxx",
                "act_type": "SURGERY",
                "sequence_order": 1,
                "status": "COMPLETED",
                "billing_price": 150.00,
                "billing_tax_rate": 20.00,
                "started_at": "2026-04-22T09:10:00Z",
                "ended_at": "2026-04-22T10:30:00Z",
                "performed_by": {
                    "id": "uuid-vet-xxx",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "uuid-report-xxx",
                    "weight": 28.5,
                    "temperature": 38.5,
                    "notes": "Chirurgie réussie.",
                    "validated_at": "2026-04-22T10:30:00Z",
                    "validated_by": {
                        "id": "uuid-vet-xxx",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "surgical_protocol": "Anesthésie générale, incision ventrale...",
                        "surgeon_id": "uuid-vet-xxx"
                    },
                    "attachments": []
                }
            }
        ],
        "prescriptions": [
            {
                "id": "uuid-prescription-xxx",
                "prescription_number": "ORD-20260422-001",
                "issued_at": "2026-04-22T10:30:00Z",
                "duration_days": 10,
                "delivered": true,
                "issued_by": "Dr. Jean Dupont",
                "medications": [
                    {
                        "id": "uuid-med-xxx",
                        "medication_name": "Amoxicilline",
                        "dosage": "1 comprimé matin et soir",
                        "frequency": "2x/jour",
                        "route": "ORALE",
                        "duration": "10 jours"
                    }
                ]
            }
        ]
    }
}
```

