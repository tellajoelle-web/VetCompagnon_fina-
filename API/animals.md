# API Documentation — Module 2 : Gestion des Animaux & Dossiers Médicaux

> **Auth** : Toutes les routes requièrent un `Bearer Token` JWT sauf mention contraire.
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur 400/401/403/404** : `{ status, message, data: null }`
> **Format réponse erreur 422** : `{ status, message, errors }`
>
> **Rôles** : `VET` | `SUPERVISOR` | `CLIENT`

---

## 📌 Logique d'Accès

| Rôle         | Accès                                                                                          |
| ------------ | ---------------------------------------------------------------------------------------------- |
| `CLIENT`     | Voit uniquement ses propres animaux. Peut créer, modifier, archiver.                           |
| `VET`        | Voit tous les animaux de sa clinique (via abonnement client). Peut consulter, créer, modifier. |
| `SUPERVISOR` | Accès en lecture aux animaux de la clinique.                                                   |

---

## 📝 Énumérations

| Enum           | Valeurs                              |
| -------------- | ------------------------------------ |
| `AnimalSex`    | `MALE` \| `FEMALE` \| `UNKNOWN`      |
| `AnimalStatus` | `ACTIVE` \| `ARCHIVED` \| `DECEASED` |

---

## 🐾 1. Créer un animal

**Endpoint** : `POST /api/v1/animals`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT`, `VET`
**Description** : Crée un nouvel animal. Le `owner_id` est automatiquement défini à l'utilisateur connecté (pour un `CLIENT`) ou peut être spécifié (pour un `VET` qui enregistre l'animal d'un client).

**Body :**

```json
{
  "name": "Rex",
  "species_id": "uuid-species-chien",
  "breed_id": "uuid-breed-labrador",
  "birth_date": "2020-06-15",
  "sex": "MALE",
  "color_signs": "Robe noire avec tache blanche sur la patte avant droite",
  "microchip": "985112345678901",
  "allergies": "Pénicilline",
  "chronic_diseases": null,
  "medical_notes": null,
  "photo": null,
  "owner_id": null,
  "custom_species": null,
  "custom_breed": null
}
```

> - `species_id` : **obligatoire**. UUID d'une espèce retournée par `/dictionary/species`.
> - `breed_id` : **(optionnel)**. UUID d'une race retournée par `/dictionary/breeds/{species_id}`.
> - `birth_date` : **(optionnel)**. Format `YYYY-MM-DD`.
> - `sex` : **obligatoire**. ENUM: `MALE`, `FEMALE`, `UNKNOWN`.
> - `color_signs`, `microchip`, `allergies`, `chronic_diseases`, `medical_notes` : **(optionnel)**.
> - `photo` : **(optionnel)**. Fichier image (`multipart/form-data`). Max 5MB. Formats : `jpg`, `jpeg`, `png`, `webp`.
> - `owner_id` : **(optionnel)**. Uniquement utilisable par `VET`. Si omis par un `CLIENT`, son propre ID est utilisé.
> - `custom_species`, `custom_breed` : **(optionnels)**. Utilisable pour la saisie libre quand `species_id` ou `breed_id` pointent vers 'Autre' ou 'Autres'.

**Réponse 201 — Animal créé :**

```json
{
  "status": 201,
  "message": "Animal enregistré avec succès.",
  "data": {
    "id": "uuid-animal-xxx",
    "name": "Rex",
    "species": {
      "id": "uuid-species-chien",
      "name": "Chien"
    },
    "breed": {
      "id": "uuid-breed-labrador",
      "name": "Labrador Retriever"
    },
    "birth_date": "2020-06-15",
    "age": "5 ans",
    "sex": "MALE",
    "photo_url": null,
    "color_signs": "Robe noire avec tache blanche sur la patte avant droite",
    "microchip": "985112345678901",
    "allergies": "Pénicilline",
    "chronic_diseases": null,
    "medical_notes": null,
    "current_weight": null,
    "status": "ACTIVE",
    "custom_species": null,
    "custom_breed": null,
    "owner": {
      "id": "uuid-owner-xxx",
      "first_name": "Alice",
      "last_name": "Mbarga",
      "photo_url": "users/uuid/photo.jpg"
    },
    "created_at": "2026-04-14T19:36:22Z"
  }
}
```

**Réponse 403 — Rôle non autorisé :**

```json
{
  "status": 403,
  "message": "Vous n'êtes pas autorisé à effectuer cette action.",
  "data": null
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides.",
  "errors": {
    "name": ["Le nom de l'animal est requis."],
    "species_id": ["L'espèce est requise."],
    "sex": [
      "Le sexe sélectionné est invalide. Valeurs : MALE, FEMALE, UNKNOWN."
    ]
  }
}
```

---

## 📋 2. Lister les animaux

**Endpoint** : `GET /api/v1/animals`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT`, `VET`, `SUPERVISOR`
**Description** :

- **CLIENT** : Retourne uniquement ses animaux.
- **VET / SUPERVISOR** : Retourne tous les animaux des clients abonnés à leur clinique.

**Query params :**

| Paramètre  | Type    | Description                                                                              |
| ---------- | ------- | ---------------------------------------------------------------------------------------- |
| `status`   | string  | Filtre : `active` (actifs), `inactive` (archivés/décédés), `all` (tous). Défaut : `all`. |
| `search`   | string  | Recherche par nom de l'animal.                                                           |
| `per_page` | integer | Nombre d'éléments par page (défaut : 15).                                                |
| `page`     | integer | Numéro de page (défaut : 1).                                                             |

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Animaux récupérés avec succès.",
  "data": {
    "animals": [
      {
        "id": "uuid-animal-xxx",
        "name": "Rex",
        "species": {
          "id": "uuid-species-chien",
          "name": "Chien"
        },
        "breed": {
          "id": "uuid-breed-labrador",
          "name": "Labrador Retriever"
        },
        "birth_date": "2020-06-15",
        "age": "5 ans",
        "sex": "MALE",
        "photo_url": null,
        "current_weight": 28.5,
        "status": "ACTIVE",
        "custom_species": null,
        "custom_breed": null,
        "owner": {
          "id": "uuid-owner-xxx",
          "first_name": "Alice",
          "last_name": "Mbarga",
          "photo_url": "users/uuid/photo.jpg"
        }
      }
    ],
    "pagination": {
      "total": 42,
      "per_page": 15,
      "current_page": 1,
      "last_page": 3
    }
  }
}
```

---

## 🔍 3. Détail d'un animal

**Endpoint** : `GET /api/v1/animals/{id}`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT`, `VET`, `SUPERVISOR`
**Description** : Retourne les informations complètes d'un animal. Un `CLIENT` ne peut consulter que ses propres animaux.

**Path Variable** : `id` — UUID de l'animal.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Animal récupéré avec succès.",
  "data": {
    "id": "uuid-animal-xxx",
    "name": "Rex",
    "species": {
      "id": "uuid-species-chien",
      "name": "Chien"
    },
    "breed": {
      "id": "uuid-breed-labrador",
      "name": "Labrador Retriever"
    },
    "birth_date": "2020-06-15",
    "age": "5 ans",
    "sex": "MALE",
    "photo_url": "animals/uuid-animal-xxx/photo/uuid.jpg",
    "color_signs": "Robe noire avec tache blanche",
    "microchip": "985112345678901",
    "allergies": "Pénicilline",
    "chronic_diseases": null,
    "medical_notes": null,
    "current_weight": 28.5,
    "status": "ACTIVE",
    "custom_species": null,
    "custom_breed": null,
    "owner": {
      "id": "uuid-owner-xxx",
      "first_name": "Alice",
      "last_name": "Mbarga",
      "phone": "+237699000000",
      "photo_url": "users/uuid/photo.jpg"
    },
    "created_at": "2026-04-14T19:36:22Z",
    "updated_at": "2026-04-14T19:36:22Z"
  }
}
```

**Réponse 403 — Accès non autorisé :**

```json
{
  "status": 403,
  "message": "Vous n'êtes pas autorisé à consulter cet animal.",
  "data": null
}
```

**Réponse 404 — Animal introuvable :**

```json
{
  "status": 404,
  "message": "Animal introuvable.",
  "data": null
}
```

---

## ✏️ 4. Mettre à jour un animal

**Endpoint** : `PATCH /api/v1/animals/{id}`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT` (son animal), `VET`
**Description** : Met à jour les informations d'un animal. Tous les champs sont optionnels (PATCH sémantique).

**Path Variable** : `id` — UUID de l'animal.

**Body :**

```json
{
  "name": "Rex Junior",
  "breed_id": "uuid-breed-labrador",
  "birth_date": "2020-06-15",
  "sex": "MALE",
  "color_signs": "Robe noire",
  "microchip": "985112345678901",
  "allergies": "Pénicilline, Amoxicilline",
  "chronic_diseases": "Arthrose légère",
  "medical_notes": "Surveiller les articulations",
  "photo": null,
  "custom_species": null,
  "custom_breed": null
}
```

> - Tous les champs sont **(optionnel)**.
> - `photo` : Fichier image `multipart/form-data`. Si fournie, **remplace** l'ancienne photo (l'ancienne est supprimée de R2).
> - `species_id` n'est **pas modifiable** après création.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Animal mis à jour avec succès.",
  "data": {
    "id": "uuid-animal-xxx",
    "name": "Rex Junior",
    "species": {
      "id": "uuid-species-chien",
      "name": "Chien"
    },
    "breed": {
      "id": "uuid-breed-labrador",
      "name": "Labrador Retriever"
    },
    "birth_date": "2020-06-15",
    "age": "5 ans",
    "sex": "MALE",
    "photo_url": "animals/uuid-animal-xxx/photo/new-uuid.jpg",
    "color_signs": "Robe noire",
    "microchip": "985112345678901",
    "allergies": "Pénicilline, Amoxicilline",
    "chronic_diseases": "Arthrose légère",
    "medical_notes": "Surveiller les articulations",
    "current_weight": 28.5,
    "status": "ACTIVE",
    "custom_species": null,
    "custom_breed": null,
    "owner": {
      "id": "uuid-owner-xxx",
      "first_name": "Alice",
      "last_name": "Mbarga",
      "phone": "+237699000000",
      "photo_url": "users/uuid/photo.jpg"
    },
    "created_at": "2026-04-14T19:36:22Z",
    "updated_at": "2026-04-14T20:00:00Z"
  }
}
```

**Réponse 403 — Accès non autorisé :**

```json
{
  "status": 403,
  "message": "Vous n'êtes pas autorisé à modifier cet animal.",
  "data": null
}
```

---

## 🗑️ 5. Archiver / Supprimer un animal

**Endpoint** : `DELETE /api/v1/animals/{id}`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT` (son animal), `VET`
**Description** : Archive l'animal (soft-delete métier : `status = ARCHIVED` ou `DECEASED`).

**Query params :**

| Paramètre | Type   | Description                                                                   |
| --------- | ------ | ----------------------------------------------------------------------------- |
| `action`  | string | `archive` (défaut) \| `deceased`. Passe le statut à `ARCHIVED` ou `DECEASED`. |

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Animal archivé avec succès.",
  "data": null
}
```

---

## ⚖️ 6. Enregistrer une pesée

**Endpoint** : `POST /api/v1/animals/{id}/weight`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT`, `VET`, `SUPERVISOR`
**Description** : Enregistre une pesée pour un animal et met à jour son `current_weight`.

**Path Variable** : `id` — UUID de l'animal.

**Body :**

```json
{
  "weight": 29.3,
  "date": "2026-04-14"
}
```

> - `weight` : **obligatoire**. Nombre décimal positif (kg). Ex: `29.3`.
> - `date` : **obligatoire**. Format `YYYY-MM-DD`. Ne peut pas être dans le futur.

**Réponse 201 — Pesée enregistrée :**

```json
{
  "status": 201,
  "message": "Pesée enregistrée avec succès.",
  "data": {
    "id": "uuid-weight-xxx",
    "weight": 29.3,
    "date": "2026-04-14",
    "recorded_by": {
      "id": "uuid-user-xxx",
      "full_name": "Alice Mbarga",
      "role": "CLIENT"
    },
    "current_weight": 29.3
  }
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides.",
  "errors": {
    "weight": ["Le poids doit être un nombre positif."],
    "date": ["La date ne peut pas être dans le futur."]
  }
}
```

---

## 📈 7. Historique de poids

**Endpoint** : `GET /api/v1/animals/{id}/weight/history`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT`, `VET`, `SUPERVISOR`
**Description** : Retourne l'historique complet des pesées pour un animal (pour générer une courbe de poids).

**Path Variable** : `id` — UUID de l'animal.

**Query params :**

| Paramètre | Type   | Description                          |
| --------- | ------ | ------------------------------------ |
| `from`    | string | Date de début (format `YYYY-MM-DD`). |
| `to`      | string | Date de fin (format `YYYY-MM-DD`).   |

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Historique de poids récupéré avec succès.",
  "data": {
    "animal_id": "uuid-animal-xxx",
    "animal_name": "Rex",
    "current_weight": 29.3,
    "records": [
      {
        "id": "uuid-weight-001",
        "weight": 27.0,
        "date": "2025-10-01",
        "recorded_by": {
          "id": "uuid-user-xxx",
          "full_name": "Alice Mbarga",
          "role": "CLIENT"
        }
      },
      {
        "id": "uuid-weight-002",
        "weight": 28.5,
        "date": "2026-01-15",
        "recorded_by": {
          "id": "uuid-vet-xxx",
          "full_name": "Dr. Jean Dupont",
          "role": "VET"
        }
      },
      {
        "id": "uuid-weight-003",
        "weight": 29.3,
        "date": "2026-04-14",
        "recorded_by": {
          "id": "uuid-user-xxx",
          "full_name": "Alice Mbarga",
          "role": "CLIENT"
        }
      }
    ]
  }
}
```

---

## 📚 8. Dictionnaire des espèces

**Endpoint** : `GET /api/v1/dictionary/species`
**Auth** : Bearer Token requis
**Description** : Retourne la liste de toutes les espèces supportées.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Espèces récupérées avec succès.",
  "data": {
    "species": [
      { "id": "uuid-species-001", "name": "Chien", "icon": "🐶" },
      { "id": "uuid-species-002", "name": "Chat", "icon": "🐱" },
      { "id": "uuid-species-003", "name": "Lapin", "icon": "🐰" },
      { "id": "uuid-species-004", "name": "Oiseau", "icon": "🦜" },
      { "id": "uuid-species-005", "name": "Reptile", "icon": "🦎" },
      { "id": "uuid-species-006", "name": "Autre", "icon": "🐾" }
    ]
  }
}
```

---

## 🐕 9. Dictionnaire des races

**Endpoint** : `GET /api/v1/dictionary/breeds/{species_id}`
**Auth** : Bearer Token requis
**Description** : Retourne la liste des races associées à une espèce.

**Path Variable** : `species_id` — UUID de l'espèce.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Races récupérées avec succès.",
  "data": {
    "species": {
      "id": "uuid-species-001",
      "name": "Chien"
    },
    "breeds": [
      { "id": "uuid-breed-001", "name": "Berger Allemand" },
      { "id": "uuid-breed-002", "name": "Labrador Retriever" },
      { "id": "uuid-breed-003", "name": "Golden Retriever" },
      { "id": "uuid-breed-004", "name": "Bouledogue Français" },
      { "id": "uuid-breed-005", "name": "Beagle" }
    ]
  }
}
```

**Réponse 404 — Espèce introuvable :**

```json
{
  "status": 404,
  "message": "Espèce introuvable.",
  "data": null
}
```

---

## 📋 10. Dossier Médical de l'Animal

**Endpoint** : `GET /api/v1/animals/{id}/medical-records`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT`, `VET`, `SUPERVISOR`
**Description** : Récupère le résumé du dossier médical d'un animal (informations, consultations historiques, historique de poids et statistiques).

**Path Variable** : `id` — UUID de l'animal.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Dossier médical récupéré avec succès.",
  "data": {
    "animal": {
      "id": "uuid-animal-xxx",
      "name": "Rex",
      "species": { "id": "uuid-species-xxx", "name": "Chien" },
      "breed": { "id": "uuid-breed-xxx", "name": "Labrador" },
      "age": "5 ans",
      "sex": "MALE",
      "photo_url": "animals/uuid/photo.jpg",
      "current_weight": 29.3,
      "owner": {
        "id": "uuid-owner-xxx",
        "first_name": "Alice",
        "last_name": "Mbarga",
        "full_name": "Alice Mbarga",
        "photo_url": "users/uuid/photo.jpg"
      }
    },
    "consultations": [
      {
        "id": "uuid-consultation-xxx",
        "date": "2026-04-14T10:00:00Z",
        "vet": {
          "id": "uuid-vet-xxx",
          "full_name": "Dr. Dupont",
          "clinic": "Clinique Vétérinaire du Sud"
        },
        "diagnosis": "Dermatite allergique",
        "status": "COMPLETED",
        "treatments_count": 2
      }
    ],
    "weight_records": [
      {
        "id": "uuid-weight-xxx",
        "weight": 29.3,
        "date": "2026-04-14"
      }
    ],
    "stats": {
      "total_consultations": 1,
      "last_consultation_at": "2026-04-14T10:00:00Z",
      "current_weight": 29.3
    }
  }
}
```

---

## ⚕️ 11. Créer une consultation

**Endpoint** : `POST /api/v1/consultations`
**Auth** : Bearer Token requis
**Rôle requis** : `VET` uniquement
**Description** : Crée un compte-rendu de consultation pour un animal. Seul un vétérinaire peut en créer, et l'animal doit appartenir à un client abonné à sa clinique. Met éventuellement à jour le poids actuel de l'animal.

**Body :**

```json
{
  "animal_id": "uuid-animal-xxx",
  "appointment_id": null,
  "weight": 29.5,
  "heart_rate": 80,
  "respiratory_rate": 20,
  "temperature": 38.5,
  "mucous_membranes": "Roses",
  "general_state": "Bon état général",
  "owner_complaint": "Se gratte beaucoup",
  "symptoms": "Rougeurs sur le ventre",
  "suspicion": "Allergie alimentaire",
  "exams": null,
  "diagnosis": "Dermatite",
  "evolution": null,
  "notes": "Changer croquettes"
}
```

> - `animal_id` : **obligatoire**. UUID de l'animal.
> - Tous les autres champs sont **(optionnels)** mais structurés pour correspondre au compte-rendu médical.

**Réponse 201 :**

```json
{
  "status": 201,
  "message": "Consultation enregistrée avec succès.",
  "data": {
    "id": "uuid-consultation-xxx",
    "animal_id": "uuid-animal-xxx",
    "clinic_id": "uuid-clinic-xxx",
    "vet": { "id": "uuid-vet-xxx", "full_name": "Dr. Dupont" },
    "weight": 29.5,
    "temperature": 38.5,
    "diagnosis": "Dermatite",
    "status": "COMPLETED",
    "treatments": [],
    "created_at": "2026-04-14T10:00:00Z",
    "updated_at": "2026-04-14T10:00:00Z"
  }
}
```

**Réponse 403 — Accès refusé :**

```json
{
  "status": 403,
  "message": "Cet animal n'appartient pas à un client de votre clinique.",
  "data": null
}
```

---

## 📄 12. Détail d'une consultation

**Endpoint** : `GET /api/v1/consultations/{id}`
**Auth** : Bearer Token requis
**Rôles autorisés** : `CLIENT` (pour son animal), `VET`, `SUPERVISOR` (de la clinique)
**Description** : Récupère les détails complets d'une consultation, incluant les traitements associés.

**Path Variable** : `id` — UUID de la consultation.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Consultation récupérée avec succès.",
  "data": {
    "id": "uuid-consultation-xxx",
    "animal_id": "uuid-animal-xxx",
    "clinic_id": "uuid-clinic-xxx",
    "vet": { "id": "uuid-vet-xxx", "full_name": "Dr. Dupont" },
    "weight": 29.5,
    "heart_rate": 80,
    "respiratory_rate": 20,
    "temperature": 38.5,
    "mucous_membranes": "Roses",
    "general_state": "Bon",
    "owner_complaint": "Se gratte",
    "symptoms": "Rougeurs",
    "suspicion": "Allergie",
    "exams": null,
    "diagnosis": "Dermatite",
    "evolution": null,
    "notes": "Suivre l'évolution",
    "status": "COMPLETED",
    "treatments": [
      {
        "id": "uuid-treatment-xxx",
        "medication": "Cortisone",
        "dosage": "1 cp/jour",
        "duration": "5 jours",
        "date": "2026-04-14"
      }
    ],
    "created_at": "2026-04-14T10:00:00Z",
    "updated_at": "2026-04-14T10:00:00Z"
  }
}
```

---

## 💊 13. Ajouter des traitements

**Endpoint** : `POST /api/v1/consultations/{id}/treatments`
**Auth** : Bearer Token requis
**Rôle requis** : `VET` uniquement
**Description** : Ajoute une liste de traitements/médications à une consultation existante. Le vétérinaire doit être dans la clinique où s'est déroulée la consultation.

**Path Variable** : `id` — UUID de la consultation.

**Body :**

```json
{
  "treatments": [
    {
      "medication": "Amoxicilline",
      "dosage": "2 cp",
      "duration": "7 jours",
      "date": "2026-04-14"
    },
    {
      "medication": "Nettoyant auriculaire",
      "dosage": "1 pression",
      "duration": "14 jours",
      "date": "2026-04-14"
    }
  ]
}
```

> Chaque traitement de la liste :
>
> - `medication` : **obligatoire**. Nom du traitement.
> - `date` : **obligatoire**. Format `YYYY-MM-DD`. Ne doit pas être dans le futur.
> - `dosage`, `duration` : **(optionnels)**.

**Réponse 201 :**

```json
{
  "status": 201,
  "message": "Traitements ajoutés avec succès.",
  "data": {
    "consultation_id": "uuid-consultation-xxx",
    "treatments": [
      {
        "id": "uuid-temp-xxx",
        "medication": "Amoxicilline",
        "dosage": "2 cp",
        "duration": "7 jours",
        "date": "2026-04-14"
      }
    ]
  }
}
```
