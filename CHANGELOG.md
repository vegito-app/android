# Changelog

All notable changes to this project will be documented in this file. See [standard-version](https://github.com/conventional-changelog/standard-version) for commit guidelines.

### [0.0.1](https://github.com/vegito-app/android/compare/v0.0.0...v0.0.1) (2026-12-20)


### Features

* **docker:** ajouter des fichiers docker-helpers.mk et docker.mk pour la gestion des helpers Docker ([5297e75](https://github.com/vegito-app/android/commit/5297e75facd702a0dba98d880bd950f2ccab3151))
* **docker:** ajouter des groupes de cibles pour les builds vegito-release et vegito-release-ci ([773ef8e](https://github.com/vegito-app/android/commit/773ef8e495d01a0840ae4f44247a0ff3437e090f))
* **emulator:** ajouter le contexte VEGITO_DOCKER_DEBIAN_DESKTOP_X pour les cibles de l'émulateur Android ([e2f7fa3](https://github.com/vegito-app/android/commit/e2f7fa3ac130cf443ae93779fe66318afaca2011))
* **workflows:** ajouter des workflows pour la publication Android et la gestion des versions ([5d09ca1](https://github.com/vegito-app/android/commit/5d09ca13ed7d9ea60ff447215be2b42b2964f7cf))


### Bug Fixes

* **docker:** corriger la définition de l'utilisateur non root et mettre à jour les chemins dans les Dockerfiles ([5520c19](https://github.com/vegito-app/android/commit/5520c19d23db8cd2384d8a6f3ffc5c1ed0417f0b))
* **release:** publish standalone images under vegito-android and restore Bake metadata ([ee7cb1a](https://github.com/vegito-app/android/commit/ee7cb1a10d57bfc034f4100ec1eb68f2d84ff54a))
* **studio:** corriger la définition de la variable LOCAL_ANDROID_STUDIO_DIR pour l'exporter correctement ([81262aa](https://github.com/vegito-app/android/commit/81262aa608e18bbb69af448d73abf581ca0e21c0))
