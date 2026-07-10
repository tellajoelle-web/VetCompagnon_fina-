# Architecture Médicale & Flux des Actes

## 1. Pourquoi cette nouvelle architecture ?

L'ancienne architecture reposait sur une table monolithique `consultation_records` où tout (vaccins, chirurgies, urgences, simples visites) était forcé dans un modèle unique appelé "consultation". 
Cela posait plusieurs problèmes majeurs :
- **Absence de spécificité** : Impossible d'avoir des champs précis selon l'intervention (ex: impossible de stocker le protocole d'anesthésie pour une chirurgie ou le lot du vaccin pour une vaccination).
- **Blocage métier** : Impossible de réaliser plusieurs actes au cours d'un même rendez-vous de manière distincte (ex: faire une Consultation générale, puis décider de faire une Radiographie, et enfin une Vaccination).
- **Facturation imprécise** : Impossible de dissocier un acte médical de sa facturation (chaque acte doit avoir son propre prix).

**La nouvelle architecture résout cela en la divisant en 3 couches distinctes :**
1. **Le Rendez-vous (`appointments`)** : C'est le conteneur temporel (Date, Heure, Client, Animal). Il ne contient plus d'informations médicales.
2. **L'Acte Médical (`medical_acts`)** : C'est l'action facturable et séquentielle réalisée *pendant* le rendez-vous (Consultation, Chirurgie, Vaccination). Un RDV peut contenir autant d'actes que nécessaire.
3. **Le Rapport Médical (`medical_reports` + tables spécialisées)** : C'est le compte-rendu médical lié à l'acte. Il est composé d'un tronc commun (poids, température) et d'un rapport spécialisé dont la structure dépend strictement du type d'acte.

---

## 2. Le Nouveau Processus (Workflow)

Voici le cycle de vie exact pour gérer un rendez-vous et ses rapports côté Frontend :

1. **Création du RDV** : Le client ou vétérinaire crée le rendez-vous. Le statut est `CONFIRMED`.
2. **Démarrage du RDV** : Quand le client arrive, le vétérinaire clique sur "Démarrer" :
   - Appel API : `PATCH /api/v1/appointments/{id}/start`
   - Le statut du RDV passe à `IN_PROGRESS`.
   - ⚠️ **Important** : Le backend initialise automatiquement un premier `medical_act` (basé sur le type principal du RDV) et un rapport médical vide, le tout au statut `IN_PROGRESS`.
3. **Saisie et Sauvegarde d'un rapport** : Le vétérinaire remplit le formulaire correspondant au type d'acte en cours, puis clique sur "Enregistrer" :
   - Appel API : `POST /api/v1/medical-acts/{id_de_lacte}/report`
   - Le backend sauvegarde les données communes, sauvegarde les données spécifiques au formulaire (`report_data`), et verrouille l'acte au statut `COMPLETED`.
   - Si tous les actes du RDV sont `COMPLETED`, le RDV entier passe automatiquement à `COMPLETED`.
4. **Ajout d'actes supplémentaires (Optionnel)** : Si le vétérinaire décide de faire une radio en plus de la consultation, il rajoute un acte au RDV en cours (`POST /api/v1/appointments/{id}/medical-acts`), ce qui lui ouvrira un nouveau formulaire d'acte, et le processus recommence au point 3.

---

## 3. Détail exhaustif des Payloads pour CHAQUE type de rapport

L'endpoint pour enregistrer le formulaire d'un acte est **TOUJOURS** le même : 
`POST /api/v1/medical-acts/{id_de_lacte}/report`

Le corps de la requête JSON (Body) doit toujours contenir la structure de base suivante :

### Structure de base (Commune à tous les formulaires)
```json
{
    // --- Tronc commun (Optionnel) ---
    "weight": 14.5, // Décimal, mettra à jour l'historique de poids de l'animal
    "temperature": 38.6, // Décimal
    "notes": "Notes globales, humeur de l'animal...", // Texte libre
    
    // --- Facturation (Optionnel) ---
    "billing_price": 45.00, // (Décimal) Renseigner ce champ génère automatiquement la facture !
    "billing_tax_rate": 20.00, // (Décimal) Défaut à 20%
    
    // --- Données spécifiques à l'acte (Obligatoire) ---
    "report_data": {
        // Le contenu de cet objet varie selon le type d'acte (voir ci-dessous)
    }
}
```

Voici **l'intégralité** des schémas attendus pour l'objet `report_data`, type par type.

---

### 3.1. Type : `CONSULTATION`
```json
"report_data": {
    "heart_rate": 80, // (integer)
    "respiratory_rate": 20, // (integer)
    "chief_complaint": "Boiterie patte avant", // (string) Motif principal énoncé par le client
    "observed_symptoms": "Douleur au toucher", // (string)
    "mucous_membranes": "Roses", // (string)
    "general_condition": "Bonne", // (string)
    "physical_examination": "Rien d'anormal aux autres membres", // (string)
    "final_diagnosis": "Entorse légère", // (string)
    "suspected_diagnosis": "Fracture écartée", // (string)
    "complementary_notes": "Repos pendant 7 jours" // (string)
}
```

---

### 3.2. Type : `VACCINATION`
🚨 *Note spéciale : Pour la vaccination, la racine du JSON accepte deux champs supplémentaires pour générer des rappels automatiques. Ils ne sont PAS dans `report_data` mais à la racine.*
```json
{
    "weight": 12.0,
    "next_vaccination_datetime": "2027-05-25T10:00:00", // (ISO 8601) Optionnel - Date du prochain vaccin
    "reminder_hours": [24, 1], // Optionnel - Tableau d'heures (Ex: envoie un rappel J-1 et H-1)
    "report_data": {
        "vaccine_name": "Rage", // (string) Requis
        "vaccine_lot": "LOT-12345", // (string)
        "vaccine_expiry": "2027-12-31", // (YYYY-MM-DD)
        "vaccine_manufacturer": "Merial", // (string)
        "injection_site": "Région Cervicale", // (string)
        "dosage": "1ml", // (string)
        "next_due_date": "2027-05-25", // (YYYY-MM-DD)
        "reactions": "Aucune", // (string)
        "pre_vaccination_check": "Animal en bonne santé, température normale" // (string)
    }
}
```

---

### 3.3. Type : `SURGERY` (Chirurgie)
```json
"report_data": {
    "surgery_type": "Castration", // (string) Requis
    "indication": "Prévention", // (string)
    "is_emergency": false, // (boolean)
    "pre_op_heart_rate": 90, // (integer)
    "pre_op_respiratory_rate": 25, // (integer)
    "pre_op_temperature": 38.5, // (decimal)
    "asa_classification": "I", // (string, max 10 chars)
    "fasting_respected": true, // (boolean)
    "premedication": "Valium", // (string)
    "induction": "Propofol", // (string)
    "maintenance": "Isoflurane", // (string)
    "analgesia_protocol": "Morphine", // (string)
    "surgery_started_at": "2026-05-25T10:00:00Z", // (ISO 8601)
    "surgery_ended_at": "2026-05-25T11:00:00Z", // (ISO 8601)
    "anesthesia_duration": 60, // (integer) Durée en minutes
    "surgical_report": "Incision cutanée...", // (string)
    "complications": "Aucune", // (string)
    "suture_type": "Résorbable", // (string)
    "implants": "Aucun", // (string)
    "surgeon_id": "uuid-du-vet", // (string UUID) Vétérinaire ayant opéré
    "assistant_id": "uuid-du-vet", // (string UUID)
    "anesthetist_id": "uuid-du-vet", // (string UUID)
    "wake_quality": "Calme", // (string)
    "wake_duration": 15, // (integer) Durée de réveil en minutes
    "post_op_complications": "Léger saignement", // (string)
    "post_op_prescriptions": "Anti-inflammatoires", // (string)
    "follow_up_instructions": "Garder au chaud", // (string)
    "suture_removal_date": "2026-06-05" // (YYYY-MM-DD)
}
```

---

### 3.4. Type : `EMERGENCY` (Urgence)
```json
"report_data": {
    "arrival_time": "2026-05-25T23:00:00Z", // (ISO 8601) Requis
    "arrival_mode": "Propriétaire", // (string)
    "chief_complaint": "Accident de voiture", // (string) Requis
    "triage_level": "ROUGE", // (string) Requis
    "consciousness_level": "Comateux", // (string)
    "circumstances": "Renversé sur la route", // (string)
    "time_since_incident": "30 minutes", // (string)
    "evolution_before_arrival": "Dégradation", // (string)
    "heart_rate": 140, // (integer)
    "respiratory_rate": 40, // (integer)
    "trc_seconds": 3.5, // (decimal) Temps de remplissage capillaire
    "mucous_color": "Pâle", // (string)
    "blood_pressure": "90/60", // (string)
    "spo2": 92, // (integer)
    "glycemia": 1.2, // (decimal)
    "cardiovascular_exam": "Tachycardie", // (string)
    "respiratory_exam": "Dyspnée", // (string)
    "neurological_exam": "Absence de réflexe pupillaire", // (string)
    "abdominal_exam": "Tendu", // (string)
    "visible_trauma": "Plaie ouverte flanc droit", // (string)
    "emergency_procedures": "Intubation", // (string)
    "emergency_exams": "Écho FAST", // (string)
    "emergency_treatment": "Fluidothérapie", // (string)
    "stabilization_diagnosis": "Choc hypovolémique", // (string)
    "initial_prognosis": "Réservé", // (string)
    "response_to_treatment": "Légère amélioration", // (string)
    "outcome": "HOSPITALIZED", // (string) Requis
    "outcome_notes": "Transféré en soins intensifs" // (string)
}
```

---

### 3.5. Type : `FOLLOW_UP` (Suivi)
```json
"report_data": {
    "initial_appointment_id": "uuid-du-rendez-vous-initial", // (string UUID)
    "follow_up_reason": "Contrôle de cicatrice post-opératoire", // (string) Requis
    "days_since_initial": 10, // (integer)
    "evolution_description": "Bonne évolution générale", // (string)
    "current_symptoms": "Aucun", // (string)
    "treatment_compliance": true, // (boolean) Le client suit-il le traitement ?
    "treatment_difficulties": "Refuse d'avaler le comprimé le matin", // (string)
    "examination_findings": "Cicatrice propre, pas d'infection", // (string)
    "wound_healing": "Complète", // (string)
    "clinical_status": "STABLE", // (string)
    "healing_percentage": 100, // (integer)
    "treatment_adjustment": "Arrêt des antibiotiques", // (string)
    "next_follow_up_date": "2026-06-25" // (YYYY-MM-DD)
}
```

---

### 3.6. Type : `GROOMING` (Toilettage / Soins)
```json
"report_data": {
    "coat_condition": "Emmêlé", // (string)
    "skin_condition": "Sèche", // (string)
    "parasites_found": "Puces", // (string)
    "bath_given": true, // (boolean)
    "shampoo_used": "Shampooing anti-puces", // (string)
    "haircut_style": "Coupe d'été courte", // (string)
    "nail_trimming": true, // (boolean) Coupe des griffes
    "anal_glands_expressed": false, // (boolean) Vidange glandes anales
    "ear_cleaning_done": true, // (boolean)
    "ear_cleaning_notes": "Légère saleté à l'oreille gauche", // (string)
    "other_services": "Brossage des dents", // (string)
    "antiparasite_product": "Bravecto appliqué", // (string)
    "other_products": "Baume hydratant coussinets", // (string)
    "skin_lesions": "Petite rougeur au cou", // (string)
    "ear_issues": "Aucune", // (string)
    "dental_issues": "Tartre léger", // (string)
    "lumps_detected": "Petite masse molle au flanc gauche", // (string)
    "other_abnormalities": "Aucune", // (string)
    "behavior": "Agressif pendant la coupe des griffes", // (string)
    "sedation_needed": false, // (boolean)
    "grooming_frequency_recommendation": "Tous les 2 mois", // (string)
    "home_care_instructions": "Brosser tous les jours", // (string)
    "veterinary_consultation_needed": true, // (boolean) Recommande-t-on de voir un véto ?
    "consultation_reason": "Vérifier la petite masse au flanc" // (string)
}
```

---

### 3.7. Type : `RADIOLOGY` (Imagerie médicale)
```json
"report_data": {
    "exam_type": "Radiographie", // (string) Requis
    "anatomical_region": "Thorax", // (string) Requis
    "indication": "Toux chronique", // (string)
    "clinical_context": "Chien âgé, souffle cardiaque", // (string)
    "num_views": 2, // (integer) Nombre de clichés
    "projections": "Face, Profil droit", // (string)
    "sedation_used": true, // (boolean)
    "sedation_protocol": "Domitor", // (string)
    "contrast_used": false, // (boolean) Produit de contraste ?
    "contrast_type": "Baryte", // (string)
    "contrast_volume": 10.5, // (decimal)
    "kv": 60, // (integer) Réglage KV de l'appareil
    "mas": 5, // (integer) Réglage MAS
    "exposure_time": 0.2, // (decimal)
    "normal_structures": "Taille du coeur normale", // (string)
    "abnormalities_detected": "Opacité interstitielle", // (string)
    "measurements": "Ratio VHS 9.5", // (string)
    "radiological_diagnosis": "Bronchite chronique", // (string)
    "differential_diagnoses": "Asthme félin", // (string)
    "certainty_level": "Haute", // (string)
    "image_quality": "Excellente", // (string)
    "positioning_quality": "Bon", // (string)
    "limitations": "Aucune", // (string)
    "radiologist_id": "uuid-vet", // (string UUID) Vétérinaire ayant lu la radio
    "report_date": "2026-05-25", // (YYYY-MM-DD)
    "recommendations": "Lavage broncho-alvéolaire conseillé" // (string)
}
```

---

### 3.8. Type : `ANALYSIS` (Analyses Biologiques)
```json
"report_data": {
    "analysis_type": "Hémogramme", // (string) Requis
    "indication": "Bilan pré-opératoire", // (string)
    "clinical_context": "Vomissements récurrents", // (string)
    "sample_type": "Sang total", // (string) Requis
    "sample_site": "Veine jugulaire", // (string)
    "sampling_method": "Aiguille fine", // (string)
    "sampling_time": "2026-05-25T08:00:00Z", // (ISO 8601)
    "sample_volume": "2 ml", // (string)
    "tube_type": "EDTA", // (string)
    "laboratory_name": "Idexx", // (string)
    "laboratory_number": "REF-78901", // (string)
    "sent_at": "2026-05-25T09:00:00Z", // (ISO 8601)
    "received_at": "2026-05-25T12:00:00Z", // (ISO 8601)
    "fasting": true, // (boolean) Animal à jeun ?
    "concurrent_treatment": "Aucun", // (string)
    "results": {"GR": 5.2, "GB": 12.0}, // (JSON Object) Résultats bruts
    "abnormal_values": "Leucocytose", // (string)
    "biological_conclusion": "Infection suspectée", // (string)
    "clinical_correlation": "Correspond à la fièvre observée", // (string)
    "recommendations": "Mise sous antibiotiques" // (string)
}
```

---

### 3.9. Type : `OTHER` (Autre type d'acte)
```json
"report_data": {
    "custom_type": "Séance d'Acupuncture", // (string)
    "reason": "Douleur au niveau du dos", // (string)
    "procedures_performed": "Placement de 5 aiguilles (méridiens Vessie)", // (string)
    "observations": "Animal très détendu pendant la séance", // (string)
    "additional_data": {"niveau_douleur_avant": 8, "niveau_douleur_apres": 3} // (JSON Object) Données libres
}
```
