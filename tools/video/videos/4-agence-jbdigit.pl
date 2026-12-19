# Vidéo générale « Agence JBDigit »
use utf8;
{
  music => 'agence',
  scenes => [
    [search => 3.5, { query => 'site web restaurant cotonou', alert => 'Et ton entreprise ?<br>Introuvable…',
      text => 'TON ENTREPRISE EST-ELLE VRAIMENT *VISIBLE* SUR *INTERNET* ?',
      voice => 'Ton entreprise est-elle vraiment visible sur internet ?' }],
    [sketch => 3.3, { image => 'exemple-restaurant.jpg', l1 => 'UNE *IDÉE* ?', l2 => 'ON LA TRANSFORME EN *SITE WEB*.',
      voice => 'Une idée ? On la transforme en site web.' }],
    [carousel => 4.4, { images => ['exemple-boutique.jpg', 'exemple-hotel.jpg', 'exemple-ecole.jpg', 'exemple-evenementiel.jpg'],
      texts => [['DESIGN *MODERNE*'], ['100 % *RESPONSIVE*', 'Ordinateur · tablette · mobile']],
      voice => 'Un design moderne, et cent pour cent responsive.' }],
    [devices => 3.6, { text => 'DES SOLUTIONS SUR *MESURE* POUR', words => ['RESTAURANTS', 'BOUTIQUES', 'HÔTELS', 'ÉCOLES', 'ENTREPRISES'],
      voice => 'Des solutions sur mesure pour restaurants, boutiques, hôtels, écoles et entreprises.' }],
    [services => 3.6, { title => 'CE QUE NOUS *CRÉONS*',
      items => [['layout', 'Site vitrine', 'Dès 69 900 FCFA'], ['cart', 'Boutique en ligne', 'MTN MoMo · Moov Money'], ['trending-up', 'Référencement SEO', 'Soyez trouvé sur Google']],
      voice => 'Sites vitrines, boutiques en ligne avec Mobile Money, et référencement Google.' }],
    [steps => 4.6, { title => 'COMMENT ÇA SE PASSE ?',
      items => ['Échange et cadrage', 'Proposition et devis clair', 'Design et développement', 'Tests et mise en ligne', 'Prise en main et suivi'],
      voice => 'Échange, devis clair, création, mise en ligne, puis suivi.' }],
    [chat => 4.6, { gap => .95, size => 70,
      msgs => [['in', 'Bonjour, il me faut un site pour mon entreprise'], ['out', 'Bonjour ! Parlons de ton projet 🙂'], ['out', 'Je te prépare une proposition claire'], ['in', 'Top, merci !']],
      text => 'UN SIMPLE *MESSAGE* POUR DÉMARRER',
      voice => 'Un simple message suffit pour démarrer.' }],
    [cta => 4.6, { l1 => 'CONFIE-NOUS', l2 => '*TON PROJET* !',
      voice => 'Confie ton projet à JBDigit : zéro un quatre-vingt-dix-sept trente soixante-dix-neuf soixante-dix-sept.' }],
  ],
};
