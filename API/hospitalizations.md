# API Documentation — Module Hospitalisations & Logs Cliniques

> **Rôles autorisés** : `VET` | `SUPERVISOR` | `SELLER` (partiel)
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur** : `{ status, message, data: null }`
> **Format erreur validation** : `{ status, message, errors }`
>
> Toutes les routes requièrent un `Bearer Token` JWT.

---

## 📌 Cycle de vie d'une Hospitalisation

Le cycle de vie d'un séjour hospitalier au sein de la clinique vétérinaire se décompose en quatre phases majeures :

```
    [Admission] ──────────> [Logs Cliniques / Soins] ──────────> [Sortie Clinique] ──────────> [Facturation]
Statut : ADMITTED             Saisie des constantes              Statut : DISCHARGED          Statut : PAID (Direct)
 VET / SUPERVISOR                VET / SELLER / ASV                VET / SUPERVISOR              VET / SUPERVISOR
```

1. **Admission** : L'animal est hospitalisé suite à un rendez-vous (consultation, urgence, chirurgie...). Il se voit attribuer un numéro de cage, un motif d'admission et un vétérinaire responsable.
2. **Logs Cliniques** : Durant son séjour, le personnel soignant (vétérinaires ou ASV) enregistre régulièrement des fiches de constantes (poids, température, fréquence cardiaque/respiratoire, comportement, appétit, urines, selles) et les traitements injectés.
3. **Sortie Clinique** : Une fois rétabli, la sortie de l'animal est signée par le vétérinaire avec un rapport final de sortie et des instructions thérapeutiques.
4. **Facturation (Intégration Comptable)** : Pour refléter les comptes réels de la clinique, le vétérinaire génère une facture marquée directement comme **payée** (`PAID`) sur la base du tarif par nuitée et des frais de traitements réels. Cette étape clôture définitivement le séjour d'un point de vue financier (le client n'a pas besoin d'être inscrit sur la plateforme, l'opération est purement interne).

---

## 📋 1. Endpoints d'Hospitalisation

### 1.1 Admettre un animal en hospitalisation

**Endpoint** : `POST /api/v1/appointments/{appointmentId}/hospitalizations`  
**Rôle requis** : `VET` | `SUPERVISOR`  
**Description** : Admet un animal en hospitalisation active à partir du rendez-vous d'origine.

**Payload JSON :**
```json
{
    "admission_reason": "Parvovirose suspectée, déshydratation sévère",
    "cage_number": "Cage A3",
    "responsible_vet_id": "uuid-vet-john-doe"
}
```

*Note : `admission_date` peut être fourni facultativement. S'il est omis, la date courante est utilisée.*

**Réponse 201 — Succès :**
```json
{
    "status": 201,
    "message": "Animal admis en hospitalisation avec succès.",
    "data": {
        "hospitalization": {
            "id": "uuid-stay-1234",
            "appointment_id": "uuid-appointment-5678",
            "animal_id": "uuid-animal-rex",
            "clinic_id": "uuid-clinic-bellevue",
            "admission_date": "2026-05-22T20:34:00Z",
            "admission_reason": "Parvovirose suspectée, déshydratation sévère",
            "cage_number": "Cage A3",
            "responsible_vet_id": "uuid-vet-john-doe",
            "status": "ADMITTED",
            "created_at": "2026-05-22T20:34:00Z",
            "updated_at": "2026-05-22T20:34:00Z",
            "animal": {
                "id": "uuid-animal-rex",
                "name": "Rex"
            },
            "responsible_vet": {
                "id": "uuid-vet-john-doe",
                "first_name": "John",
                "last_name": "Doe"
            }
        }
    }
}
```

**Erreur 400 — Déjà admis pour ce rendez-vous :**
```json
{
    "status": 400,
    "message": "Une hospitalisation existe déjà pour ce rendez-vous.",
    "data": null
}
```

---

### 1.2 Enregistrer un relevé de constantes (Log Clinique)

**Endpoint** : `POST /api/v1/hospitalizations/{id}/logs`  
**Rôle requis** : `VET` | `SUPERVISOR` | `SELLER` (ASV / Assistant)  
**Description** : Ajoute une fiche de constante clinique pour l'animal hospitalisé.

**Payload JSON :**
```json
{
    "weight": 12.40,
    "temperature": 39.50,
    "heart_rate": 110,
    "respiratory_rate": 28,
    "appetite": "poor",
    "behavior": "Très apathique, reste couché",
    "urination": "decreased",
    "defecation": "diarrhea",
    "treatments_given": "Perfusion Ringer Lactate 50ml/h, antibiotiques en IV",
    "observations": "Température encore élevée, réévaluation ce soir."
}
```

*Note : Les champs d'observations physiologiques `appetite` (`none`, `poor`, `good`, `excellent`), `urination` et `defecation` (`normal`, `increased`, `decreased`, `none` / `diarrhea`, `constipation`) sont blindés par validation.*

**Réponse 201 — Succès :**
```json
{
    "status": 201,
    "message": "Relevé de constantes enregistré avec succès.",
    "data": {
        "log": {
            "id": "uuid-log-4321",
            "hospitalization_id": "uuid-stay-1234",
            "log_datetime": "2026-05-22T20:35:00Z",
            "performed_by": {
                "id": "uuid-asv-jane",
                "first_name": "Jane",
                "last_name": "Doe"
            },
            "weight": 12.4,
            "temperature": 39.5,
            "heart_rate": 110,
            "respiratory_rate": 28,
            "appetite": "poor",
            "behavior": "Très apathique, reste couché",
            "urination": "decreased",
            "defecation": "diarrhea",
            "treatments_given": "Perfusion Ringer Lactate 50ml/h, antibiotiques en IV",
            "observations": "Température encore élevée, réévaluation ce soir."
        }
    }
}
```

---

### 1.3 Dashboard des hospitalisés actifs (Plan des Cages)

**Endpoint** : `GET /api/v1/hospitalizations?status=ADMITTED`  
**Rôle requis** : `VET` | `SUPERVISOR` | `SELLER`  
**Description** : Récupère la liste des séjours actifs de la clinique pour le tableau de bord.

**Réponse 200 — Succès :**
```json
{
    "status": 200,
    "message": "Liste des hospitalisations récupérée avec succès.",
    "data": {
        "hospitalizations": [
            {
                "id": "uuid-stay-1234",
                "admission_date": "2026-05-22T20:34:00Z",
                "cage_number": "Cage A3",
                "status": "ADMITTED",
                "animal": {
                    "id": "uuid-animal-rex",
                    "name": "Rex",
                    "owner_id": "uuid-owner",
                    "species": {
                        "id": "uuid-species",
                        "name": "Chien"
                    }
                },
                "responsible_vet": {
                    "id": "uuid-vet-john-doe",
                    "first_name": "John",
                    "last_name": "Doe"
                }
            }
        ]
    }
}
```

---

### 1.4 Détails d'une hospitalisation (Fiche médicale du séjour)

**Endpoint** : `GET /api/v1/hospitalizations/{id}`  
**Rôle requis** : `VET` | `SUPERVISOR` | `SELLER`  
**Description** : Renvoie le détail complet d'un séjour avec tout l'historique chronologique inverse de ses logs cliniques.

**Réponse 200 — Succès :**
```json
{
    "status": 200,
    "message": "Détails de l'hospitalisation récupérés avec succès.",
    "data": {
        "hospitalization": {
            "id": "uuid-stay-1234",
            "admission_date": "2026-05-22T20:34:00Z",
            "admission_reason": "Parvovirose suspectée, déshydratation sévère",
            "cage_number": "Cage A3",
            "status": "ADMITTED",
            "animal": {
                "id": "uuid-animal-rex",
                "name": "Rex"
            },
            "appointment": {
                "id": "uuid-appointment-5678",
                "date": "2026-05-22T19:30:00Z",
                "motif": "Forte fièvre"
            },
            "logs": [
                {
                    "id": "uuid-log-4321",
                    "log_datetime": "2026-05-22T20:35:00Z",
                    "temperature": 39.5,
                    "weight": 12.4,
                    "performed_by": {
                        "id": "uuid-asv-jane",
                        "first_name": "Jane",
                        "last_name": "Doe"
                    }
                }
            ]
        }
    }
}
```

---

### 1.5 Enregistrer la sortie clinique (Discharge)

**Endpoint** : `PATCH /api/v1/hospitalizations/{id}/discharge`  
**Rôle requis** : `VET` | `SUPERVISOR`  
**Description** : Clôture le séjour clinique de l'animal, enregistre la date de sortie et le rapport.

**Payload JSON :**
```json
{
    "status": "DISCHARGED",
    "discharge_summary": "Rex s'est bien rétabli. La fièvre est tombée et il s'alimente seul.",
    "discharge_instructions": "Donner les comprimés d'antibiotiques matin et soir pendant 5 jours. Repos requis."
}
```

**Réponse 200 — Succès :**
```json
{
    "status": 200,
    "message": "Sortie clinique de l'animal enregistrée avec succès.",
    "data": {
        "hospitalization": {
            "id": "uuid-stay-1234",
            "status": "DISCHARGED",
            "discharge_date": "2026-05-22T20:40:00Z",
            "discharge_summary": "Rex s'est bien rétabli. La fièvre est tombée et il s'alimente seul.",
            "discharge_instructions": "Donner les comprimés d'antibiotiques matin et soir pendant 5 jours. Repos requis."
        }
    }
}
```

---

### 1.6 Facturer le séjour d'hospitalisation

**Endpoint** : `POST /api/v1/hospitalizations/{id}/bill`  
**Rôle requis** : `VET` | `SUPERVISOR`  
**Description** : Génère automatiquement une facture payée (`PAID`) pour le séjour d'hospitalisation de l'animal sur la base des nuitées passées et des soins administrés. 
> ⚡ **Intégration Comptable & Facturation :** Cette action crée instantanément un document comptable au statut `PAID` et enregistre le paiement associé (`AccountingPayment`) pour refléter immédiatement les comptes réels de la clinique. Le `client_id` est optionnel (permet la facturation d'animaux externes/anonymes). Aucune taxe n'est appliquée.

**Payload JSON :**
```json
{
    "price_per_night": 30.00,
    "treatment_charges": 15.50,
    "payment_method": "CARD",
    "notes": "Facture du séjour de Rex"
}
```

**Réponse 201 — Succès (Facture payée créée) :**
```json
{
    "status": 201,
    "message": "Facture de séjour hospitalier générée avec succès.",
    "data": {
        "invoice": {
            "id": "uuid-invoice-9999",
            "number": "FACT-2026-0002",
            "document_type": "INVOICE",
            "document_status": "PAID",
            "source": "HOSPITALIZATION",
            "subtotal": 135.5,
            "tax_total": 0.0,
            "total_amount": 135.5,
            "amount_paid": 135.5,
            "amount_due": 0.0,
            "notes": "Facture du séjour de Rex",
            "issued_at": "2026-05-22T20:01:00Z",
            "client": {
                "id": "uuid-owner-1",
                "first_name": "Arnold",
                "last_name": "Client"
            },
            "animal": {
                "id": "uuid-animal-rex",
                "name": "Rex"
            },
            "items": [
                {
                    "id": "uuid-item-stay",
                    "description": "Séjour hospitalisation — 4 nuits",
                    "quantity": 4,
                    "unit_price": 30.0,
                    "tax_rate": 0.0,
                    "total_line": 120.0
                },
                {
                    "id": "uuid-item-treat",
                    "description": "Forfait soins et traitements administrés",
                    "quantity": 1,
                    "unit_price": 15.5,
                    "tax_rate": 0.0,
                    "total_line": 15.5
                }
            ]
        }
    }
}
```

**Erreur 400 — Séjour déjà facturé ou non clos :**
```json
{
    "status": 400,
    "message": "Ce séjour d'hospitalisation a déjà été facturé.",
    "data": null
}
```

---

## 📋 2. Endpoints Client (Propriétaire de l'animal)

Les clients connectés (propriétaires d'animaux) ont un accès sécurisé en lecture seule à l'historique et au suivi en temps réel des hospitalisations de leurs animaux.

### 2.1 Lister les hospitalisations de mes animaux

**Endpoint** : `GET /api/v1/me/hospitalizations`  
**Rôle requis** : `CLIENT`  
**Description** : Retourne tous les séjours hospitaliers (actifs ou passés) des animaux appartenant au client actuellement connecté.

**Réponse 200 — Succès :**
```json
{
    "status": 200,
    "message": "Liste des hospitalisations récupérée avec succès.",
    "data": {
        "hospitalizations": [
            {
                "id": "uuid-stay-1234",
                "admission_date": "2026-05-22T20:34:00Z",
                "discharge_date": "2026-05-26T18:00:00Z",
                "admission_reason": "Parvovirose suspectée, déshydratation sévère",
                "cage_number": "Cage A3",
                "status": "DISCHARGED",
                "is_billed": true,
                "animal": {
                    "id": "uuid-animal-rex",
                    "name": "Rex",
                    "species_id": "uuid-species-dog"
                },
                "responsible_vet": {
                    "id": "uuid-vet-john",
                    "first_name": "John",
                    "last_name": "Doe"
                }
            }
        ]
    }
}
```

---

### 2.2 Consulter le détail et les constantes cliniques d'un séjour (Log)

**Endpoint** : `GET /api/v1/me/hospitalizations/{id}`  
**Rôle requis** : `CLIENT`  
**Description** : Retourne le détail complet et sécurisé d'une hospitalisation spécifique avec tout son historique de constantes et soins (Logs).
> 🔒 **Sécurité :** Le système vérifie strictement que l'animal concerné par l'hospitalisation appartient bien au client connecté. Si ce n'est pas le cas, un statut `404 Not Found` est retourné pour des raisons évidentes de confidentialité.

**Réponse 200 — Succès :**
```json
{
    "status": 200,
    "message": "Détails de l'hospitalisation récupérés avec succès.",
    "data": {
        "hospitalization": {
            "id": "uuid-stay-1234",
            "admission_date": "2026-05-22T20:34:00Z",
            "discharge_date": "2026-05-26T18:00:00Z",
            "admission_reason": "Parvovirose suspectée",
            "cage_number": "Cage A3",
            "status": "DISCHARGED",
            "discharge_summary": "Rex s'est bien rétabli. La fièvre est tombée.",
            "discharge_instructions": "Reposez-le pendant 5 jours.",
            "is_billed": true,
            "animal": {
                "id": "uuid-animal-rex",
                "name": "Rex",
                "species_id": "uuid-species-dog"
            },
            "responsible_vet": {
                "id": "uuid-vet-john",
                "first_name": "John",
                "last_name": "Doe"
            },
            "logs": [
                {
                    "id": "uuid-log-4321",
                    "log_datetime": "2026-05-22T20:35:00Z",
                    "temperature": 39.5,
                    "weight": 12.4,
                    "heart_rate": 110,
                    "respiratory_rate": 28,
                    "appetite": "poor",
                    "behavior": "Très apathique",
                    "urination": "decreased",
                    "defecation": "diarrhea",
                    "treatments_given": "Perfusion Ringer Lactate",
                    "observations": "Température élevée.",
                    "performed_by": {
                        "id": "uuid-asv-jane",
                        "first_name": "Jane",
                        "last_name": "Doe"
                    }
                }
            ]
        }
    }
}
```


