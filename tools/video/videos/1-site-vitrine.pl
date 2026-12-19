# Vidéo « Site vitrine »
# Format d'une scène : [type, durée minimale en secondes, { paramètres }]. *mot* = mot en couleur.
# voice = phrase lue par la voix off (la scène s'allonge si la phrase est plus longue).
# music = vitrine | boutique | seo | agence
use utf8;
{
  music => 'vitrine',
  scenes => [
    [search => 3.8, { query => 'restaurant cotonou', alert => 'Et ton restaurant ?<br>Introuvable…',
      text => 'TES CLIENTS TE CHERCHENT SUR *GOOGLE*…', size => 84,
      voice => 'Tes clients te cherchent sur Google…' }],
    [text => 2.6, { text => '…ET ILS TROUVENT TES *CONCURRENTS*.', size => 96,
      voice => 'et ils trouvent tes concurrents.' }],
    [checklist => 3.8, { title => 'SANS SITE WEB, TU PERDS :', cross => 1,
      items => ['Des clients qui comparent en ligne', 'La confiance des prospects', 'Des demandes de devis'],
      voice => 'Sans site web, tu perds des clients, de la confiance, et des devis.' }],
    [sketch => 3.4, { image => 'exemple-hotel.jpg', l1 => 'UNE *IDÉE* ?', l2 => 'ON EN FAIT UN *SITE VITRINE*.',
      voice => 'Une idée ? On en fait un site vitrine.' }],
    [carousel => 4.4, { images => ['exemple-restaurant.jpg', 'exemple-cabinet.jpg', 'exemple-beaute.jpg', 'exemple-immobilier.jpg'],
      texts => [['DESIGN *MODERNE*'], ['*RAPIDE* ET RESPONSIVE', 'Ordinateur · tablette · mobile']],
      voice => 'Un design moderne, rapide, et parfait sur mobile.' }],
    [checklist => 4.0, { title => 'TON SITE VITRINE :',
      items => ['Adapté au mobile', 'Bouton WhatsApp et formulaire', 'Bases SEO pour Google'],
      voice => 'Adapté au mobile, avec WhatsApp, un formulaire, et les bases du référencement Google.' }],
    [steps => 4.6, { title => 'COMMENT ÇA SE PASSE ?',
      items => ['Échange et cadrage', 'Proposition et devis clair', 'Design et développement', 'Tests et mise en ligne', 'Prise en main et suivi'],
      voice => 'On échange, devis clair, création, mise en ligne, puis suivi.' }],
    [stat => 3.2, { pre => 'TON SITE VITRINE *DÈS*', big => '69 900 FCFA', post => 'Devis gratuit sur WhatsApp',
      voice => 'Ton site vitrine, dès soixante-neuf mille neuf cents francs CFA.' }],
    [cta => 4.4, { l1 => 'PRÊT À ÊTRE', l2 => '*VISIBLE* ?',
      voice => 'Prêt à être visible ? Écris à JBDigit : zéro un quatre-vingt-dix-sept trente soixante-dix-neuf soixante-dix-sept.' }],
  ],
};
