# API Documentation — Dossiers Médicaux & Actes Médicaux

> **Auth** : Toutes les routes requièrent un `Bearer Token` JWT.
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur** : `{ status, message, data: null }`
> **Format réponse 422** : `{ status, message, errors }`
>
> **Rôles** : `VET` | `SUPERVISOR` | `SELLER` | `CLIENT` | `SUPER_ADMIN`

---

## 📐 Architecture

Le système médical repose sur une architecture modulaire en couches :

```
Appointment (RDV)
  └── MedicalAct (Acte médical : CONSULTATION, VACCINATION, RADIOLOGY, etc.)
        └── MedicalReport (Rapport général : poids, température, notes)
              └── [Rapport spécifique au type d'acte]
                    ├── ConsultationReport
                    ├── VaccinationReport
                    ├── SurgeryReport
                    ├── EmergencyReport
                    ├── FollowUpReport
                    ├── GroomingReport
                    ├── RadiologyReport
                    ├── AnalysisReport
                    └── OtherReport
```

> Les endpoints `/api/v1/consultations` sont un **alias de compatibilité** qui opère sur les `MedicalAct` de type `CONSULTATION`.

---

## 📌 Logique d'Accès

| Rôle | Accès |
|---|---|
| `CLIENT` | Lecture du dossier médical de ses propres animaux uniquement. |
| `VET` | Création et gestion des actes médicaux pour les animaux clients de sa clinique. |
| `SUPERVISOR` | Mêmes droits que `VET` sur la clinique. |
| `SUPER_ADMIN` | Accès complet sans restriction. |

---

## 📋 1. Dossier médical complet d'un animal

**Endpoint** : `GET /api/v1/animals/{id}/medical-records`
**Auth** : Bearer Token requis
**Rôles autorisés** : Tous (avec filtrage d'accès)
**Description** : Retourne le dossier médical complet d'un animal : liste chronologique des rendez-vous démarrés ou terminés (`appointments`), historique de poids, et statistiques.

**Path Variable** : `id` — UUID de l'animal.

**Règles d'accès** :
- `CLIENT` : uniquement ses propres animaux.
- `VET` / `SUPERVISOR` : uniquement si le propriétaire de l'animal est un client actif de la clinique (`status = ACTIVE` dans `subscriptions`).

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Dossier médical récupéré avec succès.",
    "data": {
        "animal": {
            "id": "uuid-animal-xxx",
            "name": "Rex",
            "species": { "id": "uuid", "name": "Chien" },
            "breed": { "id": "uuid", "name": "Labrador Retriever" },
            "custom_species": null,
            "custom_breed": null,
            "birth_date": "2021-01-15",
            "age": "5 ans",
            "sex": "MALE",
            "photo_url": "animals/uuid/photo.jpg",
            "color_signs": "Noir avec taches blanches",
            "microchip": "123456789012345",
            "allergies": "Aucune",
            "chronic_diseases": "Aucune",
            "medical_notes": "Animal calme",
            "current_weight": 28.5,
            "status": "ACTIVE",
            "owner": {
                "id": "uuid-owner-xxx",
                "first_name": "Alice",
                "last_name": "Mbarga",
                "full_name": "Alice Mbarga",
                "photo_url": "users/uuid/photo.jpg"
            }
        },
        "appointments": [
            {
                "id": "uuid-appointment-xxx",
                "date": "2026-04-14T10:30:00.000000Z",
                "motif": "Visite de contrôle et vaccins",
                "type": "CONSULTATION",
                "status": "COMPLETED",
                "duration_minutes": 45,
                "clinic": {
                    "id": "uuid-clinic-xxx",
                    "name": "Clinique du Soleil"
                }
            }
        ],
        "weight_records": [
            {
                "id": "uuid-weight-001",
                "weight": 28.5,
                "date": "2026-04-14"
            }
        ],
        "stats": {
            "total_appointments": 1,
            "last_appointment_at": "2026-04-14T10:30:00.000000Z",
            "current_weight": 28.5
        }
    }
}
```

> ⚠️ **`appointments`** : retourne la liste des rendez-vous ayant le statut `IN_PROGRESS` ou `COMPLETED`. Les détails complets cliniques (actes, rapports, ordonnances) de chaque rendez-vous peuvent être récupérés individuellement via `GET /api/v1/appointments/{id}/summary`.

**Réponse 403 :**

```json
{
    "status": 403,
    "message": "Vous n'êtes pas autorisé à consulter ce dossier médical.",
    "data": null
}
```

**Réponse 404 :**

```json
{
    "status": 404,
    "message": "Animal introuvable.",
    "data": null
}
```

---

## 🩺 2. Créer une consultation directe

**Endpoint** : `POST /api/v1/consultations`
**Auth** : Bearer Token requis
**Rôles autorisés** : `VET`, `SUPERVISOR`
**Description** : Crée une consultation médicale complète. En interne, crée en cascade : un `Appointment` (si `appointment_id` non fourni), un `MedicalAct` de type `CONSULTATION`, un `MedicalReport`, et un `ConsultationReport`. Si `weight` est renseigné, une pesée est aussi créée dans `weight_records`.

**Body :**

```json
{
    "animal_id": "uuid-animal-xxx",
    "appointment_id": null,
    "weight": 28.5,
    "heart_rate": 80,
    "respiratory_rate": 18,
    "temperature": 38.5,
    "mucous_membranes": "Roses, humides",
    "general_state": "Bon état général. Animal légèrement apathique.",
    "owner_complaint": "Mon chien boite de la patte avant gauche depuis 2 jours.",
    "symptoms": "Boiterie, légère douleur à la palpation",
    "suspicion": "Entorse ou fracture",
    "exams": "Radiographie recommandée",
    "diagnosis": "Arthrose légère du genou gauche",
    "evolution": "Amélioration attendue sous 2 semaines avec traitement",
    "notes": "À revoir dans 15 jours"
}
```

| Champ | Type | Requis | Description |
|---|---|---|---|
| `animal_id` | uuid | ✅ | UUID de l'animal concerné |
| `appointment_id` | uuid | ❌ | UUID du RDV lié. Si absent, un RDV est créé automatiquement |
| `weight` | numeric | ❌ | Poids en kg (historisé dans `weight_records`) |
| `heart_rate` | integer | ❌ | Fréquence cardiaque (bpm) |
| `respiratory_rate` | integer | ❌ | Fréquence respiratoire |
| `temperature` | numeric | ❌ | Température en °C |
| `mucous_membranes` | string | ❌ | État des muqueuses |
| `general_state` | string | ❌ | État général de l'animal |
| `owner_complaint` | string | ❌ | Motif de consultation du propriétaire |
| `symptoms` | string | ❌ | Symptômes observés |
| `suspicion` | string | ❌ | Diagnostic suspecté |
| `exams` | string | ❌ | Examens réalisés |
| `diagnosis` | string | ❌ | Diagnostic final |
| `evolution` | string | ❌ | Notes évolutives / suivi |
| `notes` | string | ❌ | Notes cliniques libres |

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Consultation enregistrée avec succès.",
    "data": {
        "id": "uuid-medical-act-xxx",
        "animal_id": "uuid-animal-xxx",
        "clinic_id": "uuid-clinic-xxx",
        "vet": {
            "id": "uuid-vet-xxx",
            "full_name": "Dr. Jean Dupont"
        },
        "weight": "28.50",
        "heart_rate": 80,
        "respiratory_rate": 18,
        "temperature": "38.50",
        "mucous_membranes": "Roses, humides",
        "general_state": "Bon état général.",
        "owner_complaint": "Mon chien boite de la patte avant gauche depuis 2 jours.",
        "symptoms": "Boiterie, légère douleur à la palpation",
        "suspicion": "Entorse ou fracture",
        "exams": "Radiographie recommandée",
        "diagnosis": "Arthrose légère du genou gauche",
        "evolution": "Amélioration attendue sous 2 semaines",
        "notes": "À revoir dans 15 jours",
        "status": "COMPLETED",
        "treatments": [],
        "created_at": "2026-04-14T10:30:00Z",
        "updated_at": "2026-04-14T10:30:00Z"
    }
}
```

> ⚠️ Les champs `weight` et `temperature` sont retournés en **string décimal** (ex: `"28.50"`) car issus d'un type `decimal` PostgreSQL.

**Réponse 403 :**

```json
{
    "status": 403,
    "message": "Seuls les vétérinaires peuvent créer des consultations.",
    "data": null
}
```

---

## 🔍 3. Détail d'une consultation

**Endpoint** : `GET /api/v1/consultations/{id}`
**Auth** : Bearer Token requis
**Rôles autorisés** : Tous (avec filtrage d'accès)
**Description** : Retourne les détails complets d'un acte médical de type `CONSULTATION`. Les données cliniques sont extraites depuis le `ConsultationReport` via les accesseurs du modèle `MedicalAct`.

**Path Variable** : `id` — UUID de l'acte médical (`medical_acts`).

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Consultation récupérée avec succès.",
    "data": {
        "id": "uuid-medical-act-xxx",
        "animal_id": "uuid-animal-xxx",
        "clinic_id": "uuid-clinic-xxx",
        "vet": {
            "id": "uuid-vet-xxx",
            "full_name": "Dr. Jean Dupont"
        },
        "weight": "28.50",
        "heart_rate": 80,
        "respiratory_rate": 18,
        "temperature": "38.50",
        "mucous_membranes": "Roses, humides",
        "general_state": "Bon état général.",
        "owner_complaint": "Mon chien boite de la patte avant gauche depuis 2 jours.",
        "symptoms": "Boiterie, légère douleur à la palpation",
        "suspicion": "Entorse ou fracture",
        "exams": "Radiographie recommandée",
        "diagnosis": "Arthrose légère du genou gauche",
        "evolution": "Amélioration attendue sous 2 semaines",
        "notes": "À revoir dans 15 jours",
        "status": "COMPLETED",
        "treatments": [
            {
                "id": "uuid-prescribed-med-001",
                "medication": "Meloxicam",
                "dosage": "0.1 mg/kg/j",
                "duration": "10 jours",
                "instructions": "Donner au repas",
                "date": "2026-04-14T10:30:00Z"
            }
        ],
        "created_at": "2026-04-14T10:30:00Z",
        "updated_at": "2026-04-14T10:30:00Z"
    }
}
```

> - `animal_id` et `clinic_id` sont des **accesseurs** calculés depuis le `Appointment` lié.
> - Les données cliniques (`diagnosis`, `weight`, etc.) sont extraites depuis `MedicalReport` → `ConsultationReport`.
> - `treatments` correspond aux `PrescribedMedication` liés à cet acte médical.
> - Le champ `date` d'un traitement est le `created_at` de la `PrescribedMedication`.

**Réponse 404 :**

```json
{
    "status": 404,
    "message": "Consultation introuvable.",
    "data": null
}
```

---

## 💊 4. Ajouter des traitements à une consultation

**Endpoint** : `POST /api/v1/consultations/{id}/treatments`
**Auth** : Bearer Token requis
**Rôles autorisés** : `VET`, `SUPERVISOR`
**Description** : Ajoute des médicaments prescrits à un acte médical de type `CONSULTATION`. En interne, crée ou récupère une `Prescription` liée au rendez-vous, puis insère les `PrescribedMedication`.

**Path Variable** : `id` — UUID de l'acte médical (`medical_acts`).

**Body :**

```json
{
    "treatments": [
        {
            "medication": "Meloxicam",
            "dosage": "0.1 mg/kg/j",
            "duration": "10 jours",
            "instructions": "Donner au repas",
            "date": "2026-04-14"
        },
        {
            "medication": "Tramadol",
            "dosage": "2 mg/kg 2x/j",
            "duration": "5 jours",
            "instructions": null,
            "date": "2026-04-14"
        }
    ]
}
```

| Champ | Type | Requis | Description |
|---|---|---|---|
| `treatments` | array | ✅ | Tableau non-vide de médicaments |
| `treatments.*.medication` | string | ✅ | Nom du médicament (stocké dans `medication_name`) |
| `treatments.*.dosage` | string | ❌ | Posologie |
| `treatments.*.duration` | string | ❌ | Durée du traitement |
| `treatments.*.instructions` | string | ❌ | Instructions spéciales (stocké dans `special_instructions`) |
| `treatments.*.date` | date | ❌ | Date (non utilisée à l'insertion, `created_at` est utilisé) |

**Réponse 201 :**

```json
{
    "status": 201,
    "message": "Traitements ajoutés avec succès.",
    "data": {
        "consultation_id": "uuid-medical-act-xxx",
        "treatments": [
            {
                "id": "uuid-prescribed-med-001",
                "medication": "Meloxicam",
                "dosage": "0.1 mg/kg/j",
                "duration": "10 jours",
                "instructions": "Donner au repas",
                "date": "2026-04-14T10:30:00Z"
            }
        ]
    }
}
```

---

## 📝 5. Enregistrer le rapport d'un acte médical (agenda)

**Endpoint** : `POST /api/v1/medical-acts/{id}/report`
**Auth** : Bearer Token requis
**Rôles autorisés** : `VET`, `SUPERVISOR`
**Description** : Enregistre le rapport médical spécialisé d'un acte médical issu de l'agenda. L'acte passe au statut `COMPLETED`. Si tous les actes du RDV sont terminés, le RDV passe aussi à `COMPLETED`. Si `billing_price` est fourni, une ligne de facturation est créée. Si `weight` est fourni, une pesée est historisée.

**Path Variable** : `id` — UUID de l'acte médical (`medical_acts`).

**Types d'actes supportés** : `CONSULTATION` | `VACCINATION` | `SURGERY` | `EMERGENCY` | `FOLLOW_UP` | `GROOMING` | `RADIOLOGY` | `ANALYSIS` | `OTHER`

**Body commun :**

| Champ | Type | Requis | Description |
|---|---|---|---|
| `weight` | numeric | ❌ | Poids de l'animal en kg |
| `temperature` | numeric | ❌ | Température en °C |
| `notes` | string | ❌ | Notes cliniques globales |
| `billing_price` | numeric | ❌ | Montant HT à facturer |
| `billing_tax_rate` | numeric | ❌ | Taux de TVA (défaut : 20.00) |
| `report_data` | object | ✅ | Données spécifiques au type d'acte (voir ci-dessous) |
| `next_vaccination_datetime` | datetime | ❌ (✅ si VACCINATION) | Date/heure du prochain vaccin (ISO 8601) |
| `reminder_hours` | array\<int\> | ❌ (✅ si VACCINATION) | Délais de rappel en heures (ex: `[24, 1]`) |

**`report_data` selon le type d'acte :**

<details>
<summary><strong>CONSULTATION</strong></summary>

```json
{
    "report_data": {
        "heart_rate": 80,
        "respiratory_rate": 18,
        "mucous_membranes": "Roses",
        "general_condition": "Bon état général",
        "chief_complaint": "Boiterie patte avant",
        "observed_symptoms": "Boiterie légère",
        "physical_examination": "Douleur à la palpation",
        "suspected_diagnosis": "Entorse",
        "final_diagnosis": "Arthrose légère",
        "complementary_notes": "À revoir dans 15 jours"
    }
}
```
</details>

<details>
<summary><strong>VACCINATION</strong></summary>

```json
{
    "report_data": {
        "vaccine_name": "Rage",
        "vaccine_lot": "LOT-20260522",
        "vaccine_expiry": "2027-12-01",
        "vaccine_manufacturer": "Merial",
        "injection_site": "Région cervicale droite",
        "dosage": "1 ml",
        "next_due_date": "2027-06-01",
        "reactions": null,
        "pre_vaccination_check": "Animal en bonne santé"
    }
}
```
</details>

<details>
<summary><strong>RADIOLOGY</strong></summary>

```json
{
    "report_data": {
        "exam_type": "Radiographie numérique (DR)",
        "anatomical_region": "Thorax et Abdomen",
        "indication": "Suspicion corps étranger",
        "num_views": 4,
        "projections": "LL et VD",
        "sedation_used": false,
        "contrast_used": false,
        "kv": 75,
        "mas": 12,
        "normal_structures": "...",
        "abnormalities_detected": "...",
        "radiological_diagnosis": "...",
        "certainty_level": "Élevé (85-90%)",
        "image_quality": "Excellente",
        "positioning_quality": "Bon",
        "recommendations": "..."
    }
}
```
</details>

<details>
<summary><strong>GROOMING</strong></summary>

```json
{
    "report_data": {
        "coat_condition": "Pelage emmêlé",
        "skin_condition": "Légères rougeurs",
        "bath_given": true,
        "shampoo_used": "Shampoing hypoallergénique",
        "haircut_style": "Tonte complète motif ourson",
        "nail_trimming": true,
        "anal_glands_expressed": true,
        "behavior": "Coopératif",
        "grooming_frequency_recommendation": "Retour dans 4-5 semaines",
        "home_care_instructions": "Brosser tous les 2 jours",
        "veterinary_consultation_needed": false
    }
}
```
</details>

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Rapport enregistré et acte complété avec succès.",
    "data": {
        "medical_act_id": "uuid-act-xxx",
        "status": "COMPLETED",
        "ended_at": "2026-05-21T21:00:00Z",
        "appointment": {
            "id": "uuid-appointment-xxx",
            "status": "COMPLETED"
        }
    }
}
```

**Réponse 400 — Acte déjà complété :**

```json
{
    "status": 400,
    "message": "Cet acte est déjà complété et verrouillé.",
    "data": null
}
```

---

## 💊 6. Délivrance d'une ordonnance (pharmacie)

**Endpoint** : `POST /api/v1/prescriptions/{id}/dispense`
**Auth** : Bearer Token requis
**Rôles autorisés** : `VET`, `SUPERVISOR`, `SELLER`
**Description** : Valide la délivrance physique des médicaments prescrits. Décrémente le stock clinique et génère une ligne de facturation automatique.

**Path Variable** : `id` — UUID de la prescription (`prescriptions`).

**Body :**

```json
{
    "items": [
        {
            "prescribed_medication_id": "uuid-prescribed-med-1",
            "quantity_dispensed": 2.00,
            "inventory_item_id": "uuid-inventory-item-xxx"
        }
    ]
}
```

| Champ | Type | Requis | Description |
|---|---|---|---|
| `items` | array | ✅ | Liste des médicaments à délivrer |
| `items.*.prescribed_medication_id` | uuid | ✅ | ID de la ligne `prescribed_medications` |
| `items.*.quantity_dispensed` | numeric | ✅ | Quantité physique délivrée |
| `items.*.inventory_item_id` | uuid | ❌ | ID du stock (recherche automatique par nom sinon) |

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Délivrance de l'ordonnance enregistrée avec succès.",
    "data": {
        "prescription_id": "uuid-prescription-xxx",
        "delivered": true,
        "medications": [
            {
                "id": "uuid-prescribed-med-1",
                "medication_name": "Amoxicilline"
            }
        ]
    }
}
```

---

## 📁 7. Ajouter une pièce jointe médicale

**Endpoint** : `POST /api/v1/medical-reports/{id}/attachments`
**Auth** : Bearer Token requis
**Rôles autorisés** : `VET`, `SUPERVISOR`
**Description** : Attache un fichier (image, PDF, etc.) à un rapport médical.

**Path Variable** : `id` — UUID du rapport médical (`medical_reports`).

**Body (multipart/form-data) :**

| Champ | Type | Requis | Description |
|---|---|---|---|
| `file` | file | ✅ | Fichier à uploader |
| `category` | string | ❌ | Catégorie (ex: `RADIO`, `ANALYSIS`, `OTHER`) |
| `description` | string | ❌ | Description libre |

---

## 🗑️ 8. Supprimer un acte médical

**Endpoint** : `DELETE /api/v1/medical-acts/{id}`
**Auth** : Bearer Token requis
**Rôles autorisés** : `VET`, `SUPERVISOR`
**Description** : Supprime un acte médical et toutes ses données associées en cascade.

**Path Variable** : `id` — UUID de l'acte médical.

**Réponse 200 :**

```json
{
    "status": 200,
    "message": "Acte médical supprimé avec succès.",
    "data": null
}
```

---

## 📊 Résumé des routes

| Méthode | Endpoint | Rôles | Description |
|---|---|---|---|
| `GET` | `/api/v1/animals/{id}/medical-records` | Tous | Dossier médical complet d'un animal (consultations uniquement) |
| `GET` | `/api/v1/appointments/{id}/summary` | Tous | **Résumé complet d'une visite : tous les actes, rapports, ordonnances** |
| `POST` | `/api/v1/consultations` | VET, SUPERVISOR | Créer une consultation directe |
| `GET` | `/api/v1/consultations/{id}` | Tous | Détail d'une consultation |
| `POST` | `/api/v1/consultations/{id}/treatments` | VET, SUPERVISOR | Ajouter des traitements |
| `POST` | `/api/v1/medical-acts/{id}/report` | VET, SUPERVISOR | Enregistrer le rapport d'un acte (agenda) |
| `DELETE` | `/api/v1/medical-acts/{id}` | VET, SUPERVISOR | Supprimer un acte médical |
| `POST` | `/api/v1/medical-reports/{id}/attachments` | VET, SUPERVISOR | Attacher un fichier à un rapport |
| `DELETE` | `/api/v1/medical-attachments/{id}` | VET, SUPERVISOR | Supprimer une pièce jointe |
| `POST` | `/api/v1/prescriptions/{id}/dispense` | VET, SUPERVISOR, SELLER | Délivrance d'une ordonnance |

---

## 🏥 9. Résumé complet d'une visite médicale (actes + rapports + ordonnances)

**Endpoint** : `GET /api/v1/appointments/{id}/summary`
**Auth** : Bearer Token requis
**Rôles autorisés** : Tous (avec filtrage d'accès)
**Description** : Retourne le résumé consolidé et complet d'une visite médicale (rendez-vous). C'est **l'endpoint le plus complet du système médical** : il retourne en une seule requête le rendez-vous, tous les actes médicaux réalisés avec leurs rapports spécialisés, les pièces jointes, et toutes les ordonnances avec les médicaments prescrits.

**Path Variable** : `id` — UUID du rendez-vous (`appointments`).

**Contrainte** : Le rendez-vous doit avoir été **démarré** (`status` ≠ `PENDING` et ≠ `CONFIRMED`). Sinon, retourne une erreur 400.

**Règles d'accès** :
- `CLIENT` : uniquement les rendez-vous de ses propres animaux.
- `VET` / `SUPERVISOR` : uniquement les rendez-vous de la clinique.

---

**Réponse 200 — Exemple complet avec 3 actes (CONSULTATION + VACCINATION + RADIOLOGY) :**

```json
{
    "status": 200,
    "message": "Résumé du rendez-vous récupéré avec succès.",
    "data": {
        "appointment": {
            "id": "019dbb66-4a9d-7052-905a-89490ba0f461",
            "animal": {
                "id": "019dbb55-1234-7000-aaaa-bbbbccccdddd",
                "name": "Rex",
                "species": "Chien",
                "breed": "Labrador Retriever",
                "photo_url": "https://cdn.vetcompagnon.com/animals/rex.jpg"
            },
            "client": {
                "id": "019daa11-0000-7000-aaaa-000000000001",
                "full_name": "Alice Mbarga",
                "photo_url": "https://cdn.vetcompagnon.com/users/alice.jpg",
                "phone": "+237 6XX XXX XXX"
            },
            "clinic": {
                "id": "019daa22-0000-7000-bbbb-000000000001",
                "name": "Clinique Vétérinaire du Soleil"
            },
            "date": "2026-06-08T09:00:00.000000Z",
            "motif": "Visite annuelle complète : bilan de santé + vaccin rage + radio thorax",
            "type": "CONSULTATION",
            "status": "COMPLETED",
            "signalement": null,
            "cancel_reason": null,
            "created_at": "2026-06-01T14:30:00.000000Z"
        },
        "medical_acts": [
            {
                "id": "019dcc01-0000-7000-aaaa-000000000001",
                "act_type": "CONSULTATION",
                "sequence_order": 1,
                "status": "COMPLETED",
                "billing_price": "45.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T09:05:00.000000Z",
                "ended_at": "2026-06-08T09:35:00.000000Z",
                "performed_by": {
                    "id": "019daa33-0000-7000-cccc-000000000001",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "019ddd01-0000-7000-aaaa-000000000001",
                    "weight": "28.50",
                    "temperature": "38.60",
                    "notes": "Animal en bon état général. Légère sensibilité à la palpation abdominale à surveiller.",
                    "validated_at": "2026-06-08T09:35:00.000000Z",
                    "validated_by": {
                        "id": "019daa33-0000-7000-cccc-000000000001",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "id": "019dee01-0000-7000-aaaa-000000000001",
                        "heart_rate": 80,
                        "respiratory_rate": 18,
                        "mucous_membranes": "Roses, humides, TRC < 2s",
                        "general_condition": "Alerte, réactif, bon état de chair. Légèrement apathique.",
                        "chief_complaint": "Boiterie intermittente de la patte avant gauche depuis 3 jours.",
                        "observed_symptoms": "Boiterie légère au trot, léger gonflement du carpe gauche.",
                        "physical_examination": "Douleur modérée à la palpation du carpe gauche. Amplitude articulaire conservée. Pas d'atrophie musculaire.",
                        "suspected_diagnosis": "Entorse du carpe ou début d'arthrose.",
                        "final_diagnosis": "Arthrose débutante du carpe gauche, stade I.",
                        "complementary_notes": "Radiographie du carpe recommandée. Repos relatif pendant 2 semaines. Réévaluation à 1 mois.",
                        "created_at": "2026-06-08T09:35:00.000000Z",
                        "updated_at": "2026-06-08T09:35:00.000000Z"
                    },
                    "attachments": []
                }
            },
            {
                "id": "019dcc02-0000-7000-aaaa-000000000002",
                "act_type": "VACCINATION",
                "sequence_order": 2,
                "status": "COMPLETED",
                "billing_price": "30.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T09:36:00.000000Z",
                "ended_at": "2026-06-08T09:45:00.000000Z",
                "performed_by": {
                    "id": "019daa33-0000-7000-cccc-000000000001",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "019ddd02-0000-7000-aaaa-000000000002",
                    "weight": null,
                    "temperature": null,
                    "notes": "Vaccin administré sans réaction immédiate. Surveiller pendant 30 min post-injection.",
                    "validated_at": "2026-06-08T09:45:00.000000Z",
                    "validated_by": {
                        "id": "019daa33-0000-7000-cccc-000000000001",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "id": "019dee02-0000-7000-aaaa-000000000002",
                        "vaccine_name": "Nobivac Rabies",
                        "vaccine_lot": "LOT-20260301-R",
                        "vaccine_expiry": "2027-08-15",
                        "vaccine_manufacturer": "MSD Animal Health",
                        "injection_site": "Région cervicale droite, sous-cutané",
                        "dosage": "1 ml",
                        "next_due_date": "2027-06-08",
                        "reactions": null,
                        "pre_vaccination_check": "Animal en bonne santé, pas de fièvre, muqueuses normales. Statut vaccinal vérifié.",
                        "created_at": "2026-06-08T09:45:00.000000Z",
                        "updated_at": "2026-06-08T09:45:00.000000Z"
                    },
                    "attachments": [
                        {
                            "id": "019dff01-0000-7000-aaaa-000000000001",
                            "file_name": "certificat_vaccination_rage_rex_2026.pdf",
                            "file_path": "https://cdn.vetcompagnon.com/medical/019ddd02/certificat_rage.pdf",
                            "file_type": "PDF",
                            "file_size_kb": 145,
                            "uploaded_by": "Dr. Jean Dupont"
                        }
                    ]
                }
            },
            {
                "id": "019dcc03-0000-7000-aaaa-000000000003",
                "act_type": "RADIOLOGY",
                "sequence_order": 3,
                "status": "COMPLETED",
                "billing_price": "65.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T09:50:00.000000Z",
                "ended_at": "2026-06-08T10:20:00.000000Z",
                "performed_by": {
                    "id": "019daa44-0000-7000-dddd-000000000001",
                    "full_name": "Dr. Marie Fotso"
                },
                "medical_report": {
                    "id": "019ddd03-0000-7000-aaaa-000000000003",
                    "weight": null,
                    "temperature": null,
                    "notes": "Radiographie réalisée en deux temps. Légère sédation nécessaire pour la vue VD.",
                    "validated_at": "2026-06-08T10:20:00.000000Z",
                    "validated_by": {
                        "id": "019daa44-0000-7000-dddd-000000000001",
                        "full_name": "Dr. Marie Fotso"
                    },
                    "details": {
                        "id": "019dee03-0000-7000-aaaa-000000000003",
                        "exam_type": "Radiographie numérique (DR)",
                        "anatomical_region": "Carpe gauche — vues face et profil",
                        "indication": "Boiterie antérieure gauche. Suspicion d'arthrose ou de fracture occulte du carpe.",
                        "clinical_context": "Chien de 5 ans, Labrador, 28.5 kg. Boiterie intermittente depuis 3 jours. Pas d'antécédent traumatique connu.",
                        "num_views": 2,
                        "projections": "ML (Médio-Latérale) et DPa (Dorso-Palmaire)",
                        "sedation_used": true,
                        "sedation_protocol": "Médetomidine 10 µg/kg IM. Réveil spontané en 20 min.",
                        "contrast_used": false,
                        "contrast_type": null,
                        "contrast_volume": null,
                        "kv": 55,
                        "mas": 8,
                        "exposure_time": "0.02",
                        "normal_structures": "Structures osseuses des os du carpe (radius, ulna, os du carpe proximal et distal) bien individualisées. Pas de fracture franche visible. Tissus mous environnants sans calcification ectopique.",
                        "abnormalities_detected": "Léger remodelage des surfaces articulaires radio-carpienne et inter-carpienne, avec irrégularité des contours osseux et début d'ostéophytose périarticulaire sur la face dorsale du radius distal. Légère augmentation de la densité des tissus mous péri-articulaires compatible avec un épanchement articulaire discret.",
                        "measurements": "Espace articulaire radio-carpien mesuré à 1.8 mm (référence normale : 2.5 mm). Ostéophyte dorsal du radius distal : 2.1 mm de hauteur.",
                        "radiological_diagnosis": "Arthrose radio-carpienne débutante stade I-II (classification OFA). Épanchement articulaire discret. Absence de fracture ou de lésion lytique.",
                        "differential_diagnoses": "1. Arthrose primaire idiopathique (le plus probable). 2. Arthrite septique débutante (moins probable, pas de lyse osseuse). 3. Ostéochondrose dissécante (OCD) — à écarter par arthroscopie si évolution défavorable.",
                        "certainty_level": "Élevé (90%). Le tableau radiologique est typique d'une arthrose débutante.",
                        "image_quality": "Excellente. Contraste et densité optimaux.",
                        "positioning_quality": "Bon. Légère rotation sur la vue DPa compensée par l'interprétation clinique.",
                        "limitations": "Légère rotation sur la vue DPa. Sédation légère utilisée pour limiter le mouvement.",
                        "report_date": "2026-06-08",
                        "recommendations": "1. Traitement médical : Méloxicam 0.1 mg/kg/j pendant 14 jours + Chondroprotecteurs (Cosequin DS) en cure de 3 mois. 2. Repos relatif : Éviter les sauts et efforts intenses. Marches en laisse uniquement. 3. Réévaluation radiologique dans 6 mois pour suivi de l'évolution. 4. Physiothérapie envisageable si aggravation.",
                        "created_at": "2026-06-08T10:20:00.000000Z",
                        "updated_at": "2026-06-08T10:20:00.000000Z"
                    },
                    "attachments": [
                        {
                            "id": "019dff02-0000-7000-aaaa-000000000002",
                            "file_name": "radio_carpe_gauche_ML_rex_2026.jpg",
                            "file_path": "https://cdn.vetcompagnon.com/medical/019ddd03/radio_carpe_ML.jpg",
                            "file_type": "IMAGE",
                            "file_size_kb": 2340,
                            "uploaded_by": "Dr. Marie Fotso"
                        },
                        {
                            "id": "019dff03-0000-7000-aaaa-000000000003",
                            "file_name": "radio_carpe_gauche_DPa_rex_2026.jpg",
                            "file_path": "https://cdn.vetcompagnon.com/medical/019ddd03/radio_carpe_DPa.jpg",
                            "file_type": "IMAGE",
                            "file_size_kb": 2185,
                            "uploaded_by": "Dr. Marie Fotso"
                        },
                        {
                            "id": "019dff04-0000-7000-aaaa-000000000004",
                            "file_name": "rapport_radiologie_rex_20260608.pdf",
                            "file_path": "https://cdn.vetcompagnon.com/medical/019ddd03/rapport_radio.pdf",
                            "file_type": "PDF",
                            "file_size_kb": 320,
                            "uploaded_by": "Dr. Marie Fotso"
                        }
                    ]
                }
            },
            {
                "id": "019dcc04-0000-7000-aaaa-000000000004",
                "act_type": "SURGERY",
                "sequence_order": 4,
                "status": "COMPLETED",
                "billing_price": "250.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T11:00:00.000000Z",
                "ended_at": "2026-06-08T12:30:00.000000Z",
                "performed_by": {
                    "id": "019daa33-0000-7000-cccc-000000000001",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "019ddd04-0000-7000-aaaa-000000000004",
                    "weight": "28.50",
                    "temperature": "38.40",
                    "notes": "Chirurgie réalisée sans complication majeure. Réveil calme et progressif.",
                    "validated_at": "2026-06-08T12:30:00.000000Z",
                    "validated_by": {
                        "id": "019daa33-0000-7000-cccc-000000000001",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "id": "019dee04-0000-7000-aaaa-000000000004",
                        "surgery_type": "Arthroscopie exploratrice du carpe gauche",
                        "indication": "Arthrose carpe stade I-II confirmée à la radiographie. Douleur résistante au traitement médical.",
                        "is_emergency": false,
                        "pre_op_heart_rate": 78,
                        "pre_op_respiratory_rate": 16,
                        "pre_op_temperature": "38.40",
                        "asa_classification": "ASA II",
                        "fasting_respected": true,
                        "premedication": "Médetomidine 10 µg/kg + Butorphanol 0.2 mg/kg IM, 20 min avant induction.",
                        "induction": "Propofol 4 mg/kg IV titré jusqu'à effet.",
                        "maintenance": "Isoflurane 1.5-2% en circuit fermé. O2 100% débit 1L/min.",
                        "analgesia_protocol": "Morphine 0.2 mg/kg IV peropératoire. Meloxicam 0.2 mg/kg IV dose de charge.",
                        "surgery_started_at": "2026-06-08T11:15:00.000000Z",
                        "surgery_ended_at": "2026-06-08T12:10:00.000000Z",
                        "anesthesia_duration": 75,
                        "surgical_report": "Arthroscopie réalisée par 2 portails (dorso-médial et dorso-latéral). Visualisation directe de la surface articulaire radio-carpienne. Lésions cartilagineuses de grade II (fissures superficielles) sur la facette médiale du radius. Débridement arthroscopique effectué. Lavage articulaire au NaCl 0.9%.",
                        "complications": "Légère hémorragie intrarticulaire contrôlée par lavage. Pas de complication anesthésique.",
                        "suture_type": "Suture cutanée au Monocryl 3/0 surjet intradermique.",
                        "implants": null,
                        "surgeon": {
                            "id": "019daa33-0000-7000-cccc-000000000001",
                            "full_name": "Dr. Jean Dupont"
                        },
                        "assistant": {
                            "id": "019daa55-0000-7000-eeee-000000000001",
                            "full_name": "Tech. Sophie Biya"
                        },
                        "anesthetist": {
                            "id": "019daa44-0000-7000-dddd-000000000001",
                            "full_name": "Dr. Marie Fotso"
                        },
                        "wake_quality": "Réveil calme, extubation sans incident. Animal conscient et orienté à 15 min post-chirurgie.",
                        "wake_duration": 20,
                        "post_op_complications": "Aucune complication post-opératoire immédiate.",
                        "post_op_prescriptions": "Meloxicam 0.1 mg/kg/j PO 10 jours. Amoxicilline-acide clavulanique 12.5 mg/kg 2x/j PO 7 jours.",
                        "follow_up_instructions": "Repos strict 10 jours. Pansement à changer tous les 2 jours. Retrait des sutures à J10.",
                        "suture_removal_date": "2026-06-18",
                        "created_at": "2026-06-08T12:30:00.000000Z",
                        "updated_at": "2026-06-08T12:30:00.000000Z"
                    },
                    "attachments": []
                }
            },
            {
                "id": "019dcc05-0000-7000-aaaa-000000000005",
                "act_type": "EMERGENCY",
                "sequence_order": 5,
                "status": "COMPLETED",
                "billing_price": "80.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T14:00:00.000000Z",
                "ended_at": "2026-06-08T15:00:00.000000Z",
                "performed_by": {
                    "id": "019daa33-0000-7000-cccc-000000000001",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "019ddd05-0000-7000-aaaa-000000000005",
                    "weight": "28.50",
                    "temperature": "39.10",
                    "notes": "Prise en charge urgente suite à détresse respiratoire post-opératoire légère. Stabilisation rapide.",
                    "validated_at": "2026-06-08T15:00:00.000000Z",
                    "validated_by": {
                        "id": "019daa33-0000-7000-cccc-000000000001",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "id": "019dee05-0000-7000-aaaa-000000000005",
                        "arrival_time": "2026-06-08T14:00:00.000000Z",
                        "arrival_mode": "Interne (post-opératoire)",
                        "chief_complaint": "Détresse respiratoire légère à la sortie d'anesthésie. Toux productive.",
                        "triage_level": "URGENT",
                        "consciousness_level": "Conscient, légèrement confus (post-anesthésique)",
                        "circumstances": "Survenue 30 min après réveil anesthésique. Probablement liée à une irritation trachéale post-intubation.",
                        "time_since_incident": "30 minutes",
                        "evolution_before_arrival": "Aggravation progressive sur 15 min avec augmentation fréquence respiratoire.",
                        "heart_rate": 115,
                        "respiratory_rate": 38,
                        "trc_seconds": "1.5",
                        "mucous_color": "Légèrement cyanosées puis rosées après O2",
                        "blood_pressure": "130/85 mmHg",
                        "spo2": 94,
                        "glycemia": "5.20",
                        "cardiovascular_exam": "Tachycardie sinusale. Pas de souffle audible. Pouls fémoral fort et régulier.",
                        "respiratory_exam": "Crépitements fins en bases pulmonaires bilatérales. Légère dyspnée inspiratoire.",
                        "neurological_exam": "Légère somnolence résiduelle anesthésique. Réflexes normaux.",
                        "abdominal_exam": "Abdomen souple, pas de douleur à la palpation.",
                        "visible_trauma": "Pansement chirurgical propre sur le carpe gauche, sans saignement.",
                        "emergency_procedures": "O2 à débit élevé masque 5L/min pendant 20 min. Réévaluation toutes les 5 min.",
                        "emergency_exams": "SpO2 continu. Auscultation toutes les 5 min. Radio thoracique de contrôle non réalisée (amélioration rapide).",
                        "emergency_treatment": "O2 haut débit. Butorphanol 0.1 mg/kg IV pour soulagement de la détresse. Surveillance renforcée.",
                        "stabilization_diagnosis": "Irritation trachéale post-intubation avec bronchospasme léger. Résolution rapide sous O2.",
                        "initial_prognosis": "Favorable",
                        "response_to_treatment": "Excellent. Normalisation SpO2 à 99% en 20 min. Fréquence respiratoire revenue à 22/min.",
                        "outcome": "STABILIZED",
                        "outcome_notes": "Animal stabilisé et maintenu en hospitalisation 4h pour surveillance. Sortie autorisée le soir même.",
                        "created_at": "2026-06-08T15:00:00.000000Z",
                        "updated_at": "2026-06-08T15:00:00.000000Z"
                    },
                    "attachments": []
                }
            },
            {
                "id": "019dcc06-0000-7000-aaaa-000000000006",
                "act_type": "FOLLOW_UP",
                "sequence_order": 6,
                "status": "COMPLETED",
                "billing_price": "25.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-18T10:00:00.000000Z",
                "ended_at": "2026-06-18T10:20:00.000000Z",
                "performed_by": {
                    "id": "019daa33-0000-7000-cccc-000000000001",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "019ddd06-0000-7000-aaaa-000000000006",
                    "weight": "28.30",
                    "temperature": "38.50",
                    "notes": "Contrôle J10 post-arthroscopie. Évolution favorable.",
                    "validated_at": "2026-06-18T10:20:00.000000Z",
                    "validated_by": {
                        "id": "019daa33-0000-7000-cccc-000000000001",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "id": "019dee06-0000-7000-aaaa-000000000006",
                        "follow_up_reason": "Contrôle post-opératoire J10. Retrait des sutures et évaluation de la cicatrisation.",
                        "days_since_initial": 10,
                        "evolution_description": "Bonne évolution clinique. L'animal a retrouvé un appui partiel sur le membre gauche dès J5.",
                        "current_symptoms": "Légère boiterie résiduelle en début de déplacement, disparaissant après quelques pas (warm-up effect).",
                        "treatment_compliance": true,
                        "treatment_difficulties": "Propriétaire signale difficulté à administrer le Meloxicam oral. Passage en comprimés aromatisés suggéré.",
                        "examination_findings": "Cicatrice propre, sans écoulement ni érythème. Sutures intactes. Légère chaleur périarticulaire résiduelle. ROM (amplitude articulaire) améliorée par rapport à J0.",
                        "wound_healing": "Excellente cicatrisation primaire. Pas de désunion.",
                        "clinical_status": "En amélioration",
                        "healing_percentage": 75,
                        "treatment_adjustment": "Arrêt de l'antibiotique (fin J7). Poursuite Meloxicam 5 jours supplémentaires. Introduction de la physiothérapie légère (mouvements passifs 2x/j).",
                        "next_follow_up_date": "2026-07-08",
                        "created_at": "2026-06-18T10:20:00.000000Z",
                        "updated_at": "2026-06-18T10:20:00.000000Z"
                    },
                    "attachments": []
                }
            },
            {
                "id": "019dcc07-0000-7000-aaaa-000000000007",
                "act_type": "GROOMING",
                "sequence_order": 7,
                "status": "COMPLETED",
                "billing_price": "35.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T16:00:00.000000Z",
                "ended_at": "2026-06-08T17:00:00.000000Z",
                "performed_by": {
                    "id": "019daa55-0000-7000-eeee-000000000001",
                    "full_name": "Tech. Sophie Biya"
                },
                "medical_report": {
                    "id": "019ddd07-0000-7000-aaaa-000000000007",
                    "weight": null,
                    "temperature": null,
                    "notes": "Toilettage complet réalisé pendant l'hospitalisation. Animal propre pour le retour à domicile.",
                    "validated_at": "2026-06-08T17:00:00.000000Z",
                    "validated_by": {
                        "id": "019daa55-0000-7000-eeee-000000000001",
                        "full_name": "Tech. Sophie Biya"
                    },
                    "details": {
                        "id": "019dee07-0000-7000-aaaa-000000000007",
                        "coat_condition": "Pelage légèrement emmêlé en zone inguinale et axillaire. Quelques nœuds dérrière les oreilles.",
                        "skin_condition": "Peau saine. Pas de lésion cutanée notable hormis la zone chirurgicale (protégée).",
                        "parasites_found": "Aucun parasite visible. Pas de déjections de puces détectées.",
                        "bath_given": true,
                        "shampoo_used": "Shampoing antiseptique à la chlorhexidine 2% (adapté au contexte post-chirurgical). Zone carpe protégée.",
                        "haircut_style": "Brossage et démêlage uniquement. Pas de tonte (post-chirurgical).",
                        "nail_trimming": true,
                        "anal_glands_expressed": false,
                        "ear_cleaning_done": true,
                        "ear_cleaning_notes": "Conduits auditifs propres. Nettoyage de routine avec lotion auriculaire douce.",
                        "other_services": "Application d'un spray anti-nœuds sur les zones sensibles.",
                        "antiparasite_product": null,
                        "other_products": "Spray démêlant sans rinçage, baume hydratant pour les coussinets.",
                        "skin_lesions": null,
                        "ear_issues": null,
                        "dental_issues": "Légère accumulation de tartre sur les prémolaires. Brossage effectué.",
                        "lumps_detected": null,
                        "other_abnormalities": null,
                        "behavior": "Très coopératif. Calme et docile pendant toute la séance, facilité par la sédation résiduelle légère.",
                        "sedation_needed": false,
                        "grooming_frequency_recommendation": "Toilettage recommandé dans 6 à 8 semaines, après cicatrisation complète. Brossage quotidien à la maison.",
                        "home_care_instructions": "Brosser le pelage 3 fois par semaine. Éviter de mouiller la zone chirurgicale pendant 10 jours.",
                        "veterinary_consultation_needed": false,
                        "consultation_reason": null,
                        "created_at": "2026-06-08T17:00:00.000000Z",
                        "updated_at": "2026-06-08T17:00:00.000000Z"
                    },
                    "attachments": []
                }
            },
            {
                "id": "019dcc08-0000-7000-aaaa-000000000008",
                "act_type": "ANALYSIS",
                "sequence_order": 8,
                "status": "COMPLETED",
                "billing_price": "55.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T08:30:00.000000Z",
                "ended_at": "2026-06-08T08:50:00.000000Z",
                "performed_by": {
                    "id": "019daa33-0000-7000-cccc-000000000001",
                    "full_name": "Dr. Jean Dupont"
                },
                "medical_report": {
                    "id": "019ddd08-0000-7000-aaaa-000000000008",
                    "weight": null,
                    "temperature": null,
                    "notes": "Bilan préopératoire complet réalisé à jeun le matin de l'intervention.",
                    "validated_at": "2026-06-08T08:50:00.000000Z",
                    "validated_by": {
                        "id": "019daa33-0000-7000-cccc-000000000001",
                        "full_name": "Dr. Jean Dupont"
                    },
                    "details": {
                        "id": "019dee08-0000-7000-aaaa-000000000008",
                        "analysis_type": "Bilan biochimique et hématologique préopératoire",
                        "indication": "Bilan préopératoire obligatoire avant anesthésie générale. Évaluation de la fonction hépatique et rénale.",
                        "clinical_context": "Chien de 5 ans, ASA II. Chirurgie arthroscopique programmée. Pas d'antécédents médicaux majeurs.",
                        "sample_type": "Sang total + Sérum",
                        "sample_site": "Veine céphalique droite",
                        "sampling_method": "Ponction veineuse à l'aiguille 21G",
                        "sampling_time": "2026-06-08T08:30:00.000000Z",
                        "sample_volume": "5 ml total (3 ml tube EDTA + 2 ml tube sec)",
                        "tube_type": "EDTA (NFS) + Tube sec hépariné (biochimie)",
                        "laboratory_name": "Laboratoire VetLab Interne",
                        "laboratory_number": "VETLAB-20260608-0089",
                        "sent_at": "2026-06-08T08:45:00.000000Z",
                        "received_at": "2026-06-08T08:55:00.000000Z",
                        "fasting": true,
                        "concurrent_treatment": "Aucun traitement en cours au moment du prélèvement.",
                        "results": {
                            "hematology": {
                                "globules_rouges": { "value": 6.8, "unit": "T/L", "ref": "5.5-8.5", "status": "normal" },
                                "hemoglobine": { "value": 15.2, "unit": "g/dL", "ref": "12-18", "status": "normal" },
                                "hematocrite": { "value": 46, "unit": "%", "ref": "37-55", "status": "normal" },
                                "leucocytes": { "value": 9.8, "unit": "G/L", "ref": "6-17", "status": "normal" },
                                "plaquettes": { "value": 285, "unit": "G/L", "ref": "200-500", "status": "normal" }
                            },
                            "biochemistry": {
                                "alat": { "value": 52, "unit": "UI/L", "ref": "10-100", "status": "normal" },
                                "asat": { "value": 38, "unit": "UI/L", "ref": "10-60", "status": "normal" },
                                "creatinine": { "value": 88, "unit": "µmol/L", "ref": "44-159", "status": "normal" },
                                "uree": { "value": 5.2, "unit": "mmol/L", "ref": "2.5-9.6", "status": "normal" },
                                "proteines_totales": { "value": 68, "unit": "g/L", "ref": "54-77", "status": "normal" },
                                "albumine": { "value": 31, "unit": "g/L", "ref": "25-40", "status": "normal" },
                                "glucose": { "value": 5.1, "unit": "mmol/L", "ref": "3.9-6.1", "status": "normal" }
                            }
                        },
                        "abnormal_values": null,
                        "biological_conclusion": "Bilan préopératoire dans les limites de la normale. Pas de contre-indication biologique à l'anesthésie générale.",
                        "clinical_correlation": "Résultats concordants avec l'examen clinique. L'animal est un bon candidat chirurgical.",
                        "recommendations": "Feu vert pour l'anesthésie générale. Aucune précaution particulière additionnelle requise.",
                        "created_at": "2026-06-08T08:55:00.000000Z",
                        "updated_at": "2026-06-08T08:55:00.000000Z"
                    },
                    "attachments": [
                        {
                            "id": "019dff05-0000-7000-aaaa-000000000005",
                            "file_name": "bilan_preop_rex_20260608.pdf",
                            "file_path": "https://cdn.vetcompagnon.com/medical/019ddd08/bilan_preop.pdf",
                            "file_type": "PDF",
                            "file_size_kb": 210,
                            "uploaded_by": "Dr. Jean Dupont"
                        }
                    ]
                }
            },
            {
                "id": "019dcc09-0000-7000-aaaa-000000000009",
                "act_type": "OTHER",
                "sequence_order": 9,
                "status": "COMPLETED",
                "billing_price": "15.00",
                "billing_tax_rate": "20.00",
                "started_at": "2026-06-08T17:10:00.000000Z",
                "ended_at": "2026-06-08T17:25:00.000000Z",
                "performed_by": {
                    "id": "019daa55-0000-7000-eeee-000000000001",
                    "full_name": "Tech. Sophie Biya"
                },
                "medical_report": {
                    "id": "019ddd09-0000-7000-aaaa-000000000009",
                    "weight": null,
                    "temperature": null,
                    "notes": "Pose d'une minerve de protection et du collerette pour éviter le léchage de la plaie.",
                    "validated_at": "2026-06-08T17:25:00.000000Z",
                    "validated_by": {
                        "id": "019daa55-0000-7000-eeee-000000000001",
                        "full_name": "Tech. Sophie Biya"
                    },
                    "details": {
                        "id": "019dee09-0000-7000-aaaa-000000000009",
                        "custom_type": "Soins infirmiers post-opératoires",
                        "reason": "Prévention du léchage de la plaie chirurgicale et pose de matériel de protection avant retour à domicile.",
                        "procedures_performed": "Pose d'une collerette Elizabethaine taille L. Vérification et renforcement du pansement chirurgical. Éducation du propriétaire sur les soins à domicile.",
                        "observations": "Animal tolérant la collerette après adaptation de 5 minutes. Propriétaire formé au changement de pansement.",
                        "additional_data": {
                            "materiel_utilise": ["Collerette Elizabethaine taille L", "Bandes Vetrap", "Compresses stériles 10x10", "Antiseptique Chlorhexidine 0.5%"],
                            "instructions_domicile": {
                                "pansement": "Changer tous les 2 jours ou si mouillé/souillé",
                                "collerette": "Garder en permanence, y compris pendant les repas",
                                "surveillance": "Vérifier la chaleur, rougeur ou écoulement de la plaie quotidiennement",
                                "retour_urgence": "Retourner immédiatement si écoulement purulent, fièvre > 39.5°C ou boiterie soudainement aggravée"
                            }
                        },
                        "created_at": "2026-06-08T17:25:00.000000Z",
                        "updated_at": "2026-06-08T17:25:00.000000Z"
                    },
                    "attachments": []
                }
            }
        ],
        "prescriptions": [
            {
                "id": "019dbb99-0000-7000-aaaa-000000000001",
                "prescription_number": "ORD-20260608-0042",
                "issued_at": "2026-06-08T10:25:00.000000Z",
                "duration_days": null,
                "delivered": false,
                "issued_by": "Dr. Jean Dupont",
                "medications": [
                    {
                        "id": "019dbbcc-0000-7000-aaaa-000000000001",
                        "medication_name": "Meloxicam 1.5 mg/ml solution orale",
                        "dosage": "0.1 mg/kg/j — soit 1.9 ml/j pour 28.5 kg",
                        "frequency": "1x/jour",
                        "route": "Per os (oral)",
                        "duration": "14 jours",
                        "special_instructions": "Donner au moment du repas pour limiter les effets gastro-intestinaux. Surveiller l'appétit et les selles."
                    },
                    {
                        "id": "019dbbcc-0000-7000-aaaa-000000000002",
                        "medication_name": "Cosequin DS (Chondroprotecteur)",
                        "dosage": "2 comprimés/j les 4 premières semaines, puis 1 comprimé/j en entretien",
                        "frequency": "1-2x/jour selon la phase",
                        "route": "Per os (oral)",
                        "duration": "3 mois (cure initiale)",
                        "special_instructions": "Peut être donné avec la nourriture. Renouveler la cure si amélioration constatée. Pas d'effets secondaires connus."
                    },
                    {
                        "id": "019dbbcc-0000-7000-aaaa-000000000003",
                        "medication_name": "Nobivac Rabies (rappel prescrit)",
                        "dosage": "1 ml",
                        "frequency": "Dose unique annuelle",
                        "route": "Sous-cutané",
                        "duration": "Annuel",
                        "special_instructions": "Prochain rappel : 08/06/2027. Un rappel automatique sera envoyé 30 jours avant."
                    }
                ]
            }
        ]
    }
}
```

---

**Réponse 400 — Rendez-vous non démarré :**

```json
{
    "status": 400,
    "message": "Ce rendez-vous n'a pas encore été démarré.",
    "data": null
}
```

**Réponse 403 — Accès non autorisé :**

```json
{
    "status": 403,
    "message": "Vous n'êtes pas autorisé à consulter ce rendez-vous.",
    "data": null
}
```

**Réponse 404 — Rendez-vous introuvable :**

```json
{
    "status": 404,
    "message": "Rendez-vous introuvable.",
    "data": null
}
```

---

### 📐 Structure détaillée de la réponse

| Champ | Type | Description |
|---|---|---|
| `appointment` | object | Informations du rendez-vous (animal, client, clinique, date, motif, statut) |
| `appointment.animal` | object | Animal concerné (nom, espèce, race, photo) |
| `appointment.client` | object | Propriétaire (nom complet, téléphone, photo) |
| `appointment.clinic` | object | Clinique (id, nom) |
| `appointment.signalement` | object\|null | Signalement à l'origine du RDV si applicable |
| `medical_acts` | array | Liste de tous les actes médicaux réalisés lors de la visite |
| `medical_acts[].act_type` | string | Type d'acte : `CONSULTATION` \| `VACCINATION` \| `SURGERY` \| `EMERGENCY` \| `FOLLOW_UP` \| `GROOMING` \| `RADIOLOGY` \| `ANALYSIS` \| `OTHER` |
| `medical_acts[].sequence_order` | integer | Ordre de réalisation de l'acte dans la visite |
| `medical_acts[].billing_price` | string\|null | Prix facturé HT (format décimal string) |
| `medical_acts[].billing_tax_rate` | string\|null | Taux de TVA (format décimal string) |
| `medical_acts[].performed_by` | object\|null | Vétérinaire ayant réalisé l'acte |
| `medical_acts[].medical_report` | object\|null | Rapport général (poids, température, notes, validateur) |
| `medical_acts[].medical_report.details` | object\|null | Rapport spécialisé selon `act_type` (voir modèles ci-dessous) |
| `medical_acts[].medical_report.attachments` | array | Pièces jointes (images radio, PDFs, etc.) |
| `prescriptions` | array | Ordonnances émises pour cette visite |
| `prescriptions[].medications` | array | Médicaments prescrits avec posologie, fréquence et instructions |

### 📋 Champs de `details` selon le type d'acte

| `act_type` | Champs clés dans `details` |
|---|---|
| `CONSULTATION` | `heart_rate`, `respiratory_rate`, `mucous_membranes`, `general_condition`, `chief_complaint`, `observed_symptoms`, `physical_examination`, `suspected_diagnosis`, `final_diagnosis`, `complementary_notes` |
| `VACCINATION` | `vaccine_name`, `vaccine_lot`, `vaccine_expiry`, `vaccine_manufacturer`, `injection_site`, `dosage`, `next_due_date`, `reactions`, `pre_vaccination_check` |
| `SURGERY` | `surgery_type`, `indication`, `is_emergency`, `asa_classification`, `premedication`, `induction`, `maintenance`, `surgical_report`, `complications`, `suture_type`, `wake_quality`, `post_op_complications`, `post_op_prescriptions`, `follow_up_instructions`, `surgeon`, `assistant`, `anesthetist` |
| `EMERGENCY` | `arrival_time`, `triage_level`, `chief_complaint`, `consciousness_level`, `heart_rate`, `respiratory_rate`, `mucous_color`, `blood_pressure`, `spo2`, `emergency_procedures`, `stabilization_diagnosis`, `initial_prognosis`, `outcome` |
| `FOLLOW_UP` | `follow_up_reason`, `days_since_initial`, `evolution_description`, `current_symptoms`, `treatment_compliance`, `examination_findings`, `wound_healing`, `clinical_status`, `treatment_adjustment`, `next_follow_up_date` |
| `GROOMING` | `coat_condition`, `skin_condition`, `bath_given`, `shampoo_used`, `haircut_style`, `nail_trimming`, `anal_glands_expressed`, `behavior`, `skin_lesions`, `ear_issues`, `veterinary_consultation_needed`, `grooming_frequency_recommendation` |
| `RADIOLOGY` | `exam_type`, `anatomical_region`, `indication`, `num_views`, `projections`, `sedation_used`, `contrast_used`, `kv`, `mas`, `normal_structures`, `abnormalities_detected`, `radiological_diagnosis`, `certainty_level`, `image_quality`, `recommendations` |
| `ANALYSIS` | `analysis_type`, `sample_type`, `sample_site`, `sampling_method`, `laboratory_name`, `fasting`, `results` (JSON), `abnormal_values`, `biological_conclusion`, `clinical_correlation`, `recommendations` |
| `OTHER` | `custom_type`, `reason`, `procedures_performed`, `observations`, `additional_data` (JSON) |
