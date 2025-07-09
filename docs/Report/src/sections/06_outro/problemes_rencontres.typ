= Obstacles rencontrés

Cette section met en évidence les principales difficultés rencontrées au cours du développement du système SLAM + YOLO. Elle n'a pas vocation à être exhaustive, mais vise à illustrer des points critiques qui ont ralenti ou compliqué la progression, afin d'en tirer des enseignements pour de futurs projets similaires. Les obstacles peuvent être regroupés en deux grandes catégories :

- Difficultés liées à l'usage ou l'adaptation d'implémentations existantes de SLAM
- Contraintes liées à la gestion du temps et des ressources

== Difficultés liées aux implémentations existantes de SLAM

L'un des choix initiaux du projet consistait à partir d'une base existante plutôt que de tout développer from scratch. Cela permettait en théorie de se concentrer sur le couplage avec YOLO et l'intégration des modules. Cependant, ce choix s'est rapidement révélé plus complexe qu'anticipé.

*Langage d'implémentation :*
De nombreuses bibliothèques SLAM performantes sont écrites en C++, avec une documentation limitée voire obsolète côté Python. Cela limite non seulement les alternatives viables en Python, mais rend également l'intégration plus risquée et chronophage, surtout lorsqu'on souhaite modifier ou comprendre le fonctionnement interne de la pipeline.

*Manque de reproductibilité :*
Certains projets n'indiquent pas explicitement leur environnement cible (OS, version de Python, versions de dépendances, etc.). Il a fallu plusieurs essais-erreurs pour découvrir que certaines implémentations nécessitaient, par exemple, une version précise de GCC (5.0) sous Ubuntu 16.04, ou encore Python 3.7 pour faire fonctionner certaines parties comme Pangolin.

*Compilation manuelle de librairies :*
Des dépendances comme Pangolin ou g2o n'existent pas toujours sous forme de paquets Python récents. Leur installation requiert parfois une compilation manuelle, ce qui suppose non seulement de connaître les outils de build (CMake, GCC, etc.), mais aussi de résoudre des incompatibilités entre versions.

> Par exemple, Pangolin nécessite un environnement très spécifique pour que ses bindings Python soient compilables. g2o, quant à lui, propose certaines fonctionnalités uniquement disponibles via compilation manuelle, à moins de passer par des contournements (installation via Conda + patch local).

== Contraintes liées à la gestion du temps

Les problèmes évoqués ci-dessus, ont représenté un coût temporel important. Cela a eu un effet domino sur le planning global du projet :

- Beaucoup de temps a été absorbé dans la configuration de l'environnement plutôt que dans l'implémentation des modules.
- L'absence d'automatisation dans les étapes de test (ex : script d'évaluation automatique, tests unitaires) a ralenti les itérations.
- La nature expérimentale de certaines briques (ex. : bundle adjustment, assignation YOLO - SLAM) impliquait une boucle essai-erreur difficilement compressible.

À posteriori, il aurait été plus stratégique d'investir davantage de temps dès le début pour isoler un pipeline SLAM opérationnel avant d'implémenter la logique d'intégration avec YOLO.