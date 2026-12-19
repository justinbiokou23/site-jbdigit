# Vidéo « Boutique en ligne / Mobile Money »
use utf8;
{
  music => 'boutique',
  scenes => [
    [chat => 4.4, { gap => .5, size => 70, top => 1220,
      msgs => [['in', "C'est combien ?"], ['in', 'Toujours disponible ?'], ['in', 'Vous livrez à Calavi ?'], ['in', 'Et en taille M ?'], ['in', "C'est combien ???"], ['in', 'Je peux payer par MoMo ?']],
      text => 'TU RÉPONDS À ÇA *TOUTE LA JOURNÉE* ?',
      voice => 'Tu vends sur WhatsApp, et tu réponds à ça toute la journée ?' }],
    [text => 3.0, { text => 'ET SI TA BOUTIQUE *VENDAIT POUR TOI*, MÊME LA NUIT ?', size => 86, top => 640,
      voice => 'Et si ta boutique vendait pour toi, même la nuit ?' }],
    [checkout => 5.4, { text => 'COMMANDE ET PAIEMENT *MOBILE MONEY*',
      voice => 'Ton client commande, et paie directement par Mobile Money.' }],
    [carousel => 3.2, { images => ['exemple-boutique.jpg'], texts => [['UN DESIGN QUI DONNE *CONFIANCE*', 'Fiches produits · prix en FCFA']],
      voice => 'Un design qui donne confiance, avec tes prix en francs CFA.' }],
    [checklist => 4.6, { title => 'TA BOUTIQUE EN LIGNE :',
      items => ['Catalogue, panier et commandes', 'MTN MoMo, Moov Money, carte', 'Zones et frais de livraison', 'Formation pour la gérer'],
      voice => 'Catalogue, panier, MoMo et Moov Money, livraison, et formation incluse.' }],
    [chat => 5.0, { gap => 1.0, size => 66,
      msgs => [['in', 'Bonjour, je veux une boutique en ligne pour mes pagnes'], ['out', 'Avec plaisir ! Parlons de ton projet 🙂'], ['out', 'Tu reçois une proposition et un devis clair'], ['in', 'Parfait, on commence !']],
      text => 'TOUT COMMENCE PAR UN *MESSAGE WHATSAPP*',
      voice => 'Et tout commence par un simple message WhatsApp.' }],
    [cta => 4.6, { l1 => 'LANCE TA', l2 => '*BOUTIQUE* EN LIGNE !',
      voice => 'Lance ta boutique avec JBDigit : zéro un quatre-vingt-dix-sept trente soixante-dix-neuf soixante-dix-sept.' }],
  ],
};
