import Foundation

// Inhalt der Workflow-Hilfeseite (Nutzerwunsch, 2026-12-19, nach dem Vorbild
// von TrickCams Workflow-Seite — ohne Voice-Tagging): erklärt in einfacher
// Sprache den Aufnahme-Zyklus, Sammlungen/Tags und das Sichern. Nutzt dieselben
// Block-/Section-Typen und dieselben acht Sprachen wie HandbuchContent
// (dokumentierte Ausnahme von CLAUDE.md §5.1: eigener Sprachumschalter statt
// String-Katalog), nur eben ein eigener, kurzer Inhalt.
enum WorkflowContent {
    static let sections: [HandbuchSection] = [
        HandbuchSection(titleDE: "Aufnehmen und zuordnen", titleEN: "Capture and assign", titleES: "Capturar y asignar", titlePT: "Capturar e atribuir", titleFR: "Prendre et attribuer", titleIT: "Scattare e assegnare", titleNL: "Opnemen en toewijzen", titlePL: "Nagrywanie i przypisywanie", blocks: [
            .paragraph(
                de: "So läuft jede Aufnahme ab — der kürzeste Weg von der Kamera in den richtigen Ordner.",
                en: "This is how every capture works — the shortest path from the camera into the right folder.",
                es: "Así funciona cada captura: el camino más corto de la cámara a la carpeta correcta.",
                pt: "É assim que cada captura funciona — o caminho mais curto da câmera até a pasta certa.",
                fr: "Voici le déroulement de chaque prise de vue — le chemin le plus court de la caméra vers le bon dossier.",
                it: "Ecco come funziona ogni scatto — il percorso più breve dalla fotocamera alla cartella giusta.",
                nl: "Zo verloopt elke opname — de kortste weg van de camera naar de juiste map.",
                pl: "Tak przebiega każde nagranie — najkrótsza droga od aparatu do właściwego folderu."
            ),
            .bullets(de: [
                "**Sammlung wählen:** Ohne aktive Sammlung lässt sich nicht aufnehmen. Über das Plus-Symbol legst du eine neue Sammlung an (Name, optional Tags); bestehende aktivierst du in der Sammlungen-Übersicht über das Kamera-Symbol.",
                "**Aufnehmen:** Unten links zwischen Foto und Video wählen, dann den Auslöser tippen — ein Foto wird sofort aufgenommen, ein Video mit Start und Stopp.",
                "**Zuordnen:** Nach jeder Aufnahme öffnet sich das Zuordnungs-Panel. Ein Tap auf einen Tag, und die Datei liegt im richtigen Ordner — das Panel schließt sich von selbst.",
                "**Weiter aufnehmen:** Eine neue Aufnahme klappt das Panel automatisch ein. Nicht zugeordnete Aufnahmen warten unter „Nicht zugeordnet“ und lassen sich später in der Galerie zuordnen."
            ], en: [
                "**Choose a collection:** Without an active collection you can't record. Create a new one with the plus icon (name, optionally tags); activate an existing one in the collections overview with the camera icon.",
                "**Capture:** Choose between photo and video at the bottom left, then tap the shutter — a photo is taken immediately, a video starts and stops.",
                "**Assign:** After every capture the assignment panel opens. One tap on a tag and the file is in the right folder — the panel closes by itself.",
                "**Keep capturing:** A new capture folds the panel away automatically. Unassigned captures wait under \"Unassigned\" and can be assigned later in the gallery."
            ], es: [
                "**Elegir una colección:** Sin una colección activa no se puede capturar. Crea una nueva con el icono de más (nombre, opcionalmente tags); activa una existente en el resumen de colecciones con el icono de cámara.",
                "**Capturar:** Elige entre foto y video abajo a la izquierda y toca el disparador: la foto se toma al instante, el video se inicia y se detiene.",
                "**Asignar:** Tras cada captura se abre el panel de asignación. Un toque en un tag y el archivo queda en la carpeta correcta; el panel se cierra solo.",
                "**Seguir capturando:** Una nueva captura pliega el panel automáticamente. Las capturas sin asignar esperan en «Sin asignar» y se pueden asignar más tarde en la galería."
            ], pt: [
                "**Escolher uma coleção:** Sem uma coleção ativa não é possível capturar. Crie uma nova com o ícone de mais (nome, opcionalmente tags); ative uma existente no resumo de coleções com o ícone de câmera.",
                "**Capturar:** Escolha entre foto e vídeo no canto inferior esquerdo e toque no disparador — a foto é tirada na hora, o vídeo inicia e para.",
                "**Atribuir:** Após cada captura, o painel de atribuição abre. Um toque em um tag e o arquivo fica na pasta certa — o painel fecha sozinho.",
                "**Continuar capturando:** Uma nova captura recolhe o painel automaticamente. Capturas não atribuídas aguardam em \"Não atribuído\" e podem ser atribuídas depois na galeria."
            ], fr: [
                "**Choisir une collection :** Sans collection active, impossible de filmer ou photographier. Créez-en une nouvelle avec l'icône plus (nom, tags en option) ; activez une collection existante dans le récapitulatif avec l'icône caméra.",
                "**Prendre :** Choisissez photo ou vidéo en bas à gauche, puis touchez le déclencheur — une photo est prise immédiatement, une vidéo démarre et s'arrête.",
                "**Attribuer :** Après chaque prise de vue, le panneau d'attribution s'ouvre. Un toucher sur un tag et le fichier est dans le bon dossier — le panneau se referme tout seul.",
                "**Continuer :** Une nouvelle prise de vue replie automatiquement le panneau. Les prises de vue non attribuées attendent sous « Non attribué » et peuvent être attribuées plus tard dans la galerie."
            ], it: [
                "**Scegliere una raccolta:** Senza una raccolta attiva non si può scattare. Creane una nuova con l'icona più (nome, tag facoltativi); attiva una esistente nella panoramica delle raccolte con l'icona della fotocamera.",
                "**Scattare:** Scegli tra foto e video in basso a sinistra, poi tocca l'otturatore — la foto viene scattata subito, il video parte e si ferma.",
                "**Assegnare:** Dopo ogni scatto si apre il pannello di assegnazione. Un tocco su un tag e il file è nella cartella giusta — il pannello si chiude da solo.",
                "**Continuare:** Un nuovo scatto richiude automaticamente il pannello. Gli scatti non assegnati attendono in \"Non assegnato\" e si possono assegnare più tardi nella galleria."
            ], nl: [
                "**Collectie kiezen:** Zonder actieve collectie kun je niet opnemen. Maak een nieuwe aan met het plus-icoon (naam, optioneel tags); activeer een bestaande in het collectieoverzicht met het camera-icoon.",
                "**Opnemen:** Kies linksonder tussen foto en video en tik op de sluiterknop — een foto wordt direct genomen, een video start en stopt.",
                "**Toewijzen:** Na elke opname opent het toewijzingspaneel. Eén tik op een tag en het bestand staat in de juiste map — het paneel sluit vanzelf.",
                "**Verder opnemen:** Een nieuwe opname klapt het paneel automatisch in. Niet-toegewezen opnames wachten onder \"Niet toegewezen\" en kun je later in de galerij toewijzen."
            ], pl: [
                "**Wybierz kolekcję:** Bez aktywnej kolekcji nie można nagrywać. Nową utworzysz ikoną plusa (nazwa, opcjonalnie tagi); istniejącą aktywujesz w przeglądzie kolekcji ikoną aparatu.",
                "**Nagrywaj:** Wybierz zdjęcie lub wideo w lewym dolnym rogu i dotknij spustu — zdjęcie powstaje od razu, film startuje i się zatrzymuje.",
                "**Przypisz:** Po każdym nagraniu otwiera się panel przypisywania. Jedno dotknięcie tagu i plik trafia do właściwego folderu — panel zamyka się sam.",
                "**Nagrywaj dalej:** Nowe nagranie automatycznie zwija panel. Nieprzypisane nagrania czekają w „Nieprzypisane” i można je przypisać później w galerii."
            ])
        ]),

        HandbuchSection(titleDE: "Sammlungen und Tags", titleEN: "Collections and tags", titleES: "Colecciones y tags", titlePT: "Coleções e tags", titleFR: "Collections et tags", titleIT: "Raccolte e tag", titleNL: "Collecties en tags", titlePL: "Kolekcje i tagi", blocks: [
            .paragraph(
                de: "Eine Sammlung ist ein frei benannter Behälter — ein einzelnes Ereignis (Festival-Wochenende) oder eine dauerhafte Kategorie („Unser Hund“). Tags sind frei benannte, gleichwertige Kategorien innerhalb einer Sammlung.",
                en: "A collection is a freely named container — a single event (festival weekend) or a permanent category (\"Our dog\"). Tags are freely named, equal categories inside a collection.",
                es: "Una colección es un contenedor con nombre libre: un evento (fin de semana de festival) o una categoría permanente («Nuestro perro»). Los tags son categorías de nombre libre e iguales entre sí dentro de una colección.",
                pt: "Uma coleção é um recipiente de nome livre — um evento (fim de semana de festival) ou uma categoria permanente (\"Nosso cachorro\"). Tags são categorias de nome livre e equivalentes dentro de uma coleção.",
                fr: "Une collection est un conteneur au nom libre — un événement (week-end de festival) ou une catégorie permanente (« Notre chien »). Les tags sont des catégories au nom libre et équivalentes au sein d'une collection.",
                it: "Una raccolta è un contenitore con nome libero — un singolo evento (weekend di un festival) o una categoria permanente (\"Il nostro cane\"). I tag sono categorie con nome libero e di pari valore all'interno di una raccolta.",
                nl: "Een collectie is een vrij te benoemen verzamelmap — één gebeurtenis (festivalweekend) of een blijvende categorie (\"Onze hond\"). Tags zijn vrij te benoemen, gelijkwaardige categorieën binnen een collectie.",
                pl: "Kolekcja to dowolnie nazwany pojemnik — pojedyncze wydarzenie (weekend festiwalowy) lub stała kategoria („Nasz pies”). Tagi to dowolnie nazwane, równorzędne kategorie wewnątrz kolekcji."
            ),
            .bullets(de: [
                "**Tags jederzeit ergänzen:** über das Tag-Symbol auf dem Aufnahme-Bildschirm oder das Plus in der Galerie — neue Tags gelten sofort, auch für bereits wartende Aufnahmen.",
                "**Tags sind optional:** Eine Sammlung ohne Tags ist erlaubt; Aufnahmen warten dann unter „Nicht zugeordnet“.",
                "**Favoriten:** In der Vollbild-Vorschau mit dem Stern markieren. Favoriten lassen sich getrennt vom Rest exportieren."
            ], en: [
                "**Add tags any time:** with the tag icon on the capture screen or the plus in the gallery — new tags apply immediately, even to captures already waiting.",
                "**Tags are optional:** A collection without tags is allowed; captures then wait under \"Unassigned\".",
                "**Favorites:** Mark them with the star in the full-screen preview. Favorites can be exported separately from the rest."
            ], es: [
                "**Añadir tags en cualquier momento:** con el icono de tags en la pantalla de captura o el más en la galería; los tags nuevos valen al instante, también para capturas ya en espera.",
                "**Los tags son opcionales:** Se permite una colección sin tags; las capturas esperan entonces en «Sin asignar».",
                "**Favoritos:** Márcalos con la estrella en la vista previa a pantalla completa. Los favoritos se pueden exportar por separado del resto."
            ], pt: [
                "**Adicionar tags a qualquer momento:** pelo ícone de tags na tela de captura ou pelo mais na galeria — tags novos valem na hora, também para capturas que já esperam.",
                "**Tags são opcionais:** Uma coleção sem tags é permitida; as capturas aguardam então em \"Não atribuído\".",
                "**Favoritos:** Marque com a estrela na visualização em tela cheia. Favoritos podem ser exportados separadamente do resto."
            ], fr: [
                "**Ajouter des tags à tout moment :** avec l'icône de tags sur l'écran de prise de vue ou le plus dans la galerie — les nouveaux tags valent immédiatement, y compris pour les prises de vue déjà en attente.",
                "**Les tags sont facultatifs :** Une collection sans tags est autorisée ; les prises de vue attendent alors sous « Non attribué ».",
                "**Favoris :** Marquez-les avec l'étoile dans l'aperçu plein écran. Les favoris peuvent être exportés séparément du reste."
            ], it: [
                "**Aggiungere tag in qualsiasi momento:** con l'icona dei tag nella schermata di ripresa o il più nella galleria — i nuovi tag valgono subito, anche per gli scatti già in attesa.",
                "**I tag sono facoltativi:** È consentita una raccolta senza tag; gli scatti attendono allora in \"Non assegnato\".",
                "**Preferiti:** Contrassegnali con la stella nell'anteprima a schermo intero. I preferiti si possono esportare separatamente dal resto."
            ], nl: [
                "**Tags altijd toevoegen:** via het tag-icoon op het opnamescherm of de plus in de galerij — nieuwe tags gelden direct, ook voor opnames die al wachten.",
                "**Tags zijn optioneel:** Een collectie zonder tags is toegestaan; opnames wachten dan onder \"Niet toegewezen\".",
                "**Favorieten:** Markeer ze met de ster in de volledig-scherm voorvertoning. Favorieten kun je apart van de rest exporteren."
            ], pl: [
                "**Dodawaj tagi w dowolnej chwili:** ikoną tagów na ekranie nagrywania lub plusem w galerii — nowe tagi obowiązują od razu, także dla czekających już nagrań.",
                "**Tagi są opcjonalne:** Kolekcja bez tagów jest dozwolona; nagrania czekają wtedy w „Nieprzypisane”.",
                "**Ulubione:** Oznaczaj je gwiazdką w podglądzie pełnoekranowym. Ulubione można eksportować osobno od reszty."
            ])
        ]),

        HandbuchSection(titleDE: "Sichten, exportieren, sichern", titleEN: "Review, export, back up", titleES: "Revisar, exportar, respaldar", titlePT: "Rever, exportar, fazer backup", titleFR: "Consulter, exporter, sauvegarder", titleIT: "Rivedere, esportare, salvare", titleNL: "Bekijken, exporteren, back-up", titlePL: "Przeglądanie, eksport, kopia zapasowa", blocks: [
            .paragraph(
                de: "EveryCam speichert alles ausschließlich auf deinem iPhone — es gibt keine Cloud-Sicherung.",
                en: "EveryCam stores everything only on your iPhone — there is no cloud backup.",
                es: "EveryCam guarda todo únicamente en tu iPhone: no hay copia de seguridad en la nube.",
                pt: "O EveryCam guarda tudo apenas no seu iPhone — não há backup em nuvem.",
                fr: "EveryCam enregistre tout uniquement sur votre iPhone — il n'y a aucune sauvegarde dans le cloud.",
                it: "EveryCam salva tutto esclusivamente sul tuo iPhone — non esiste alcun backup nel cloud.",
                nl: "EveryCam slaat alles uitsluitend op je iPhone op — er is geen cloudback-up.",
                pl: "EveryCam przechowuje wszystko wyłącznie na Twoim iPhonie — nie ma kopii zapasowej w chmurze."
            ),
            .bullets(de: [
                "**Galerie:** Aufnahmen sichten, in einen anderen Tag verschieben, löschen oder teilen.",
                "**Exportieren:** in der Sammlungen-Übersicht (Wischen oder Mehrfachauswahl) oder in der Galerie über „⋯“ — in die Dateien-App, nach iCloud Drive oder einen anderen Speicher, oder direkt in ein Album der Fotos-App.",
                "**Regelmäßig sichern:** Wird die App gelöscht, sind nicht exportierte Aufnahmen unwiderruflich verloren."
            ], en: [
                "**Gallery:** Review captures, move them to another tag, delete or share them.",
                "**Export:** in the collections overview (swipe or multi-select) or in the gallery via \"⋯\" — to the Files app, iCloud Drive or another storage, or straight into an album in the Photos app.",
                "**Back up regularly:** If the app is deleted, captures that were not exported are lost for good."
            ], es: [
                "**Galería:** Revisa las capturas, muévelas a otro tag, elimínalas o compártelas.",
                "**Exportar:** en el resumen de colecciones (deslizar o selección múltiple) o en la galería con «⋯» — a la app Archivos, iCloud Drive u otro almacenamiento, o directamente a un álbum de la app Fotos.",
                "**Respalda con regularidad:** Si se elimina la app, las capturas no exportadas se pierden de forma definitiva."
            ], pt: [
                "**Galeria:** Reveja as capturas, mova-as para outro tag, exclua ou compartilhe.",
                "**Exportar:** no resumo de coleções (deslizar ou seleção múltipla) ou na galeria pelo \"⋯\" — para o app Arquivos, iCloud Drive ou outro armazenamento, ou direto para um álbum do app Fotos.",
                "**Faça backup regularmente:** Se o app for excluído, as capturas não exportadas são perdidas definitivamente."
            ], fr: [
                "**Galerie :** Consultez les prises de vue, déplacez-les vers un autre tag, supprimez-les ou partagez-les.",
                "**Exporter :** dans le récapitulatif des collections (balayage ou sélection multiple) ou dans la galerie via « ⋯ » — vers l'app Fichiers, iCloud Drive ou un autre stockage, ou directement dans un album de l'app Photos.",
                "**Sauvegardez régulièrement :** Si l'app est supprimée, les prises de vue non exportées sont perdues définitivement."
            ], it: [
                "**Galleria:** Rivedi gli scatti, spostali in un altro tag, eliminali o condividili.",
                "**Esportare:** nella panoramica delle raccolte (scorrimento o selezione multipla) o nella galleria tramite \"⋯\" — nell'app File, in iCloud Drive o in un altro spazio, oppure direttamente in un album dell'app Foto.",
                "**Salva regolarmente:** Se l'app viene eliminata, gli scatti non esportati vanno persi definitivamente."
            ], nl: [
                "**Galerij:** Bekijk opnames, verplaats ze naar een andere tag, verwijder of deel ze.",
                "**Exporteren:** in het collectieoverzicht (vegen of meervoudige selectie) of in de galerij via \"⋯\" — naar de Bestanden-app, iCloud Drive of andere opslag, of rechtstreeks naar een album in de Foto's-app.",
                "**Maak regelmatig een back-up:** Als de app wordt verwijderd, gaan niet-geëxporteerde opnames definitief verloren."
            ], pl: [
                "**Galeria:** Przeglądaj nagrania, przenoś je do innego tagu, usuwaj lub udostępniaj.",
                "**Eksport:** w przeglądzie kolekcji (przesunięcie lub wielokrotny wybór) albo w galerii przez „⋯” — do aplikacji Pliki, iCloud Drive lub innej pamięci, albo bezpośrednio do albumu w aplikacji Zdjęcia.",
                "**Rób regularne kopie:** Po usunięciu aplikacji nieeksportowane nagrania przepadają bezpowrotnie."
            ])
        ])
    ]
}
