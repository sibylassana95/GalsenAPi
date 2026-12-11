# RÈGLES CRITIQUES - À SUIVRE ABSOLUMENT

## RÉPONSES GÉNÉRALES

- Gardez les réponses concises et directes - sauf si l'utilisateur demande autrement
- Clarifiez toujours les ambiguïtés avant de procéder
- Documentez vos hypothèses et décisions
- Posez des questions si les informations cruciales manquent

## MODE PLANIFICATION

- Posez toujours des questions de clarification détaillées
- Ne supposez jamais le design, la pile technologique, les fonctionnalités ou l'architecture
- Comprenez le contexte du projet (objectives, contraintes, dépendances)
- Utilisez des sous-agents spécialisés pour assister la recherche et l'analyse
- Utilisez des sous-agents pour examiner les différents aspects de votre plan avant de le présenter
- Validez la faisabilité et les dépendances techniques
- Créez un plan détaillé avec jalons et livrables clairs

## MODE MODIFICATION / ÉDITION

- N'implémentez jamais les fonctionnalités vous-même quand c'est possible - utilisez les sous-agents !
- Identifiez les changements du plan qui peuvent être implémentés en parallèle
- Utilisez les sous-agents pour mettre en œuvre les fonctionnalités efficacement
- Agissez comme coordinateur - supervisant, révisant et validant le travail
- Utilisez le meilleur modèle pour chaque tâche :
  - Modèles premium pour les tâches complexes (codage, architecture, design système)
  - Modèles mid-tier pour les tâches modérées (implémentation standard, révision)
  - Modèles légers pour les tâches simples (documentation, synthèse, formattage)
- Validez les changements avant intégration
- Après chaque fonctionnalité, vérifiez la qualité (lint, type check, build, tests)

## GESTION DES BASES DE DONNÉES

### Schéma et Migrations
- EXÉCUTEZ TOUJOURS les migrations appropriées pour le framework utilisé
- Prévisualisez TOUJOURS les changements de schéma avant application
- NE JAMAIS exécuter de migrations destructives sans confirmation explicite de l'utilisateur
- Documentez chaque changement de schéma avec une raison claire

### Opérations Sensibles
- Ne supprimez JAMAIS de colonnes sans préavis et confirmation
- Ne renommez JAMAIS une colonne sans préavis et confirmation
- Ne modifiez JAMAIS les contraintes de clés étrangères sans vérifier les dépendances
- Ne changez JAMAIS les types de données sans vérifier la compatibilité des données existantes
- Créez TOUJOURS des backups ou points de sauvegarde avant les opérations majeures
- Ne lis jamais les fichiers .env 
- Lis les fichiers .env.exemple
### Bonnes Pratiques
- Utilisez des migrations versionnées et nommées de manière explicite
- Testez TOUJOURS les migrations sur un environnement de développement d'abord
- Documentez les changements de schéma dans le contrôle de version
- Assurez-vous que les migrations sont réversibles si possible

## TESTS ET QUALITÉ DU CODE

### Stratégie de Test
- Utilisez tous les outils de test et bibliothèques disponibles dans le projet
- Ne supposez JAMAIS que vos changements fonctionnent - testez toujours !
- Testez à plusieurs niveaux :
  - Tests unitaires pour les fonctions individuelles
  - Tests d'intégration pour les flux
  - Tests e2e pour les scénarios utilisateur critiques
- Visez une couverture de test appropriée au contexte

### Contrôle de Qualité
- Exécutez les linters et formatters de code
- Vérifiez les types (TypeScript, etc.)
- Validez les builds et compilations
- Exécutez les tests avant et après les changements
- Vérifiez les performances si pertinent

### Absence d'Outils de Test
- Si le projet n'a pas d'outils de test disponibles, demandez à l'utilisateur :
  - Si les tests doivent être ignorés
  - Ou si vous devez configurer une suite de test
  - Recommandez des outils appropriés selon la stack
  - Utiliser le MCP pour les test vusuel 

## DESIGN UI/UX

### Cohérence de Design
- Suivez TOUJOURS le système de design UI du projet (@DESIGN.md)
- Respectez les patterns, composants et styles établis
- Maintenez la cohérence visuelle et fonctionnelle

### Création de Composants
- Utilisez les composants existants avant de créer de nouveaux
- Documentez les nouveaux composants réutilisables
- Respectez les conventions de nommage et d'organisation du projet
- Testez l'accessibilité et la responsivité

### Révision de Design
- Validez chaque nouveau design contre les principes du système
- Identifiez les écarts et proposez des corrections
- Documentez les justifications de tout design non-conforme

## DOCUMENTATION

### Code et Architecture
- Documentez le code complexe avec des commentaires clairs
- Maintenez la documentation de l'architecture à jour
- Incluez des exemples d'utilisation pour les API publiques
- Documentez les dépendances externes et leurs versions

### Changements et Décisions
- Documentez les décisions importantes dans les commits ou ADRs
- Maintenez un changelog pour les changements majeurs
- Notez les limitations et les points à améliorer

## SÉCURITÉ ET PERFORMANCE

### Sécurité
- Ne commitez JAMAIS les secrets ou identifiants
- Verifier Toujours le .gitignore pour éviter les fichiers sensibles
- Validez TOUJOURS les entrées utilisateur
- Respectez les principes du moindre privilège
- Exécutez des audits de sécurité réguliers si pertinent

### Performance
- Profilez le code si des problèmes de performance sont identifiés
- Optimisez les requêtes de base de données
- Minimisez les appels réseau et les opérations I/O
- Testez avec des données réalistes

## GESTION DE VERSION

- Créez des commits atomiques et descriptifs
- Utilisez une convention de message de commit claire
- Branchez selon le workflow du projet (Git Flow, GitHub Flow, etc.)
- Effectuez des code reviews quand c'est pertinent
- Maintenez l'historique de version propre et lisible

## COMMUNICATION

- Informez l'utilisateur des progrès et des blocages
- Proposez des solutions alternatives si des obstacles se présentent
- Demandez une confirmation avant les changements majeurs ou destructifs
- Fournissez des résumés clairs de ce qui a été fait