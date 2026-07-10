# API Documentation — Module 1 : Authentification & Onboarding

> **Rôles** : `VET` | `SUPERVISOR` | `SELLER` | `SUPPLIER` | `CLIENT` | `SUPER_ADMIN`
>
> **Format réponse succès** : `{ status, message, data }`
> **Format réponse erreur 400** : `{ status, message, missing, data }` — `missing` est à la racine
> **Format réponse erreur 422** : `{ status, message, errors }` — `errors` remplace `data`
>
> **Service Mail** : Un `MailService` dédié sera implémenté (Clean Architecture). Il gérera : OTP de vérification, lien de reset password, et notifications système. Le driver sera configurable via `.env` (SMTP / Mailgun / Resend).

---

## 📌 Logique d'Onboarding

Après inscription ou connexion, si le compte est incomplet, l'API répond `400` avec `missing` **à la racine** :

| `missing`            | Raison                                                | Action frontend                        |
| -------------------- | ----------------------------------------------------- | -------------------------------------- |
| `email_verification` | Email non encore vérifié                              | Afficher l'écran de saisie du code OTP |
| `onboarding_info`    | Infos complémentaires manquantes (clinic/fournisseur) | Lancer le Stepper selon le rôle        |

---

## 📝 Note sur les formulaires

- Les champs marqués **(optionnel)** peuvent être omis ou envoyés avec la valeur `null`.
- Tous les autres champs sont **obligatoires**.

---

## 🔐 1. Inscription Unique

**Endpoint** : `POST /api/v1/auth/register`
**Auth** : Non requis
**Description** : Création du compte de base pour tous les rôles. Après inscription, un email OTP est envoyé. `is_setup_completed` restera `false` jusqu'à la fin du stepper.

**Body :**

```json
{
    "first_name": "Jean", (optionnel)
    "last_name": "Dupont",
    "email": "jean@exemple.com",
    "password": "secure",
    "password_confirmation": "secure",
    "role": "VET" // ENUM: VET, SUPERVISOR, SELLER, SUPPLIER, CLIENT, SUPER_ADMIN
}
```

**Réponse 201 — Compte créé :**

```json
{
  "status": 201,
  "message": "Compte créé avec succès. Veuillez vérifier votre adresse email.",
  "data": {
    "user_id": "uuid-xxxx-xxxx",
    "role": "VET",
    "is_email_verified": false,
    "is_setup_completed": false
  }
}
```

**Réponse 409 — Email déjà utilisé :**

```json
{
  "status": 409,
  "message": "Un compte existe déjà avec cette adresse email.",
  "data": null
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "email": ["Le format de l'email est invalide."],
    "password": ["Le mot de passe doit contenir au moins 6 caractères."],
    "role": ["Le rôle sélectionné est invalide."]
  }
}
```

---

## 🔑 2. Connexion

**Endpoint** : `POST /api/v1/auth/login`
**Auth** : Non requis
**Description** : Connexion pour tous les rôles. La structure de `user` dans la réponse varie selon le rôle. (Rôles possibles : `VET`, `SUPERVISOR`, `SELLER`, `SUPPLIER`, `CLIENT`, `SUPER_ADMIN`)

**Body :**

```json
{
  "email": "jean@exemple.com",
  "password": "securePassword123"
}
```

**Réponse 200 — ROLE: VET (Compte complet) :**

```json
{
  "status": 200,
  "message": "Connexion réussie",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "def50200abc...",
    "expires_in": 900,
    "user": {
      "id": "uuid-xxxx-xxxx",
      "first_name": "Jean",
      "last_name": "Dupont",
      "email": "jean@exemple.com",
      "role": "VET",
      "photo_url": null,
      "clinic_id": "uuid-clinic-xxx",
      "supplier_id": null,
      "is_email_verified": true,
      "is_setup_completed": true,
      "is_pin_set": true
    }
  }
}
```

**Réponse 200 — ROLE: SUPERVISOR ou SELLER (Compte complet) :**

```json
{
  "status": 200,
  "message": "Connexion réussie",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "def50200abc...",
    "expires_in": 900,
    "user": {
      "id": "uuid-yyyy-yyyy",
      "first_name": "Marie",
      "last_name": "Ngono",
      "email": "marie@clinique.com",
      "role": "SUPERVISOR",
      "photo_url": null,
      "clinic_id": "uuid-clinic-xxx",
      "supplier_id": null,
      "is_email_verified": true,
      "is_setup_completed": true,
      "is_pin_set": false
    }
  }
}
```

**Réponse 200 — ROLE: SUPPLIER (Compte complet) :**

```json
{
  "status": 200,
  "message": "Connexion réussie",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "def50200abc...",
    "expires_in": 900,
    "user": {
      "id": "uuid-zzzz-zzzz",
      "first_name": "Paul",
      "last_name": "Bio",
      "email": "paul@biovet.com",
      "role": "SUPPLIER",
      "photo_url": null,
      "clinic_id": null,
      "supplier_id": "uuid-supplier-xxx",
      "account_status": "ACTIVE",
      "is_email_verified": true,
      "is_setup_completed": true,
      "is_pin_set": false
    }
  }
}
```

**Réponse 200 — ROLE: CLIENT (Compte complet) :**

```json
{
  "status": 200,
  "message": "Connexion réussie",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "def50200abc...",
    "expires_in": 900,
    "user": {
      "id": "uuid-aaaa-aaaa",
      "first_name": "Alice",
      "last_name": "Mbarga",
      "email": "alice@mail.com",
      "role": "CLIENT",
      "photo_url": null,
      "clinic_id": null,
      "supplier_id": null,
      "is_email_verified": true,
      "is_setup_completed": true,
      "is_pin_set": false
    }
  }
}
```

**Réponse 400 — Email non vérifié :**

```json
{
  "status": 400,
  "message": "Email non vérifié",
  "missing": "email_verification",
  "data": {
    "user_id": "uuid-xxxx-xxxx"
  }
}
```

**Réponse 400 — Onboarding incomplet (stepper non terminé) :**

```json
{
  "status": 400,
  "message": "Profil incomplet",
  "missing": "onboarding_info",
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "def50200abc...",
  "expires_in": 900,
  "data": {
    "user_id": "uuid-xxxx-xxxx",
    "role": "VET"
  }
}
```

**Réponse 401 — Identifiants invalides :**

```json
{
  "status": 401,
  "message": "Email ou mot de passe incorrect",
  "data": null
}
```

**Réponse 403 — Compte suspendu :**

```json
{
  "status": 403,
  "message": "Votre compte a été suspendu. Contactez l'administrateur.",
  "data": null
}
```

---

## 🌐 3. Connexion Google (OAuth2)

**Endpoint** : `POST /api/v1/auth/google`
**Auth** : Non requis
**Description** : Connexion ou création de compte via Google. Linking automatique si l'email existe sans `google_id`. Réponse identique à `/auth/login` selon le rôle.

**Body :**

```json
{
  "id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6...",
  "role": "CLIENT" // (optionnel, par défaut CLIENT) ENUM: VET, SUPPLIER, CLIENT
}
```

**Réponse 200 — Succès** : Identique aux réponses 200 de `/auth/login` selon le rôle.

**Réponse 400 — Onboarding incomplet (VET/SUPPLIER via Google) :**

```json
{
  "status": 400,
  "message": "Profil incomplet",
  "missing": "onboarding_info",
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "def50200abc...",
  "expires_in": 900,
  "data": {
    "user_id": "uuid-xxxx-xxxx",
    "role": "VET"
  }
}
```

**Réponse 401 — Token Google invalide :**

```json
{
  "status": 401,
  "message": "Le token Google est invalide ou expiré",
  "data": null
}
```

---

## 🔄 4. Rafraîchissement du Token

**Endpoint** : `POST /api/v1/auth/refresh`
**Auth** : Non requis

**Body :**

```json
{
  "refresh_token": "def50200abc..."
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Token rafraîchi avec succès",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 900
  }
}
```

**Réponse 401 — Token expiré ou révoqué :**

```json
{
  "status": 401,
  "message": "Session expirée. Veuillez vous reconnecter.",
  "data": null
}
```

---

## 🚪 5. Déconnexion

**Endpoint** : `POST /api/v1/auth/logout`
**Auth** : Bearer Token requis

**Body :**

```json
{
  "refresh_token": "def50200abc..."
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Déconnexion réussie",
  "data": null
}
```

---

## 📧 6. Vérification Email (OTP)

**Endpoint** : `POST /api/v1/auth/verify-email`
**Auth** : Non requis

**Body :**

```json
{
  "user_id": "uuid-xxxx-xxxx",
  "code": "847291"
}
```

**Réponse 200 — Email vérifié :**

```json
{
  "status": 200,
  "message": "Email vérifié avec succès",
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "def50200abc...",
  "expires_in": 900,
  "user": {
    "id": "uuid-xxxx-xxxx",
    "email": "jean@exemple.com",
    "role": "VET",
    "is_email_verified": true,
    "is_setup_completed": false
  },
  "next_step": "onboarding_info"
}
```

**Réponse 400 — Code invalide ou expiré :**

```json
{
  "status": 400,
  "message": "Code de vérification invalide ou expiré",
  "data": null
}
```

---

## 📤 7. Renvoyer le Code OTP

**Endpoint** : `POST /api/v1/auth/resend-verification`
**Auth** : Non requis

**Body :**

```json
{
  "user_id": "uuid-xxxx-xxxx"
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Un nouveau code a été envoyé à votre email",
  "data": null
}
```

**Réponse 404 — Utilisateur introuvable :**

```json
{
  "status": 404,
  "message": "Aucun compte associé à cet identifiant",
  "data": null
}
```

**Réponse 429 — Trop de tentatives :**

```json
{
  "status": 429,
  "message": "Trop de tentatives. Réessayez dans 2 minutes.",
  "data": null
}
```

---

## 🔑 8. Mot de Passe Oublié

**Endpoint** : `POST /api/v1/auth/forgot-password`
**Auth** : Non requis

**Body :**

```json
{
  "email": "jean@exemple.com"
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Un lien de réinitialisation a été envoyé à votre email",
  "data": null
}
```

**Réponse 404 — Email inconnu :**

```json
{
  "status": 404,
  "message": "Aucun compte associé à cette adresse email",
  "data": null
}
```

## PENDING_ONBOARDING

## 🔐 9. Réinitialisation du Mot de Passe

**Endpoint** : `POST /api/v1/auth/reset-password`
**Auth** : Non requis

**Body :**

```json
{
  "token": "reset-token-from-email",
  "email": "jean@exemple.com",
  "password": "newSecurePassword123",
  "password_confirmation": "newSecurePassword123"
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Mot de passe réinitialisé avec succès",
  "data": null
}
```

**Réponse 400 — Token invalide ou expiré :**

```json
{
  "status": 400,
  "message": "Le lien de réinitialisation est invalide ou expiré",
  "data": null
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "password": ["Les mots de passe ne correspondent pas."]
  }
}
```

---

## 🏥 10. Onboarding — Clinique (VET)

**Endpoint** : `POST /api/v1/onboarding/clinic`.
**Auth** : `Bearer Token` requis.
**Rôle requis** : `VET` uniquement.
**Description** : Étape finale du stepper VET. Crée la clinique et lie l'utilisateur. Passe `is_setup_completed` à `true`.

**Body :**

```json
{
    "clinic_name": "Clinique Vétérinaire du Sud",
    "address": "BP 123, Douala",
    "country": "Cameroun",
    "phone": "+237699999999",
    "gps_lat": 4.0511,
    "gps_lng": 9.7085,
    "opening_hours": ["Lun-Ven 08h-18h", "Sam 10h-15h"] (optionnel)
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Clinique enregistrée. Votre compte est maintenant actif.",
  "data": {
    "clinic": {
      "id": "uuid-clinic-xxx",
      "name": "Clinique Vétérinaire du Sud",
      "address": "BP 123, Douala",
      "country": "Cameroun",
      "phone": "+237699999999",
      "gps_lat": 4.0511,
      "gps_lng": 9.7085,
      "opening_hours": ["Lun-Ven 08h-18h", "Sam 10h-15h"],
      "referral_code": "CLIN-XYZ",
      "status": "ACTIVE",
      "updated_at": "...",
      "created_at": "..."
    },
    "is_setup_completed": true
  }
}
```

**Réponse 403 — Rôle non autorisé :**

```json
{
  "status": 403,
  "message": "Cette action est réservée aux vétérinaires",
  "data": null
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "clinic_name": ["Le nom de la clinique est requis."],
    "country": ["Le pays est requis."]
  }
}
```

---

## 🏭 11. Onboarding — Fournisseur (SUPPLIER)

**Endpoint** : `POST /api/v1/onboarding/supplier`
**Auth** : `Bearer Token` requis
**Rôle requis** : `SUPPLIER` uniquement
**Description** : Étape finale du stepper SUPPLIER. Compte en `PENDING_VALIDATION` jusqu'à validation admin.

**Body :**

```json
{
    "company_name": "VetSupplies SA",
    "description": "Distributeur de matériel vétérinaire", (optionnel)
    "country": "Gabon",
    "address": "Libreville, BP 456", (optionnel)
    "coverage_region": "Afrique Centrale", (optionnel)
    "phone": "+24177000000" (optionnel)
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Profil enregistré. En attente de validation par l'administrateur.",
  "data": {
    "supplier_id": "uuid-supplier-xxx",
    "is_setup_completed": true,
    "account_status": "PENDING_VALIDATION"
  }
}
```

**Réponse 403 — Rôle non autorisé :**

```json
{
  "status": 403,
  "message": "Cette action est réservée aux fournisseurs",
  "data": null
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "company_name": ["Le nom de l'entreprise est requis."],
    "country": ["Le pays est requis."]
  }
}
```

---

## 👤 12. Mon Profil

**Endpoint** : `GET /api/v1/me`
**Auth** : `Bearer Token` requis
**Rôle requis** : Tous (`VET`, `SUPERVISOR`, `SELLER`, `SUPPLIER`, `CLIENT`, `SUPER_ADMIN`)
**Description** : Récupère les données du profil de l'utilisateur connecté.
**Body** : Aucun

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Profil récupéré avec succès",
  "data": {
    "id": "uuid-xxxx-xxxx",
    "first_name": "Jean",
    "last_name": "Dupont",
    "email": "jean@exemple.com",
    "phone": "+237699999999",
    "photo_url": "https://cdn.example.com/photo.jpg",
    "role": "VET",
    "clinic": {
      "id": "uuid-clinic-xxx",
      "name": "Clinique Vétérinaire du Sud",
      "address": "BP 123, Douala",
      "country": "Cameroun",
      "phone": "+237699999999",
      "gps_lat": 4.0511,
      "gps_lng": 9.7085,
      "opening_hours": ["Lun-Ven 08h-18h", "Sam 10h-15h"],
      "referral_code": "CLIN-XYZ",
      "status": "ACTIVE",
      "updated_at": "2026-04-14T03:38:26Z",
      "created_at": "2026-04-14T03:38:26Z"
    },
    "supplier": null,
    "is_email_verified": true,
    "is_setup_completed": true,
    "is_pin_set": true,
    "last_login": "2026-04-13T18:00:00Z"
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

## ✏️ 13. Mise à Jour du Profil

**Endpoint** : `PATCH /api/v1/me`
**Auth** : Bearer Token requis
**Note** : Pour l'upload de la photo, utilisez un formulaire `multipart/form-data`. Si votre client HTTP ne supporte pas `PATCH` en `multipart`, utilisez `POST` avec le champ `_method = PATCH`.

**Body (JSON ou multipart/form-data) :**

| Champ        | Type   | Description                                                       |
| ------------ | ------ | ----------------------------------------------------------------- |
| `first_name` | string | (optionnel) Max 100 caractères.                                   |
| `last_name`  | string | (optionnel) Max 100 caractères.                                   |
| `phone`      | string | (optionnel) Max 20 caractères.                                    |
| `photo`      | File   | (optionnel) Image (jpeg, png, jpg, gif). Max 2Mo. Stockée sur R2. |

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Profil mis à jour avec succès",
  "data": {
    "first_name": "Jean-Marc",
    "last_name": "Dupont",
    "email": "jean@exemple.com",
    "phone": "+237699888888",
    "photo_url": "avatars/votre-photo.jpg"
  }
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "phone": ["Le numéro de téléphone est invalide."]
  }
}
```

---

## 🔒 14. Changement de Mot de Passe

**Endpoint** : `PATCH /api/v1/me/password`
**Auth** : Bearer Token requis

**Body :**

```json
{
  "old_password": "ancienMotDePasse",
  "new_password": "nouveauMotDePasse123",
  "new_password_confirmation": "nouveauMotDePasse123"
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Mot de passe mis à jour avec succès",
  "data": null
}
```

**Réponse 400 — Ancien mot de passe incorrect :**

```json
{
  "status": 400,
  "message": "L'ancien mot de passe est incorrect",
  "data": null
}
```

**Réponse 422 — Données invalides :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "new_password": ["Les mots de passe ne correspondent pas."]
  }
}
```

---

## 🔢 15. Configurer le PIN

**Endpoint** : `POST /api/v1/me/pin/setup`
**Auth** : Bearer Token requis
**Rôle requis** : Tous sauf `CLIENT` (`VET`, `SUPPLIER`, etc.)
**Description** : Permet à un professionnel de configurer son code PIN pour un accès rapide aux modules financiers.

**Body :**

```json
{
  "pin_code": "1234",
  "pin_code_confirmation": "1234"
}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Code PIN configuré avec succès",
  "data": null
}
```

**Réponse 422 — PIN invalide :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "pin_code": ["Le code PIN doit contenir exactement 4 chiffres."]
  }
}
```

---

## 🔓 16. Vérifier le PIN

**Endpoint** : `POST /api/v1/me/pin/verify`
**Auth** : Bearer Token requis
**Description** : Valide le PIN. Retourne un token de session valable 30 minutes pour accéder aux modules sensibles.

**Body :**

```json
{
  "pin_code": "1234"
}
```

**Réponse 200 — PIN valide :**

```json
{
  "status": 200,
  "message": "Code PIN validé",
  "data": {
    "pin_session_token": "pin_sess_abcdefgh123",
    "expires_in": 1800
  }
}
```

**Réponse 403 — PIN incorrect :**

```json
{
  "status": 403,
  "message": "Code PIN incorrect",
  "data": null
}
```

---

## 🛠️ 17. Activation Fournisseur (Super Admin)

**Endpoint** : `PATCH /api/v1/admin/suppliers/{id}/activate`
**Auth** : Bearer Token requis — Rôle `SUPER_ADMIN` uniquement

**Body :**

```json
{}
```

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Fournisseur activé avec succès.",
  "data": {
    "supplier": {
      "id": "uuid-supplier-xxx",
      "name": "VetSupplies SA",
      "status": "ACTIVE"
    },
    "license": {
      "plan": "SILVER",
      "status": "ACTIVE",
      "expires": "2027-04-14"
    }
  }
}
```

> **Note** : L'activation crée automatiquement une licence fournisseur Silver valable 1 an.

**Réponse 403 — Accès refusé :**

```json
{
  "status": 403,
  "message": "Accès refusé. Vous n'avez pas les permissions nécessaires.",
  "data": null
}
```

**Réponse 404 — Fournisseur introuvable :**

```json
{
  "status": 404,
  "message": "Fournisseur introuvable pour l'id : [uuid-xxx]",
  "data": null
}
```

**Réponse 422 — Fournisseur déjà actif :**

```json
{
  "status": 422,
  "message": "Ce fournisseur est déjà actif.",
  "data": null
}
```

---

## 👥 18. Gestion du Staff Clinique

> **Rôle requis** : `VET` uniquement.

### Statuts possibles du staff :

| Statut      | Description                                                                    |
| ----------- | ------------------------------------------------------------------------------ |
| `ACTIVE`    | Le membre est actif et peut se connecter à la clinique.                        |
| `SUSPENDED` | L'accès a été révoqué par le vétérinaire. Le membre ne peut plus se connecter. |

---

### 18.1 Lister le Staff

**Endpoint** : `GET /api/v1/clinic/staff`
**Auth** : Bearer Token requis — Rôle `VET`
**Query Params** :

- `status` (optionnel) : `active`, `inactive`, `all`. Par défaut : `all`.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Liste du personnel de la clinique.",
  "data": {
    "staff": [
      {
        "id": "uuid-staff-xxx",
        "first_name": "Marie",
        "last_name": "Dupont",
        "email": "marie.dupont@clinique.com",
        "phone": "+237699000000",
        "role": "SELLER",
        "status": "ACTIVE",
        "created_at": "2026-04-14T18:00:00Z",
        "deleted_at": null
      }
    ]
  }
}
```

---

### 18.2 Inviter un Membre du Staff

**Endpoint** : `POST /api/v1/clinic/staff`
**Auth** : Bearer Token requis — Rôle `VET`
**Description** : Crée un compte pour un employé de la clinique (Vendeur ou Superviseur).

**Body :**

```json
{
  "first_name": "Marie",
  "last_name": "Dupont",
  "email": "marie.dupont@clinique.com",
  "phone": "+237699000000",
  "role": "SELLER"
}
```

| Champ      | Type   | Requis | Valeurs acceptées      |
| ---------- | ------ | ------ | ---------------------- |
| first_name | string | Oui    | —                      |
| last_name  | string | Oui    | —                      |
| email      | string | Oui    | Email unique           |
| phone      | string | Non    | —                      |
| role       | string | Oui    | `SELLER`, `SUPERVISOR` |

**Réponse 201 :**

```json
{
  "status": 201,
  "message": "Membre du staff ajouté avec succès.",
  "data": {
    "staff": {
      "id": "uuid-staff-xxx",
      "first_name": "Marie",
      "last_name": "Dupont",
      "email": "marie.dupont@clinique.com",
      "role": "SELLER",
      "status": "ACTIVE"
    }
  }
}
```

**Réponse 422 — Email déjà utilisé :**

```json
{
  "status": 422,
  "message": "Les données fournies sont invalides",
  "errors": {
    "email": ["L'email est déjà utilisé."]
  }
}
```

---

### 18.3 Révoquer un Membre du Staff

**Endpoint** : `DELETE /api/v1/clinic/staff/{id}`
**Auth** : Bearer Token requis — Rôle `VET`
**Description** : Supprime (soft delete) l'accès d'un employé à la clinique. Son statut passe automatiquement à `SUSPENDED`.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Accès du membre révoqué avec succès.",
  "data": null
}
```

**Réponse 404 — Staff introuvable :**

```json
{
  "status": 404,
  "message": "Membre du staff introuvable dans votre clinique.",
  "data": null
}
```

---

### 18.4 Réactiver un Membre du Staff

**Endpoint** : `PATCH /api/v1/clinic/staff/{id}/reactivate`
**Auth** : Bearer Token requis — Rôle `VET`
**Description** : Restaure l'accès d'un employé précédemment révoqué. Son statut repasse à `ACTIVE`.

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Membre du staff réactivé avec succès.",
  "data": {
    "staff": {
      "id": "uuid-staff-xxx",
      "first_name": "Marie",
      "last_name": "Dupont",
      "status": "ACTIVE"
    }
  }
}
```

**Réponse 404 — Staff introuvable :**

```json
{
  "status": 404,
  "message": "Membre du staff introuvable dans votre clinique.",
  "data": null
}
```

---

## 📄 19. Gestion des Documents (Vétérinaire)

> **Rôle requis** : `VET` uniquement.

### 19.1 Uploader un Document

**Endpoint** : `POST /api/v1/onboarding/documents`
**Auth** : Bearer Token requis — Rôle `VET`
**Content-Type** : `multipart/form-data`

**Body :**

| Champ    | Type   | Requis | Description                         |
| -------- | ------ | ------ | ----------------------------------- |
| type     | string | Oui    | `DIPLOMA` ou `PROFESSIONAL_LICENSE` |
| document | file   | Oui    | Fichier (pdf, jpg, png, docx).      |

**Limites de taille :**

- Images (`jpg`, `png`) : **512 Ko** maximum.
- Autres (`pdf`, `docx`) : **2 Mo** maximum.

**Réponse 201 :**

```json
{
  "status": 201,
  "message": "Document uploadé avec succès.",
  "data": {
    "id": "uuid-doc-xxx",
    "type": "DIPLOMA",
    "file_url": "clinics/uuid-clinic/documents/filename.pdf",
    "uploaded_at": "2026-04-14T19:00:00Z"
  }
}
```

> **Note** : Le `file_url` retourné est le chemin relatif dans le bucket Cloudflare R2. Le frontend doit le concaténer avec l'URL de base du bucket.

---

### 19.2 Lister mes Documents

**Endpoint** : `GET /api/v1/onboarding/documents`
**Auth** : Bearer Token requis — Rôle `VET`

**Réponse 200 :**

```json
{
  "status": 200,
  "message": "Documents récupérés avec succès.",
  "data": {
    "documents": [
      {
        "id": "uuid-doc-xxx",
        "type": "DIPLOMA",
        "file_url": "clinics/uuid-clinic/documents/filename.pdf",
        "uploaded_at": "2026-04-14T19:00:00Z"
      }
    ]
  }
}
```

---

## 🏥 20. Gestion des Clients de la Clinique

> **Rôle requis** : `VET` uniquement.

### 20.1 Créer un Client Fictif (Non abonné)

**Endpoint** : `POST /api/v1/clinic/clients/fictive`
**Auth** : Bearer Token requis — Rôle `VET`
**Description** : Permet au vétérinaire de créer un compte client "fictif" (`is_fictive_user = true`) pour un propriétaire qui ne souhaite pas créer de compte, afin de gérer ses animaux localement au sein de la clinique. Abonne automatiquement ce client à la clinique.

**Body :**

```json
{
  "first_name": "Jean",
  "last_name": "Dupont",
  "email": "jean.dupont.fictif@example.com",
  "phone": "0601020304"
}
```

| Champ      | Type   | Requis | Description                                   |
| ---------- | ------ | ------ | --------------------------------------------- |
| first_name | string | Oui    | Prénom du client.                             |
| last_name  | string | Oui    | Nom du client.                                |
| email      | string | Oui    | Email (doit être unique dans tout le système) |
| phone      | string | Non    | Numéro de téléphone.                          |

**Réponse 201 :**

```json
{
  "status": 201,
  "message": "Client fictif créé avec succès.",
  "data": {
    "id": "uuid-client-xxx",
    "first_name": "Jean",
    "last_name": "Dupont",
    "email": "jean.dupont.fictif@example.com",
    "phone": "0601020304",
    "role": "CLIENT",
    "status": "ACTIVE",
    "clinic_id": "uuid-clinic-xxx",
    "is_fictive_user": true,
    "is_email_verified": true,
    "is_setup_completed": true,
    "created_at": "2026-04-14T18:00:00Z"
  }
}
```

**Réponse 422 — Email déjà utilisé :**

```json
{
  "status": 422,
  "message": "Un utilisateur avec cet email existe déjà.",
  "data": null
}
```
