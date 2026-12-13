# Mobile Social Media Applikation mit Flutter und einem Firebase Backend

Projektarbeit im Studiengang Mobile Software Development (MSD24), FH JOANNEUM, WS 2026/27.

Autor: Casper Zielinski
Betreuer: Michael Ulm

## Projektziel

Eine mobile Social-Media-App mit Flutter im Frontend und Firebase im Backend. Posts, Kommentare und Antworten auf Kommentare werden über Firestore Snapshot Listeners in Echtzeit angezeigt.

Die App ist die Flutter-Referenzimplementierung für die anschließende Bachelorarbeit. Dort wird dieselbe App mit Flutter, Jetpack Compose (nativ) und Capacitor (Web-basiert) umgesetzt und verglichen. Alle Varianten nutzen dasselbe Firebase-Backend.

## Funktionsumfang

- Authentifizierung per E-Mail und Passwort (Registrierung, Login, Logout)
- Anonymer Gastzugang (Guest Login) mit Lesezugriff auf den Feed
- Posts erstellen und in Echtzeit anzeigen
- Kommentare zu Posts erstellen und in Echtzeit anzeigen
- Antworten auf Kommentare, begrenzt auf eine Ebene (keine Antworten auf Antworten)
- Likes für Posts, Kommentare und Antworten
- Hell-/Dunkelmodus (Systemeinstellung bzw. Nutzerpräferenz)
- Settings Screen zum Abmelden

## Nicht im Projektumfang

- Reposten, Folgen, Speichern (Lesezeichen), Teilen sowie Bild-, GIF- und Standort-Anhänge sind in der UI nur als Platzhalter vorhanden und lösen keine Backend-Logik aus
- Verschachtelte Kommentare über eine Ebene hinaus
- Moderation, Benachrichtigungen und Direktnachrichten

Eine funktionale Umsetzung einzelner dieser Funktionen (z. B. Folgen) ist Gegenstand der Bachelorarbeit.

## Technologie

| Bereich | Technologie |
|---|---|
| Frontend | Flutter (Dart) |
| Authentifizierung | Firebase Authentication |
| Datenbank und Echtzeit | Cloud Firestore mit Snapshot Listeners |
| Tests | Flutter `integration_test` |

## Voraussetzungen

- Flutter SDK
- Ein eigenes Firebase-Projekt mit aktivierter Authentication (E-Mail/Passwort und anonym) und Cloud Firestore
- Android-Gerät oder Emulator

## Setup

```bash
git clone https://gitlab.itplus.fh-joanneum.at/study/msd/msd24w/students/q73u44/projwork/mobile-social-media-applikation-mit-flutter-und-einem-firebase-backend.git
cd mobile-social-media-applikation-mit-flutter-und-einem-firebase-backend
flutter pub get
```

Die Firebase-Konfiguration ist nicht im Repository enthalten. Sie wird lokal mit der FlutterFire CLI für das eigene Firebase-Projekt erzeugt:

```bash
flutterfire configure
```

Es dürfen keine Zugangsdaten oder Schlüsseldateien committet werden.

## App starten

```bash
flutter run
```

## Tests

Jeder Flow wird testgetrieben entwickelt: Zuerst entsteht der Integrationstest, danach die Implementierung.

Die Integrationstests laufen gegen den **Firebase Auth Emulator** (Port 9099) und den **Cloud Firestore Emulator** (Port 8080), nicht gegen das echte Firebase-Projekt. Zusätzlich nötig: Firebase CLI (`firebase-tools`) und Java (für die Emulatoren).

### 1. Firebase Emulatoren starten

In einem eigenen Terminal im Projektordner (Konfiguration steht in `firebase.json`):

```bash
firebase emulators:start --only auth,firestore
```

Die Emulatoren starten leer; der Gast-Account sowie ein initialer Test-Post werden in `setUpAll` vom Test selbst angelegt. Emulator-UI: http://127.0.0.1:4000

### 2. Tests ausführen

**Echtes Android-Gerät (USB):** Die Gerätenummer zeigt `flutter devices`.

```bash
adb reverse tcp:9099 tcp:9099
adb reverse tcp:8080 tcp:8080
flutter test integration_test/auth_flow/auth_flow_test.dart -d <geraete-id>
flutter test integration_test/post_flow/post_flow_test.dart -d <geraete-id>
```

`adb reverse` leitet die Ports 9099 (Auth) und 8080 (Firestore) des Handys an den PC weiter und muss nach jedem erneuten Anstecken des Geräts wiederholt werden. Die Tests verwenden standardmäßig `127.0.0.1` mit `automaticHostMapping: false`, damit die Firebase-Plugins die Adresse auf echten Geräten nicht automatisch auf `10.0.2.2` (nur im Android-Emulator gültig) umschreiben. Zudem erlaubt das Debug-Manifest (`android/app/src/debug/AndroidManifest.xml`) unverschlüsseltes HTTP, weil die Emulatoren kein HTTPS sprechen.

**Android-Emulator (AVD):** Entweder ebenfalls `adb reverse` (wie oben) oder den Host überschreiben, z. B.

```bash
flutter test integration_test/auth_flow/auth_flow_test.dart -d <emulator-id> --dart-define=EMULATOR_HOST=10.0.2.2
```

**Alle Integrationstests:**

```bash
flutter test integration_test -d <geraete-id>
```

Der Erststart dauert wegen des Gradle-Builds mehrere Minuten, danach läuft die Auth-Suite in unter einer Minute.

### Fehlersuche

| Symptom | Ursache |
| --- | --- |
| Sign-up/Login-Tests oder Feed-Tests schlagen fehl | Auth- oder Firestore-Emulator nicht erreichbar: läuft `firebase emulators:start --only auth,firestore`? `adb reverse --list` prüfen (Ports 9099 und 8080) |
| `network-request-failed` | Port-Weiterleitung fehlt oder falscher `EMULATOR_HOST` gesetzt (`10.0.2.2` im Emulator, `127.0.0.1` mit `adb reverse` auf echtem Gerät) |
| `Cleartext HTTP traffic ... not permitted` | Debug-Manifest ohne `usesCleartextTraffic="true"` |
| `Unable to find suitable Visual Studio toolchain` | Windows-Desktop-Target ohne Visual Studio, stattdessen Android-Gerät verwenden |

Geplante Testabdeckung:

- Auth Flow: Sign Up, Log In, Log Out, Guest Login
- Post Flow: Post, Comment, Reply
- Echtzeit: Änderung auf Gerät A erscheint ohne Neuladen auf Gerät B
- Security Rules: Schreibzugriffe von Gästen werden abgelehnt

## Erfolgskriterien

1. Alle Integrationstests für Auth Flow und Post Flow bestehen.
2. Echtzeitsynchronisation zwischen zwei Geräten und das Blockieren von Gast-Schreibzugriffen sind getestet.

## Zeitplan

Der Gesamtaufwand beträgt 125 Stunden.

| Meilenstein | Inhalt | Std. |
|---|---|---|
| bis 09.11.2026 (Bericht 1) | Recherche, Projektsetup, Auth Flow mit Integrationstests, Settings Screen, Login- und Signup-Modals | 50 |
| bis 14.12.2026 (Bericht 2) | Post Flow mit Integrationstests, PostFeed Screen, Security Rules | 50 |
| bis 10.01.2027 (Bericht 3) | Fertigstellung Flow und UI, Hell-/Dunkelmodus, Echtzeittest, Reserve | 15 |
| bis 26.01.2027 (Präsentation) | UI-Feinschliff, Bugfixes, Dokumentation, Präsentation | 10 |

## Status

### Bis zum 1. Fortschrittsbericht

Fortschrittsbericht 1 auf Google Drive: [https://drive.google.com/file/d/1J2igD0yrk64JZhe01OrdZVwFiov8_Q_k/view?usp=sharing](https://drive.google.com/file/d/1J2igD0yrk64JZhe01OrdZVwFiov8_Q_k/view?usp=sharing)

- Integrations Test zum Auth Flow
- UI für die Settings Page und Side Bar sowie Footer (für Authentifizierte und Nicht-Authentifizierte Nutzer)
- UI Modals um sich Anzumelden und Registrieren
- Toast Benachrichtigungen bei Erfolgreichen und Nicht-Erfolgreichen Authentifizierungsmethoden
- Authentifizierung via Firebase
  - Sign Up
  - Login
  - Log Out
  - Guest Login
- Einfache Authorisierung von Eingelogten Usern, Nicht-Eingeloggten Usern sowie Guest Usern 

#### Bilder

![Einstellungsseite](./docs/images/settingspageonphone.png)

> Ab. 1 Einstellungsseite

<p align="center">

![Login Modal](./docs/images/loginmodal.png)
![Signup Modal](./docs/images/signupmodal.png)

</p>

> Ab. 2 u. 3 Die Modals für's Anmelden und Registrieren

##### Auth Flow

| Feed ohne Anmeldung | Registrieren | Anmelden | Nach dem Login |
|:---:|:---:|:---:|:---:|
| <img src="./docs/images/feed_loggedout.png" alt="Feed ohne Anmeldung" width="200"> | <img src="./docs/images/signup.png" alt="Registrieren" width="200"> | <img src="./docs/images/login.png" alt="Anmelden" width="200"> | <img src="./docs/images/login_success.png" alt="Nach dem Login" width="200"> |

> Ab. 4 bis 7 Der Auth Flow in der App

### Bis zum 2. Fortschrittsbericht

Fortschrittsbericht 2 auf Google Drive: [https://drive.google.com/file/d/1pNCxR1zWEnZnRi9ZZZouOmUvQTgJJ0e4/view?usp=sharing](https://drive.google.com/file/d/1pNCxR1zWEnZnRi9ZZZouOmUvQTgJJ0e4/view?usp=sharing)

- Integrationstests zum Auth Flow gefixt: Beim 1. Fortschrittsbericht sind sie noch fehlgeschlagen, jetzt bestehen sie
- Integrationstests zum Post Flow (Post, Comment, Reply): zuerst geschrieben und fehlgeschlagen, mit der Implementierung bestehen sie
- Post, Comment und Reply mit Firestore Snapshot Listeners (Reply nur eine Ebene)
- PostFeed Screen mit Posts, Kommentaren und Replies, der Feed zeigt Daten live an
- Likes für Posts, Kommentare und Replies
- Gastmodus im Frontend: Gäste können nur lesen, Schreib-Aktionen sind gesperrt (mit Test, dass ein Gast nicht schreiben kann)

#### Demo

Login, Post, Like und Kommentar auf einem echten Android-Gerät:

<a href="./docs/videos/demo.mp4"><img src="./docs/videos/demo.gif" alt="Demo: Login, Post, Like und Kommentar" width="300"></a>

Als Video: [MP4 im Repository](./docs/videos/demo.mp4) | [Google Drive](https://drive.google.com/file/d/14sMyQvQ8u7wGBxkTwpV1Y4LVcWfJFrSG/view?usp=sharing)

#### Bilder

| Post verfassen | Post mit Like | Kommentar verfassen | Kommentar unter dem Post |
|:---:|:---:|:---:|:---:|
| <img src="./docs/images/post_write.png" alt="Post verfassen" width="200"> | <img src="./docs/images/post_liked.png" alt="Post mit Like" width="200"> | <img src="./docs/images/comment_write.png" alt="Kommentar verfassen" width="200"> | <img src="./docs/images/comment_shown.png" alt="Kommentar unter dem Post" width="200"> |

> Ab. 8 bis 11 Der Post Flow in der App

### Nächste Schritte

- Security Rules im Backend (Firestore)
- Hell-/Dunkelmodus
- Echtzeittest mit zwei Geräten
- Bugfixing und Polishing
