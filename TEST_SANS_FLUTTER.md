# 🌐 Test de l'application mobile sans Flutter

## 🎯 Objectif

Tester les fonctionnalités de l'application mobile ESSIVI sans installer Flutter, en utilisant les outils web disponibles.

## 📱 Méthode 1 : Test via navigateur web

### Simulateur mobile dans le navigateur

1. **Ouvrez votre navigateur** (Chrome, Firefox, Edge)
2. **Allez sur une page de test mobile** ou créez une page HTML simple
3. **Activez le mode développeur** (F12)
4. **Cliquez sur l'icône mobile** (📱) pour simuler un appareil mobile

### Test des API mobiles

Créons une page de test HTML pour simuler l'application :

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Test ESSIVI Mobile</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 400px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .form-group {
            margin-bottom: 15px;
        }
        label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }
        input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            box-sizing: border-box;
        }
        button {
            width: 100%;
            padding: 12px;
            background-color: #2196F3;
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            cursor: pointer;
        }
        button:hover {
            background-color: #1976D2;
        }
        .result {
            margin-top: 20px;
            padding: 15px;
            border-radius: 5px;
            white-space: pre-wrap;
            font-family: monospace;
            font-size: 12px;
        }
        .success {
            background-color: #d4edda;
            border: 1px solid #c3e6cb;
            color: #155724;
        }
        .error {
            background-color: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>📱 Test ESSIVI Mobile</h1>
        
        <div class="form-group">
            <label for="phone">Téléphone:</label>
            <input type="text" id="phone" value="+22870123456" placeholder="+228XXXXXXXX">
        </div>
        
        <div class="form-group">
            <label for="password">Mot de passe:</label>
            <input type="password" id="password" value="Marco2025!" placeholder="Mot de passe">
        </div>
        
        <button onclick="testMobileLogin()">🔐 Tester la connexion</button>
        <button onclick="testApiHealth()" style="margin-top: 10px; background-color: #4CAF50;">🌐 Tester l'API</button>
        
        <div id="results"></div>
    </div>

    <script>
        const API_BASE_URL = 'http://192.168.86.24:5000/api';
        
        function log(message, type = 'info') {
            const results = document.getElementById('results');
            const div = document.createElement('div');
            div.className = `result ${type}`;
            div.textContent = `[${new Date().toLocaleTimeString()}] ${message}`;
            results.appendChild(div);
            results.scrollTop = results.scrollHeight;
        }
        
        async function testApiHealth() {
            log('🔍 Test de santé de l\'API...');
            
            try {
                const response = await fetch(`${API_BASE_URL}/mobile/version`);
                if (response.ok) {
                    const data = await response.json();
                    log(`✅ API accessible - Version: ${data.api_version}`, 'success');
                    log(`📱 Support mobile: ${data.mobile_support}`, 'success');
                } else {
                    log(`❌ API erreur: ${response.status}`, 'error');
                }
            } catch (error) {
                log(`❌ Erreur connexion API: ${error.message}`, 'error');
            }
        }
        
        async function testMobileLogin() {
            const phone = document.getElementById('phone').value;
            const password = document.getElementById('password').value;
            
            if (!phone || !password) {
                log('❌ Veuillez remplir tous les champs', 'error');
                return;
            }
            
            log('🔐 Test de connexion mobile...');
            
            try {
                // Étape 1: Validation de l'agent
                log('1️⃣ Validation de l\'agent...');
                const validateResponse = await fetch(`${API_BASE_URL}/mobile/validate-agent`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ phone })
                });
                
                if (validateResponse.ok) {
                    const validateData = await validateResponse.json();
                    if (validateData.valid) {
                        const userInfo = validateData.user_info;
                        log(`✅ Agent validé: ${userInfo.name} (${userInfo.employee_code})`, 'success');
                    } else {
                        log('❌ Agent non valide', 'error');
                        return;
                    }
                } else {
                    log(`❌ Erreur validation: ${validateResponse.status}`, 'error');
                    return;
                }
                
                // Étape 2: Connexion
                log('2️⃣ Connexion avec identifiants...');
                const loginResponse = await fetch(`${API_BASE_URL}/auth/login`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ phone, password })
                });
                
                if (loginResponse.ok) {
                    const loginData = await loginResponse.json();
                    log('✅ Connexion réussie', 'success');
                    
                    if (loginData.otp) {
                        log(`🔑 Code OTP (mode debug): ${loginData.otp}`, 'success');
                        
                        // Étape 3: Vérification OTP automatique
                        log('3️⃣ Vérification OTP...');
                        const otpResponse = await fetch(`${API_BASE_URL}/auth/verify-login-otp`, {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ phone, otp: loginData.otp })
                        });
                        
                        if (otpResponse.ok) {
                            const otpData = await otpResponse.json();
                            const user = otpData.user;
                            const token = otpData.access_token;
                            
                            log('✅ Vérification OTP réussie', 'success');
                            log(`👤 Connecté: ${user.first_name} ${user.last_name}`, 'success');
                            log(`🔑 Rôle: ${user.role}`, 'success');
                            
                            // Étape 4: Test des routes mobiles
                            await testMobileRoutes(token);
                        } else {
                            log(`❌ Erreur OTP: ${otpResponse.status}`, 'error');
                        }
                    } else {
                        log('⚠️ OTP non exposé (normal en production)', 'success');
                    }
                } else {
                    const errorData = await loginResponse.json();
                    log(`❌ Erreur connexion: ${errorData.error}`, 'error');
                }
                
            } catch (error) {
                log(`❌ Erreur: ${error.message}`, 'error');
            }
        }
        
        async function testMobileRoutes(token) {
            log('4️⃣ Test des routes mobiles...');
            
            const headers = {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json'
            };
            
            // Test profil mobile
            try {
                const profileResponse = await fetch(`${API_BASE_URL}/mobile/auth/profile`, { headers });
                if (profileResponse.ok) {
                    const profileData = await profileResponse.json();
                    const livreur = profileData.livreur;
                    log(`✅ Profil mobile accessible`, 'success');
                    log(`🆔 Code employé: ${livreur.employee_code}`, 'success');
                } else {
                    log(`❌ Erreur profil mobile: ${profileResponse.status}`, 'error');
                }
            } catch (error) {
                log(`❌ Erreur profil: ${error.message}`, 'error');
            }
            
            // Test ping
            try {
                const pingResponse = await fetch(`${API_BASE_URL}/mobile/ping`, { headers });
                if (pingResponse.ok) {
                    log('✅ Ping mobile réussi', 'success');
                } else {
                    log(`❌ Erreur ping: ${pingResponse.status}`, 'error');
                }
            } catch (error) {
                log(`❌ Erreur ping: ${error.message}`, 'error');
            }
            
            // Test statistiques
            try {
                const statsResponse = await fetch(`${API_BASE_URL}/mobile/stats/dashboard`, { headers });
                if (statsResponse.ok) {
                    const statsData = await statsResponse.json();
                    log('✅ Statistiques accessibles', 'success');
                    log(`📊 Données: ${JSON.stringify(statsData.user_info)}`, 'success');
                } else {
                    log(`❌ Erreur statistiques: ${statsResponse.status}`, 'error');
                }
            } catch (error) {
                log(`❌ Erreur stats: ${error.message}`, 'error');
            }
            
            log('🎉 Test mobile terminé!', 'success');
        }
        
        // Test automatique au chargement
        window.addEventListener('load', () => {
            log('📱 Simulateur mobile ESSIVI chargé');
            testApiHealth();
        });
    </script>
</body>
</html>
```

## 📱 Méthode 2 : Test avec des outils en ligne

### Simulateurs mobiles en ligne

1. **BrowserStack** - https://www.browserstack.com/
2. **LambdaTest** - https://www.lambdatest.com/
3. **Sauce Labs** - https://saucelabs.com/

### Test des API avec Postman

1. **Téléchargez Postman** - https://www.postman.com/
2. **Importez la collection ESSIVI** (créez les requêtes suivantes) :

```json
{
  "info": {
    "name": "ESSIVI Mobile API",
    "description": "Tests pour l'API mobile ESSIVI"
  },
  "item": [
    {
      "name": "Version API",
      "request": {
        "method": "GET",
        "url": "http://192.168.86.24:5000/api/mobile/version"
      }
    },
    {
      "name": "Validation Agent",
      "request": {
        "method": "POST",
        "url": "http://192.168.86.24:5000/api/mobile/validate-agent",
        "body": {
          "mode": "raw",
          "raw": "{\"phone\": \"+22870123456\"}"
        }
      }
    },
    {
      "name": "Connexion",
      "request": {
        "method": "POST",
        "url": "http://192.168.86.24:5000/api/auth/login",
        "body": {
          "mode": "raw",
          "raw": "{\"phone\": \"+22870123456\", \"password\": \"Marco2025!\"}"
        }
      }
    }
  ]
}
```

## 🧪 Méthode 3 : Test avec curl

### Tests en ligne de commande

```bash
# Test de version
curl -X GET http://192.168.86.24:5000/api/mobile/version

# Test de validation d'agent
curl -X POST http://192.168.86.24:5000/api/mobile/validate-agent \
  -H "Content-Type: application/json" \
  -d '{"phone": "+22870123456"}'

# Test de connexion
curl -X POST http://192.168.86.24:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"phone": "+22870123456", "password": "Marco2025!"}'
```

## 📊 Résultats attendus

### Test de validation réussi
```json
{
  "valid": true,
  "user_info": {
    "name": "Marco Labour",
    "role": "livreur",
    "employee_code": "LIV-000002",
    "is_verified": true
  }
}
```

### Test de connexion réussi
```json
{
  "message": "Code OTP envoyé par SMS et Email",
  "identifier": "+22870123456",
  "expires_in_minutes": 10,
  "otp": "123456",
  "phone": "+22870123456",
  "email": "marco.labour@essivi.com"
}
```

## 🎯 Avantages de cette méthode

- ✅ **Pas d'installation** Flutter requise
- ✅ **Test rapide** des API mobiles
- ✅ **Débogage facile** avec les outils navigateur
- ✅ **Compatible** avec tous les OS
- ✅ **Simulation** des fonctionnalités mobiles

## 🔄 Prochaines étapes

Une fois les tests web réussis :

1. **Installez Flutter** pour l'application native
2. **Testez sur émulateur** Android/iOS
3. **Déployez sur appareil** physique
4. **Formez les agents** à l'utilisation

---

**🎯 Objectif :** Valider les fonctionnalités mobiles sans Flutter  
**✅ Test de réussite :** Connexion Marco Labour via navigateur web