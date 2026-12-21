#!/usr/bin/perl
# Vidéos publicitaires verticales JBDigit (1080 x 1920, 30 i/s, MP4 H.264 + son AAC : musique, effets, voix off).
#
# Chaque vidéo est un scénario dans tools/video/videos/<nom>.pl : une liste de scènes
# [type, durée en secondes, { paramètres }]. Les types de scènes sont décrits plus bas (sub scene_*).
#
# Prérequis : le serveur local tourne (perl tools/serve.pl) pour afficher le vrai site dans les écrans.
# Usage :
#   perl tools/video/video.pl                 -> rend toutes les vidéos dans exports/videos/
#   perl tools/video/video.pl vitrine seo     -> rend seulement ces vidéos
#   perl tools/video/video.pl vitrine --frame 3 7.5   -> images de contrôle (PNG) sans rendre la vidéo
#   perl tools/video/video.pl vitrine --son          -> refait seulement le son (garde l'image déjà rendue)
#   perl tools/video/video.pl --textes             -> crée seulement les fiches voix-off/<vidéo>/texte-a-lire.txt
use strict;
use warnings;
use utf8;
use File::Basename qw(dirname basename);
use Cwd qw(abs_path);
use File::Glob qw(bsd_glob);

binmode STDOUT, ':encoding(UTF-8)'; binmode STDERR, ':encoding(UTF-8)';
my $dir  = dirname(abs_path(__FILE__));
my $root = dirname(dirname($dir));
my $FPS  = 30;

sub slurp { open my $f, '<:encoding(UTF-8)', $_[0] or die "$_[0]: $!"; local $/; <$f> }
my $build = slurp("$root/build.pl");
my %ic; $ic{$1} = $2 while $build =~ /^  '([\w-]+)'\s+=> '(.*)',$/mg;
($ic{whatsapp}) = $build =~ /^my \$WHATSAPP = '(.*)';$/m;
my $cfg = slurp("$root/config.json");
my ($PHONE) = $cfg =~ /"phone_display": "([^"]+)"/;
my $LOGO = slurp("$root/src/partials/logo-mark.html");
$LOGO =~ s/class="[^"]*"/class="logo"/;
my $SITE = 'http://localhost:4321/';
my $IMG  = "file://$root/src/assets/img/exemples";

sub icon { my $n = shift; die "icône inconnue : $n\n" unless $ic{$n}; qq{<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">$ic{$n}</svg>} }
sub d { sprintf '%.2fs', $_[0] }
sub esc { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s }

# Texte en mots qui apparaissent un à un ; *mot* = mot en couleur
sub words {
  my ($text, $t0, $gap) = @_; my $i = 0; my $on = 0;
  $text =~ s/ ([?!:;»])/\x{a0}$1/g;                      # pas de « ? » ou « : » seul en début de ligne
  join ' ', map {
    my $w = $_; $on = 1 if $w =~ s/^\*//;
    my $cls = $on ? 'w ac' : 'w';
    $on = 0 if $w =~ s/\*([\x{a0}?!.,:;…]*)$/$1/;
    my $del = d($t0 + $gap * $i++);
    qq{<span class="$cls" style="animation-delay:$del">} . esc($w) . '</span>'
  } split / /, $text;
}
sub big {
  my ($text, $top, $t0, %o) = @_;
  my $size = $o{size} ? "font-size:$o{size}px;" : '';
  my $cls = $o{life} ? 'big life' : 'big';
  my $life = $o{life} ? "animation-delay:" . d($t0 - .05) . ";animation-duration:$o{life}s;" : '';
  qq{<div class="$cls" style="top:${top}px;$size$life">} . words($text, $t0, $o{gap} // .16) . '</div>';
}
sub sub_ { my ($text, $top, $t) = @_; qq{<div class="sub fade" style="top:${top}px;animation-delay:} . d($t) . '">' . esc($text) . '</div>' }
sub typed {
  my ($text, $t0, $gap) = @_; my $i = 0;
  join '', map { my $c = $_ eq ' ' ? '&nbsp;' : esc($_); qq{<span class="ch" style="animation-delay:} . d($t0 + $gap * $i++) . qq{">$c</span>} } split //, $text;
}
sub phone_frame { my ($cls, $style, $inner) = @_; qq{<div class="phone $cls" style="$style"><div class="in">$inner</div></div>} }

# ------------------------------------------------------------------ scènes
# Chaque scène reçoit (début absolu, durée, paramètres) et rend son HTML.

# Recherche Google sur téléphone + accroche. { query, alert, text, size }
sub scene_search {
  my ($t, $dur, $p) = @_;
  my $in = qq{<div class="gg">G<b>o</b><i>o</i>g<u>l</u><b>e</b></div>}
    . qq{<div class="search">} . icon('search') . '<span>' . typed($p->{query}, $t + .35, .045) . qq{<span class="caret"></span></span></div>}
    . join('', map { qq{<div class="res" style="top:} . (340 + 140 * $_) . 'px;animation-delay:' . d($t + 1.55 + .15 * $_) . qq{"><i></i><i></i><i style="width:} . (85 - 12 * $_) . '%"></i></div>' } 0 .. 2)
    . ($p->{alert} ? qq{<div class="q" style="animation-delay:} . d($t + 2.15) . '">' . $p->{alert} . '</div>' : '');
  return phone_frame('p1', "animation:float1 ${dur}s ease-in-out " . d($t), $in) . big($p->{text}, 1180, $t + .5, size => $p->{size}, gap => .17);
}

# Croquis qui se dessine puis devient un vrai site. { image, l1, l2 }
sub scene_sketch {
  my ($t, $dur, $p) = @_;
  my @s = (['rect', 'x="60" y="50" width="680" height="60" rx="10"', .15], ['rect', 'x="60" y="140" width="400" height="220" rx="10"', .35],
    ['line', 'x1="60" y1="140" x2="460" y2="360"', .55], ['line', 'x1="460" y1="140" x2="60" y2="360"', .55], ['path', 'd="M500 160 H740 M500 210 H700 M500 260 H720"', .7],
    ['rect', 'x="500" y="300" width="160" height="56" rx="28"', .85], ['rect', 'x="60" y="400" width="200" height="150" rx="10"', 1.0],
    ['rect', 'x="300" y="400" width="200" height="150" rx="10"', 1.1], ['rect', 'x="540" y="400" width="200" height="150" rx="10"', 1.2]);
  my $svg = join '', map { qq{<$_->[0] $_->[1] style="animation-delay:} . d($t + $_->[2]) . '"/>' } @s;
  return qq{<div class="paper" style="animation-delay:} . d($t) . qq{"><svg viewBox="0 0 800 600">$svg</svg></div>}
    . qq{<div class="spark" style="animation-delay:} . d($t + 1.55) . '"></div>'
    . qq{<div class="reveal" style="animation-delay:} . d($t + 1.65) . qq{"><img src="$IMG/$p->{image}" alt=""></div>}
    . big($p->{l1}, 1080, $t + .15, gap => .18) . big($p->{l2}, 1200, $t + .9, size => 72);
}

# Exemples qui défilent. { images => [...], texts => [[texte, sous-titre?], ...] }
sub scene_carousel {
  my ($t, $dur, $p) = @_;
  my @im = @{ $p->{images} }; my $step = $dur / @im;
  my $h = join '', map { my $s = d($t + $step * $_); qq{<div class="card" style="animation-delay:$s"><img src="$IMG/$im[$_]" alt="" style="animation-delay:$s"></div>} } 0 .. $#im;
  my @tx = @{ $p->{texts} }; my $ts = $dur / @tx;
  for my $k (0 .. $#tx) {
    my $t0 = $t + .15 + $ts * $k;
    $h .= big($tx[$k][0], 1120, $t0, size => 76, life => sprintf('%.2f', $k == $#tx ? $dur - $ts * $k - .1 : $ts - .05));
    $h .= sub_($tx[$k][1], 1340, $t0 + .35) if $tx[$k][1] && $k == $#tx;
  }
  return $h;
}

# Le vrai site JBDigit sur ordinateur + téléphone, avec des mots qui tournent. { text, words => [...] }
sub scene_devices {
  my ($t, $dur, $p) = @_;
  my @w = @{ $p->{words} }; my $t1 = $t + 1.0; my $g = ($dur - 1.1) / @w;
  my $rot = join '', map { my $last = $_ == $#w ? ' last' : ''; qq{<span class="rot$last" style="animation-delay:} . d($t1 + $g * $_) . ";animation-duration:${g}s\">" . esc($w[$_]) . '</span>' } 0 .. $#w;
  return big($p->{text}, 300, $t + .1, size => 76, gap => .12) . qq{<div class="rotbox">$rot</div><div class="floor"></div>}
    . qq{<div class="stage st" style="animation-delay:} . d($t + .1) . qq{"><div class="lap"><div class="lid"><div class="scr"><iframe src="$SITE" scrolling="no" sandbox="allow-same-origin"></iframe></div></div><div class="deck"></div></div>}
    . phone_frame('p2', '', qq{<iframe src="$SITE" scrolling="no" sandbox="allow-same-origin"></iframe>}) . '</div>';
}

# Cartes de services. { title, items => [[icône, titre, détail], ...] }
sub scene_services {
  my ($t, $dur, $p) = @_; my $k = 0;
  return big($p->{title}, 300, $t + .1, size => 80, gap => .14) . join '', map {
    my $top = 560 + 270 * $k; my $del = d($t + .5 + .35 * $k++);
    qq{<div class="svc" style="top:${top}px;animation-delay:$del"><span class="ti">} . icon($_->[0]) . '</span><div><h3>' . esc($_->[1]) . '</h3><p>' . esc($_->[2]) . '</p></div></div>'
  } @{ $p->{items} };
}

# Liste à cocher (ou à barrer). { title, items => [...], cross => 1 }
sub scene_checklist {
  my ($t, $dur, $p) = @_; my $k = 0; my $n = @{ $p->{items} };
  my $gap = ($dur - 1.4) / $n; $gap = .55 if $gap > .55;
  my $mark = $p->{cross} ? 'x' : 'check';
  my $top0 = 1010 - ($n * 190) / 2 + 80;
  return big($p->{title}, $top0 - 230, $t + .1, size => 74, gap => .13) . join '', map {
    my $top = $top0 + 190 * $k; my $del = d($t + .7 + $gap * $k++);
    qq{<div class="row" style="top:${top}px;animation-delay:$del"><span class="mk } . ($p->{cross} ? 'no' : 'ok') . qq{" style="animation-delay:$del">} . icon($mark) . '</span>' . esc($_) . '</div>'
  } @{ $p->{items} };
}

# Phrase seule, plein écran. { text, size }
sub scene_text {
  my ($t, $dur, $p) = @_;
  return qq{<div class="halo" style="animation-delay:} . d($t) . '"></div>' . big($p->{text}, $p->{top} // 700, $t + .1, size => $p->{size} // 100, gap => .14)
    . ($p->{sub} ? sub_($p->{sub}, ($p->{top} // 700) + 420, $t + .9) : '');
}

# Chiffre ou prix mis en avant. { pre, big, post }
sub scene_stat {
  my ($t, $dur, $p) = @_;
  return qq{<div class="halo" style="animation-delay:} . d($t) . '"></div>'
    . big($p->{pre}, 560, $t + .1, size => 70)
    . qq{<div class="stat" style="animation-delay:} . d($t + .6) . '">' . esc($p->{big}) . '</div>'
    . ($p->{post} ? sub_($p->{post}, 1150, $t + 1.2) : '');
}

# Conversation WhatsApp. { text, msgs => [['in'|'out', texte], ...], gap, top }
sub scene_chat {
  my ($t, $dur, $p) = @_;
  my $gap = $p->{gap} // .8; my $k = 0; my $y = 150;
  my $bub = '';
  for my $m (@{ $p->{msgs} }) {
    my $del = $t + .5 + $gap * $k++;
    if ($m->[0] eq "out" && !$p->{nodots}) { $bub .= qq{<div class="dots" style="top:${y}px;animation-delay:} . d($del - .45) . '"><i></i><i></i><i></i></div>'; }
    my $lines = int(length($m->[1]) / 22) + 1;
    $bub .= qq{<div class="bub } . ($m->[0] eq 'out' ? 'jb' : 'cl') . qq{" style="top:${y}px;animation-delay:} . d($del) . '">' . esc($m->[1]) . '</div>';
    $y += 34 + 44 * $lines;
  }
  # contact : nom affiché en haut (par défaut JBDigit avec son logo, sinon une pastille avec l'initiale)
  my $who = $p->{contact} ? '<span class="av">' . esc(substr($p->{contact}, 0, 1)) . '</span><div><b>' . esc($p->{contact}) . '</b><small>' . esc($p->{status} // 'en ligne') . '</small></div>'
                          : "$LOGO<div><b>JBDigit</b><small>en ligne</small></div>";
  my $in = qq{<div class="wah">$who</div><div class="wab">$bub</div>};
  return phone_frame('p3', "animation:float2 ${dur}s ease-out " . d($t), $in) . big($p->{text}, $p->{top} // 1230, $t + .3, size => $p->{size} // 74, gap => .14);
}

# Achat sur mobile avec paiement Mobile Money. { text }
sub scene_checkout {
  my ($t, $dur, $p) = @_;
  my $T = sub { d($t + shift) };
  my $in = qq{<div class="shop"><div class="sh-top">Kanvô Store</div><div class="prod"></div>
      <div class="sh-b"><b>Robe en wax</b><span>18 500 FCFA</span><div class="btn-add" style="animation-delay:} . $T->(1.0) . qq{">Commander</div></div>
      <div class="tap" style="animation-delay:} . $T->(.95) . qq{"></div></div>
    <div class="sheet" style="animation-delay:} . $T->(1.35) . qq{"><b>Payer 18 500 FCFA</b>
      <div class="opt momo" style="animation-delay:} . $T->(2.1) . qq{"><i>MoMo</i>MTN Mobile Money</div>
      <div class="opt moov"><i>Moov</i>Moov Money</div>
      <div class="opt card"><i>Carte</i>Carte bancaire</div>
      <div class="tap" style="left:120px;top:150px;animation-delay:} . $T->(2.05) . qq{"></div></div>
    <div class="paid" style="animation-delay:} . $T->(2.9) . '"><span style="animation-delay:' . $T->(2.95) . '">' . icon('check') . qq{</span>Paiement confirmé</div>
    <div class="notif" style="animation-delay:} . $T->(3.4) . qq{">$LOGO<div><b>Nouvelle commande</b><small>Robe en wax · 18 500 FCFA</small></div></div>};
  return phone_frame('p3', "animation:float2 ${dur}s ease-out " . d($t), $in) . big($p->{text}, 1230, $t + .3, size => 72, gap => .14);
}

# Une entreprise qui grimpe dans les résultats Google. { query, text, name }
sub scene_ranking {
  my ($t, $dur, $p) = @_;
  my $css = '';
  my $slot = sub { 230 + 128 * $_[0] };
  my $h = qq{<div class="gg sm">G<b>o</b><i>o</i>g<u>l</u><b>e</b></div><div class="search sm">} . icon('search') . '<span>' . esc($p->{query}) . '</span></div>';
  # résultats gris aux places 0..3, la carte de l'entreprise part de la place 4 et monte jusqu'à 0
  for my $i (0 .. 3) {
    my $pass = $t + 1.0 + .45 * (3 - $i);
    $h .= qq{<div class="rk" style="top:} . $slot->($i) . "px;animation:down$i .35s ease-in-out " . d($pass) . qq{"><i></i><i></i></div>};
    $css .= "\@keyframes down${i}{to{transform:translateY(128px)}}";
  }
  $h .= qq{<div class="rk me" style="top:} . $slot->(4) . 'px;animation:climb 1.8s cubic-bezier(.6,0,.3,1) ' . d($t + .95) . qq{"><b>} . esc($p->{name}) . '</b><small>Site · Avis · Itinéraire</small><span class="up">' . icon('trending-up') . '</span></div>';
  $css .= '@keyframes climb{to{transform:translateY(-512px)}}';
  return "<style>$css</style>" . phone_frame('p3', "animation:float2 ${dur}s ease-out " . d($t), $h) . big($p->{text}, 1230, $t + .3, size => 76, gap => .14);
}

# Courbe de croissance. { text, labels => [...] }
sub scene_growth {
  my ($t, $dur, $p) = @_; my $k = 0;
  my $chips = join '', map { qq{<span style="animation-delay:} . d($t + 1.4 + .3 * $k++) . '">' . icon('trending-up') . esc($_) . '</span>' } @{ $p->{labels} };
  return big($p->{text}, 300, $t + .1, size => 82, gap => .14)
    . qq{<div class="chart" style="animation-delay:} . d($t + .2) . qq{"><svg viewBox="0 0 900 500"><defs><linearGradient id="ga" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#4b93fb" stop-opacity=".5"/><stop offset="1" stop-color="#4b93fb" stop-opacity="0"/></linearGradient></defs>
      <path class="area" style="animation-delay:} . d($t + .9) . qq{" d="M20 460 L150 420 L280 430 L410 330 L540 350 L670 210 L800 120 L880 40 L880 500 L20 500Z" fill="url(#ga)"/>
      <path class="ln" style="animation-delay:} . d($t + .4) . qq{" d="M20 460 L150 420 L280 430 L410 330 L540 350 L670 210 L800 120 L880 40"/></svg></div>
    <div class="chips">$chips</div>};
}

# Étapes numérotées. { title, items => [...] }
sub scene_steps {
  my ($t, $dur, $p) = @_; my $n = @{ $p->{items} }; my $gap = ($dur - 1.3) / $n; $gap = .6 if $gap > .6;
  my $k = 0;
  my $h = big($p->{title}, 280, $t + .1, size => 68, gap => .13) . qq{<div class="tl" style="animation-delay:} . d($t + .6) . ";animation-duration:" . sprintf('%.2f', $gap * $n) . 's"></div>';
  for (@{ $p->{items} }) {
    my $top = 520 + 200 * $k; my $del = d($t + .6 + $gap * $k);
    $h .= qq{<div class="stp" style="top:${top}px;animation-delay:$del"><span class="num">} . (++$k) . '</span>' . esc($_) . '</div>';
  }
  return $h;
}

# Appel à l'action final. { l1, l2, sub }
sub scene_cta {
  my ($t, $dur, $p) = @_;
  return qq{<div class="burst" style="animation-delay:} . d($t) . '"></div>'
    . qq{<div class="brand" style="animation-delay:} . d($t + .15) . qq{">$LOGO<div class="name">JB<b>DIGIT</b></div></div>}
    . qq{<div class="big" style="top:600px;font-size:100px">} . words($p->{l1}, $t + .45, .2) . '<br>' . words($p->{l2}, $t + .8, .2) . '</div>'
    . sub_($p->{sub} // 'Devis gratuit sur WhatsApp', 1010, $t + 1.15)
    . qq{<div class="wa" style="animation:wa .7s cubic-bezier(.2,1.5,.4,1) } . d($t + 1.4) . ',beat 1s ease-in-out ' . d($t + 2.2) . ' 3"><span class="ic">' . icon('whatsapp') . "</span>$PHONE</div>"
    . '<div class="handles">' . join('', map { qq{<span style="animation-delay:} . d($t + 1.8 + .15 * $_->[2]) . '">' . icon($_->[0]) . " $_->[1]</span>" } (['instagram', '@jbdigit_', 0], ['tiktok', '@jbdigit23', 1], ['facebook', 'JBdigit', 2])) . '</div>';
}

# ------------------------------------------------------------------ scènes « pro » (design avancé, styles dans pro.css)
# Morceau d'une image d'exemple (les exemples sont des captures de sites sur ordinateur) : zoom x, position px py en %.
sub crop { my ($img, $zoom, $px, $py) = @_; qq{background-image:url('$IMG/$img');background-size:${zoom}% auto;background-position:$px% $py%} }

# Accroche typographique : un mot géant répété en contour (écho) + phrase. { echo, text, size, top, sub, esize, ey }
sub scene_hook {
  my ($t, $dur, $p) = @_;
  my $w = $p->{echo}; my $n = length $w;
  my $fs = $p->{esize} // ($n <= 2 ? 520 : int(1300 / $n)); $fs = 290 if $n > 2 && $fs > 290;
  my $cy = $p->{ey} // 640; my $lh = int($fs * .86);
  my $h = qq{<div class="halo" style="animation-delay:} . d($t) . '"></div>';
  for my $k (-2 .. 2) {
    my $cls = $k == 0 ? 'echo full' : ($k % 2 ? 'echo l' : 'echo r');
    my $top = int($cy - $fs / 2 + $k * $lh);
    $h .= qq{<div class="$cls" style="top:${top}px;font-size:${fs}px;animation-delay:} . d($t + .07 * abs $k) . ";animation-duration:${dur}s\">" . esc($w) . '</div>';
  }
  my $top = $p->{top} // 1180;
  return $h . big($p->{text}, $top, $t + .45, size => $p->{size} // 78, gap => .13) . ($p->{sub} ? sub_($p->{sub}, $top + 330, $t + 1.1) : '');
}

# Fenêtre de navigateur en 3D : une page 404 ou une capture de site. { url, image | e404 => [titre, détail], text }
sub scene_browser {
  my ($t, $dur, $p) = @_;
  my $body = $p->{image} ? qq{<div class="shot" style="} . crop($p->{image}, $p->{zoom} // 135, 50, $p->{py} // 27) . '"></div>'
    : '<div class="e404"><b>404</b><span>' . esc($p->{e404}[0]) . '</span><small>' . esc($p->{e404}[1]) . '</small></div>';
  return qq{<div class="floor" style="top:1050px"></div><div class="brw" style="animation-delay:} . d($t) . ";animation-duration:${dur}s\"><div class=\"bar\"><i></i><i></i><i></i><span>"
    . icon("globe") . "<em>" . typed($p->{url}, $t + .4, .035) . "</em></span></div>$body</div>" . big($p->{text}, $p->{top} // 1180, $t + .35, size => $p->{size} // 76, gap => .13);
}

# Photo produit floue, tamponnée. { image, zoom, px, py, label, stamp, text }
sub scene_photo {
  my ($t, $dur, $p) = @_;
  return qq{<div class="pcard" style="animation-delay:} . d($t) . ";animation-duration:${dur}s\"><div class=\"pimg\" style=\"" . crop($p->{image}, $p->{zoom}, $p->{px}, $p->{py})
    . '"></div><div class="plabel"><b>' . esc($p->{label}) . '</b><span>' . icon('cart') . 'Ajouter</span></div></div>'
    . qq{<div class="pstamp" style="animation-delay:} . d($t + .9) . '">' . esc($p->{stamp}) . '</div>'
    . big($p->{text}, $p->{top} // 1200, $t + .35, size => $p->{size} // 76, gap => .13);
}

# Page de réseau social : abandonnée (mode old) ou disparue (mode gone). { name, followers, date, post, badge, text, mode }
sub scene_post {
  my ($t, $dur, $p) = @_; my $gone = ($p->{mode} // 'old') eq 'gone';
  my $in = '<div class="pg-cover"></div><div class="pg-head"><span class="av">' . esc(substr($p->{name}, 0, 1)) . '</span><div><b>' . esc($p->{name}) . '</b><small>' . esc($p->{followers}) . '</small></div></div>'
    . '<div class="pg-post"><div class="pg-meta">' . icon('clock') . esc($p->{date}) . '</div><p>' . esc($p->{post}) . '</p><div class="pg-img"></div><div class="pg-act"><span>J’aime · 3</span><span>Commenter · 0</span></div></div>';
  if ($gone) {
    $in .= qq{<div class="glx" style="animation-delay:} . d($t + 1.2) . '"></div>'
      . qq{<div class="gone" style="animation-delay:} . d($t + 1.5) . '">' . icon('x-circle') . '<b>' . esc($p->{badge}) . '</b><small>' . esc($p->{small} // '') . '</small></div>';
  } else {
    $in .= '<svg class="web" viewBox="0 0 200 200"><path d="M200 0 L60 0 M200 0 L200 140 M200 0 L90 110 M200 0 L140 170 M200 0 L40 50"/><path d="M170 0 Q172 26 200 30 M140 0 Q146 52 200 60 M110 0 Q118 80 200 92 M80 0 Q92 108 200 124"/></svg>';
  }
  my $chip = $gone ? '' : qq{<div class="chip2" style="animation-delay:} . d($t + 1.1) . '">' . icon('calendar') . esc($p->{badge}) . '</div>';
  return phone_frame('p3 pgph' . ($gone ? ' gone-ph' : ' dusty'), "animation:float2 ${dur}s ease-out " . d($t), $in) . $chip
    . big($p->{text}, $p->{top} // 1230, $t + .3, size => $p->{size} // 74, gap => .14);
}

# Site sur téléphone -> le client touche « Commander sur WhatsApp » -> le message part. { image, zoom, px, py, name, title, msg, text }
sub scene_waclick {
  my ($t, $dur, $p) = @_; my $T = sub { d($t + shift) };
  my $in = '<div class="mini"><div class="mini-top"><span class="av sm">' . esc(substr($p->{name}, 0, 1)) . '</span>' . esc($p->{name}) . '</div>'
    . '<div class="mini-hero" style="' . crop($p->{image}, $p->{zoom} // 260, $p->{px} // 30, $p->{py} // 35) . '"></div>'
    . '<div class="mini-b"><b>' . esc($p->{title}) . '</b><i></i><i></i><i style="width:60%"></i>'
    . qq{<div class="wabtn" style="animation-delay:} . $T->(1.0) . '">' . icon('whatsapp') . 'Commander sur WhatsApp</div></div>'
    . qq{<div class="tap" style="left:251px;top:746px;animation-delay:} . $T->(.95) . '"></div></div>'
    . qq{<div class="washeet" style="animation-delay:} . $T->(1.4) . '"><div class="wah"><span class="av">' . esc(substr($p->{name}, 0, 1)) . '</span><div><b>' . esc($p->{name}) . '</b><small>en ligne</small></div></div>'
    . qq{<div class="wab"><div class="bub jb" style="top:40px;animation-delay:} . $T->(2.25) . '">' . esc($p->{msg}) . '</div></div>'
    . qq{<div class="wain"><span class="pre" style="animation-delay:} . $T->(2.2) . '">' . esc($p->{msg}) . '</span><i>' . icon('arrow-right') . '</i></div>'
    . qq{<div class="tap" style="left:454px;top:908px;animation-delay:} . $T->(2.05) . '"></div></div>';
  return phone_frame('p3', "animation:float2 ${dur}s ease-out " . d($t), $in) . big($p->{text}, $p->{top} // 1230, $t + .3, size => $p->{size} // 72, gap => .14);
}

# Écran verrouillé + notifications qui tombent. { time, date, items => [[icône, titre, texte], ...], red, gap, text }
sub scene_notifs {
  my ($t, $dur, $p) = @_; my $k = 0; my $gap = $p->{gap} // .5;
  my $in = '<div class="lock"><div class="lk-date">' . esc($p->{date} // 'lundi 21 décembre') . '</div><div class="lk-time">' . esc($p->{time} // '09:41') . '</div>';
  for my $it (@{ $p->{items} }) {
    $in .= '<div class="nt' . ($p->{red} ? ' red' : '') . '" style="top:' . (360 + 148 * $k) . 'px;animation-delay:' . d($t + .6 + $gap * $k++) . '"><span class="ni">' . icon($it->[0]) . '</span><div><b>' . esc($it->[1]) . '</b><small>' . esc($it->[2]) . '</small></div></div>';
  }
  return phone_frame('p3', "animation:float2 ${dur}s ease-out " . d($t), "$in</div>") . big($p->{text}, $p->{top} // 1230, $t + .3, size => $p->{size} // 74, gap => .14);
}

# Statut qui expire : anneau qui se vide, la photo s'efface. { image, zoom, px, py, label, text }
sub scene_stories {
  my ($t, $dur, $p) = @_;
  my $small = join '', map { my ($x, $y, $s) = @$_; qq{<div class="sto" style="left:${x}px;top:${y}px;width:${s}px;height:${s}px;animation-delay:} . d($t + .3 + .5 * $x / 1000) . ";animation-duration:${dur}s\"></div>" }
    ([90, 330, 150], [850, 300, 140], [60, 860, 130], [880, 830, 150]);
  my $fade = $t + $dur * .62;
  return $small . qq{<div class="ring"><svg viewBox="0 0 520 520"><defs><linearGradient id="rg" x1="0" x2="1"><stop offset="0" stop-color="#f9ce34"/><stop offset=".5" stop-color="#ee2a7b"/><stop offset="1" stop-color="#6228d7"/></linearGradient></defs>}
    . qq{<circle cx="260" cy="260" r="245" class="rtrack"/><circle cx="260" cy="260" r="245" class="rbar" style="animation-delay:} . d($t + .3) . ';animation-duration:' . sprintf('%.2f', $fade - $t - .3) . 's"/></svg>'
    . '<div class="rimg" style="' . crop($p->{image}, $p->{zoom}, $p->{px}, $p->{py}) . ';animation-delay:' . d($fade) . '"></div>'
    . qq{<div class="rlab" style="animation-delay:} . d($fade + .1) . '">' . icon('clock') . esc($p->{label}) . '</div></div>'
    . big($p->{text}, $p->{top} // 1180, $t + .35, size => $p->{size} // 74, gap => .13);
}

# Un lien partagé partout. { link, targets => [[icône, libellé], ...], text }
sub scene_share {
  my ($t, $dur, $p) = @_; my @tg = @{ $p->{targets} }; my $n = @tg;
  my $svg = ''; my $h = '';
  for my $k (0 .. $#tg) {
    my $x = 540 + ($k - ($n - 1) / 2) * 330; my $del = $t + .9 + .35 * $k;
    $svg .= qq{<path d="M540 600 C540 700 $x 680 $x 800" style="animation-delay:} . d($del - .3) . '"/>';
    $h .= qq{<div class="tgt" style="left:} . ($x - 140) . 'px;animation-delay:' . d($del) . '"><span>' . icon($tg[$k][0]) . '</span>' . esc($tg[$k][1]) . '</div>';
  }
  return qq{<svg class="links" viewBox="0 0 1080 1920">$svg</svg><div class="linkchip" style="animation-delay:} . d($t + .2) . '">' . icon('link') . esc($p->{link}) . "</div>$h"
    . big($p->{text}, $p->{top} // 1230, $t + .35, size => $p->{size} // 74, gap => .13);
}

# Comparaison avant / après. { left => [titre, [lignes]], right => [titre, [lignes]], text }
sub scene_versus {
  my ($t, $dur, $p) = @_;
  my $card = sub {
    my ($side, $d0, $c) = @_; my $k = 0; my $good = $side eq 'r';
    '<div class="vs-card ' . $side . '" style="animation-delay:' . d($d0) . '"><h4>' . esc($c->[0]) . '</h4>'
      . join('', map { '<p style="animation-delay:' . d($d0 + .35 + .22 * $k++) . '"><span>' . icon($good ? 'check' : 'x') . '</span>' . esc($_) . '</p>' } @{ $c->[1] }) . '</div>';
  };
  return $card->('l', $t + .2, $p->{left}) . $card->('r', $t + 1.0, $p->{right})
    . qq{<div class="vs" style="animation-delay:} . d($t + .8) . '">VS</div>' . big($p->{text}, $p->{top} // 1200, $t + .4, size => $p->{size} // 72, gap => .13);
}

# Compteurs qui tombent à zéro. { items => [[libellé, nombre], ...], text }
sub scene_counters {
  my ($t, $dur, $p) = @_; my $k = 0;
  my $h = join '', map {
    my $top = 380 + 210 * $k; my $br = $t + 1.2 + .4 * $k++;
    qq{<div class="cnt" style="top:${top}px;animation-delay:} . d($t + .2 + .15 * $k) . '"><span>' . esc($_->[0]) . '</span><b><em style="animation-delay:' . d($br) . '">' . esc($_->[1]) . '</em><i style="animation-delay:' . d($br + .1) . '">0</i></b></div>'
  } @{ $p->{items} };
  return $h . big($p->{text}, $p->{top} // 1100, $t + .4, size => $p->{size} // 76, gap => .13);
}

# Grande icône lumineuse + phrase. { icon, text, sub, color }
sub scene_badge {
  my ($t, $dur, $p) = @_;
  my $rings = join '', map { qq{<i style="animation-delay:} . d($t + .5 + .6 * $_) . '"></i>' } 0 .. 2;
  return qq{<div class="halo" style="animation-delay:} . d($t) . '"></div><div class="bdg ' . ($p->{color} // '') . '" style="animation-delay:' . d($t + .1) . "\">$rings<span>" . icon($p->{icon}) . '</span></div>'
    . big($p->{text}, $p->{top} // 980, $t + .5, size => $p->{size} // 82, gap => .13) . ($p->{sub} ? sub_($p->{sub}, ($p->{top} // 980) + 330, $t + 1.2) : '');
}

# Chaîne d'étapes reliées (réseaux -> site -> clients). { nodes => [[icône, titre, détail], ...], text }
sub scene_funnel {
  my ($t, $dur, $p) = @_; my $k = 0; my @n = @{ $p->{nodes} };
  my $h = '';
  for my $nd (@n) {
    my $top = 330 + 260 * $k; my $del = $t + .3 + .5 * $k;
    $h .= qq{<div class="fl-link" style="top:} . ($top - 90) . 'px;animation-delay:' . d($del - .25) . '"></div>' if $k;
    $h .= qq{<div class="fl-node" style="top:${top}px;animation-delay:} . d($del) . '"><span>' . icon($nd->[0]) . '</span><div><b>' . esc($nd->[1]) . '</b><small>' . esc($nd->[2]) . '</small></div></div>';
    $k++;
  }
  return $h . big($p->{text}, $p->{top} // 1180, $t + .4, size => $p->{size} // 74, gap => .13);
}

# Question puis gros tampon (FAUX !). { text, stamp, sub }
sub scene_stamp {
  my ($t, $dur, $p) = @_;
  return '<div class="shk" style="animation-delay:' . d($t + .85) . '">' . big($p->{text}, $p->{top} // 360, $t + .1, size => $p->{size} // 80, gap => .12)
    . qq{<div class="stampbig" style="animation-delay:} . d($t + .8) . '">' . esc($p->{stamp}) . '</div>'
    . ($p->{sub} ? sub_($p->{sub}, 1260, $t + 1.4) : '') . '</div>';
}

# Carte avec des épingles de restaurants. { query, places => [[nom, note, détail], ...], text, missing }
sub scene_map {
  my ($t, $dur, $p) = @_; my $k = 0;
  my @pin = ([150, 330], [360, 250], [300, 480]);
  my $pins = join '', map { my ($x, $y) = @{ $pin[$_] }; qq{<div class="pin" style="left:${x}px;top:${y}px;animation-delay:} . d($t + .9 + .3 * $_) . '"><span>' . ($_ + 1) . '</span></div>' } 0 .. $#{ $p->{places} };
  my $list = join '', map { qq{<div class="ml" style="animation-delay:} . d($t + 1.9 + .25 * $k++) . '"><b>' . esc($_->[0]) . '</b><small><em>★★★★★</em> ' . esc($_->[1]) . ' · ' . esc($_->[2]) . '</small></div>' } @{ $p->{places} };
  my $in = '<div class="map"><svg viewBox="0 0 508 978"><path class="riv" d="M-10 620 C120 560 200 700 330 640 S480 560 520 600"/>'
    . '<path class="rd big" d="M-10 200 L520 340 M120 -10 L240 990 M-10 760 L520 700"/><path class="rd" d="M380 -10 L330 990 M-10 470 L520 430 M-10 90 L300 160"/></svg>'
    . '<div class="search sm">' . icon('search') . '<span>' . esc($p->{query}) . "</span></div>$pins"
    . qq{<div class="msheet" style="animation-delay:} . d($t + 1.7) . '"><i class="grab"></i>' . $list . '</div></div>';
  return phone_frame('p3', "animation:float2 ${dur}s ease-out " . d($t), $in) . big($p->{text}, $p->{top} // 1230, $t + .3, size => $p->{size} // 74, gap => .14);
}

# Note et avis clients. { score, count, items => [[nom, avis], ...], text }
sub scene_reviews {
  my ($t, $dur, $p) = @_; my $k = 0;
  my $stars = join '', map { qq{<i style="animation-delay:} . d($t + .5 + .12 * $_) . '">★</i>' } 0 .. 4;
  my $h = qq{<div class="rv-head" style="animation-delay:} . d($t + .1) . '"><b>' . esc($p->{score}) . "</b><div><span>$stars</span><small>" . esc($p->{count}) . '</small></div></div>';
  for (@{ $p->{items} }) {
    $h .= '<div class="rv ' . ($k % 2 ? 'r' : 'l') . '" style="top:' . (580 + 190 * $k) . 'px;animation-delay:' . d($t + 1.0 + .45 * $k) . '"><span class="av">' . esc(substr($_->[0], 0, 1)) . '</span><div><b>' . esc($_->[0]) . ' <em>★★★★★</em></b><p>' . esc($_->[1]) . '</p></div></div>';
    $k++;
  }
  return $h . big($p->{text}, $p->{top} // 1210, $t + .35, size => $p->{size} // 72, gap => .13);
}

# Mise en ligne : barre de progression puis le site apparaît. { url, image, text }
sub scene_launch {
  my ($t, $dur, $p) = @_;
  return qq{<div class="floor" style="top:1050px"></div><div class="brw flat" style="animation-delay:} . d($t) . ";animation-duration:${dur}s\"><div class=\"bar\"><i></i><i></i><i></i><span>" . icon('globe') . esc($p->{url}) . '</span></div>'
    . qq{<div class="prog"><small>Mise en ligne…</small><div><i style="animation-delay:} . d($t + .4) . '"></i></div></div>'
    . qq{<div class="shot wipe" style="} . crop($p->{image}, $p->{zoom} // 135, 50, $p->{py} // 27) . ';animation-delay:' . d($t + 1.9) . '"></div></div>'
    . qq{<div class="live" style="animation-delay:} . d($t + 2.1) . '"><span>' . icon('check') . '</span>EN LIGNE</div>'
    . qq{<div class="spark" style="top:640px;animation-delay:} . d($t + 1.85) . '"></div>'
    . big($p->{text}, $p->{top} // 1200, $t + .35, size => $p->{size} // 76, gap => .13);
}

# Dernière image : petite blague + marque + WhatsApp. { text, sub }
sub scene_outro {
  my ($t, $dur, $p) = @_;
  return qq{<div class="burst" style="animation-delay:} . d($t) . '"></div>' . big($p->{text}, $p->{top} // 520, $t + .2, size => $p->{size} // 84, gap => .14)
    . ($p->{sub} ? sub_($p->{sub}, ($p->{top} // 520) + 420, $t + 1.0) : '')
    . qq{<div class="brand sm" style="top:1080px;animation-delay:} . d($t + .9) . qq{">$LOGO<div class="name">JB<b>DIGIT</b></div></div>}
    . qq{<div class="wa sm" style="animation:wa .7s cubic-bezier(.2,1.5,.4,1) } . d($t + 1.2) . '"><span class="ic">' . icon('whatsapp') . "</span>$PHONE</div>"
    . qq{<div class="sub fade" style="top:1400px;animation-delay:} . d($t + 1.5) . '">Lien en bio</div>';
}

my %SCENE = (hook => \&scene_hook, browser => \&scene_browser, photo => \&scene_photo, post => \&scene_post, waclick => \&scene_waclick,
  notifs => \&scene_notifs, stories => \&scene_stories, share => \&scene_share, versus => \&scene_versus, counters => \&scene_counters,
  badge => \&scene_badge, funnel => \&scene_funnel, stamp => \&scene_stamp, map => \&scene_map, reviews => \&scene_reviews,
  launch => \&scene_launch, outro => \&scene_outro,
  search => \&scene_search, sketch => \&scene_sketch, carousel => \&scene_carousel, devices => \&scene_devices,
  services => \&scene_services, checklist => \&scene_checklist, text => \&scene_text, stat => \&scene_stat, chat => \&scene_chat,
  checkout => \&scene_checkout, ranking => \&scene_ranking, growth => \&scene_growth, steps => \&scene_steps, cta => \&scene_cta);

# ------------------------------------------------------------------ styles communs
my $CSS = <<'CSS';
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:1080px;height:1920px;overflow:hidden;background:#050a1e}
body{position:relative;font-family:Manrope,sans-serif;color:#eef3ff}
*,*:before,*:after{animation-fill-mode:both!important}
.bg{position:absolute;inset:0;background:linear-gradient(170deg,#071233,#0a1840 50%,#040817)}
.glow{position:absolute;border-radius:50%;filter:blur(90px)}
.g1{width:900px;height:900px;left:-200px;top:200px;background:rgba(37,99,235,.45);animation:drift1 var(--total) linear 0s}
.g2{width:700px;height:700px;right:-250px;bottom:250px;background:rgba(95,211,230,.25);animation:drift2 var(--total) linear 0s}
@keyframes drift1{50%{transform:translate(380px,700px)}100%{transform:translate(-100px,200px)}} @keyframes drift2{50%{transform:translate(-420px,-600px)}100%{transform:translate(100px,-100px)}}
.grid{position:absolute;inset:0;background-image:linear-gradient(rgba(120,160,255,.08) 1px,transparent 1px),linear-gradient(90deg,rgba(120,160,255,.08) 1px,transparent 1px);background-size:72px 72px;-webkit-mask-image:radial-gradient(70% 60% at 50% 50%,#000 20%,transparent 85%)}
.scene{position:absolute;inset:0;animation-name:scene;animation-timing-function:linear}
@keyframes scene{0%{opacity:0;transform:scale(1.06)}7%{opacity:1;transform:scale(1)}93%{opacity:1;transform:scale(1)}100%{opacity:0;transform:scale(.97)}}
.last{animation-name:scenein}
@keyframes scenein{0%{opacity:0;transform:scale(1.08)}10%{opacity:1;transform:none}100%{opacity:1;transform:none}}
.big{position:absolute;left:60px;right:60px;text-align:center;font-family:Sora,sans-serif;font-weight:800;text-transform:uppercase;font-size:88px;line-height:1.05;letter-spacing:-1px;text-shadow:0 8px 40px rgba(0,0,0,.65)}
.w{display:inline-block;animation:pop .5s cubic-bezier(.2,1.5,.4,1)}
@keyframes pop{from{opacity:0;transform:translateY(46px) scale(.75);filter:blur(10px)}to{opacity:1;transform:none;filter:none}}
.ac{background:linear-gradient(90deg,#4b93fb,#5fd3e6);-webkit-background-clip:text;color:transparent;text-shadow:none;filter:drop-shadow(0 6px 26px rgba(75,147,251,.55))}
.sub{position:absolute;left:40px;right:40px;text-align:center;font-size:36px;font-weight:700;letter-spacing:3px;text-transform:uppercase;color:rgba(238,243,255,.85)}
.fade{animation:fadeup .6s ease-out}
@keyframes fadeup{from{opacity:0;transform:translateY(30px)}to{opacity:1;transform:none}}
.life{animation-name:life;animation-timing-function:ease-out}
@keyframes life{0%{opacity:0;transform:translateY(40px) scale(.9)}12%{opacity:1;transform:none}88%{opacity:1;transform:none}100%{opacity:0;transform:translateY(-30px)}}
.halo{position:absolute;left:50%;top:900px;width:1300px;height:1300px;margin:-650px;border-radius:50%;background:radial-gradient(circle,rgba(75,147,251,.4),transparent 60%);animation:pulse 1.4s ease-out}
/* téléphones */
.phone{position:absolute;border-radius:64px;padding:16px;background:linear-gradient(160deg,#3a4664,#0c1222);border:3px solid #6a7694;box-shadow:0 50px 120px rgba(0,0,0,.65),0 0 80px rgba(75,147,251,.35)}
.phone .in{position:relative;width:100%;height:100%;overflow:hidden;border-radius:50px;background:#fff}
.phone:after{content:"";position:absolute;top:30px;left:50%;width:130px;height:34px;margin-left:-65px;border-radius:20px;background:#05080f;z-index:3}
.p1{left:300px;top:170px;width:480px;height:960px}
.p3{left:270px;top:150px;width:540px;height:1010px}
@keyframes float1{0%{transform:translateY(80px) rotate(-6deg);opacity:0}15%{opacity:1}100%{transform:translateY(0) rotate(-2deg)}}
@keyframes float2{0%{transform:translateY(90px) scale(.94);opacity:0}18%{opacity:1;transform:none}100%{transform:translateY(-14px)}}
.gg{position:absolute;top:120px;left:0;right:0;text-align:center;font:700 64px/1 Manrope,sans-serif;letter-spacing:-2px;color:#4285f4}
.gg b{color:#ea4335}.gg i{color:#fbbc05;font-style:normal}.gg u{color:#34a853;text-decoration:none}
.gg.sm{top:90px;font-size:52px}
.search{position:absolute;top:220px;left:30px;right:30px;height:74px;border-radius:40px;border:2px solid #dfe1e5;box-shadow:0 4px 14px rgba(0,0,0,.08);display:flex;align-items:center;gap:12px;padding:0 20px;font-size:21px;font-weight:600;color:#202124;white-space:nowrap;overflow:hidden}
.search.sm{top:160px;height:60px;font-size:22px}
.search svg{width:28px;height:28px;color:#9aa0a6;flex:none}
.ch{animation:type .01s steps(1)}
@keyframes type{from{opacity:0}to{opacity:1}}
.caret{display:inline-block;width:3px;height:30px;background:#4285f4;margin-left:2px}
.res{position:absolute;left:34px;right:34px;animation:fadeup .4s ease-out}
.res i,.rk i{display:block;height:16px;border-radius:8px;background:#e8eaed;margin-top:12px}
.res i:first-child,.rk i:first-child{height:22px;width:70%;background:#c6dafc}
.q{position:absolute;left:34px;right:34px;top:780px;padding:22px;border:3px dashed #ea4335;border-radius:22px;text-align:center;font:800 28px/1.25 Manrope,sans-serif;color:#ea4335;animation:shake .6s ease-out}
@keyframes shake{0%{opacity:0;transform:scale(.6)}50%{opacity:1;transform:scale(1.08) rotate(-2deg)}75%{transform:rotate(2deg)}100%{opacity:1;transform:none}}
/* croquis */
.paper{position:absolute;left:140px;top:330px;width:800px;height:600px;border-radius:14px;background:#f4efe3;box-shadow:0 40px 100px rgba(0,0,0,.6);transform:rotate(-3deg);animation:fadeup .5s ease-out}
.paper svg{width:100%;height:100%}
.paper path,.paper rect,.paper line{fill:none;stroke:#2b2b33;stroke-width:4;stroke-linecap:round;stroke-dasharray:1400;animation:draw 1.3s ease-out}
@keyframes draw{from{stroke-dashoffset:1400}to{stroke-dashoffset:0}}
.reveal{position:absolute;left:90px;top:280px;width:900px;height:675px;border-radius:26px;overflow:hidden;box-shadow:0 40px 110px rgba(0,0,0,.7),0 0 0 3px rgba(95,211,230,.6);animation:wipe .9s cubic-bezier(.7,0,.2,1)}
@keyframes wipe{from{clip-path:circle(0% at 50% 50%)}to{clip-path:circle(80% at 50% 50%)}}
.reveal img,.card img{width:100%;height:100%;object-fit:cover}
.spark{position:absolute;left:50%;top:618px;width:20px;height:20px;margin:-10px;border-radius:50%;background:#5fd3e6;box-shadow:0 0 60px 30px rgba(95,211,230,.8);animation:burst .9s ease-out}
@keyframes burst{0%{opacity:0;transform:scale(.2)}30%{opacity:1}100%{opacity:0;transform:scale(9)}}
/* exemples */
.card{position:absolute;left:90px;top:300px;width:900px;height:675px;border-radius:26px;overflow:hidden;box-shadow:0 40px 110px rgba(0,0,0,.7);animation:slide 1.2s cubic-bezier(.2,.9,.2,1)}
@keyframes slide{from{transform:translateX(1100px) rotate(8deg)}to{transform:translateX(0) rotate(0)}}
.card img{animation:kb 4s linear}
@keyframes kb{from{transform:scale(1)}to{transform:scale(1.12)}}
/* appareils */
.stage{position:absolute;left:60px;right:60px;top:860px;height:640px}
.lap{position:absolute;left:0;top:0;width:820px}
.lid{padding:16px 16px 20px;border-radius:26px;background:linear-gradient(160deg,#2b3550,#0d1222);border:3px solid #56617d;box-shadow:0 40px 90px rgba(0,0,0,.6),0 0 70px rgba(75,147,251,.4)}
.scr{width:782px;height:489px;overflow:hidden;border-radius:8px;background:#0b1122}
.scr iframe{width:1440px;height:900px;border:0;transform:scale(.5431);transform-origin:0 0}
.deck{height:30px;margin:0 -50px;background:linear-gradient(#aeb7c9,#5c6680 60%,#2a3146);clip-path:polygon(4% 0,96% 0,100% 100%,0 100%);border-radius:0 0 20px 20px}
.p2{left:690px;top:150px;width:270px;height:550px;padding:11px;border-radius:44px}
.p2 .in{border-radius:34px;padding-top:40px;background:#0b1122}
.p2:after{top:22px;width:80px;height:22px;margin-left:-40px}
.p2 iframe{width:390px;height:700px;border:0;transform:scale(.6359);transform-origin:0 0}
.floor{position:absolute;left:100px;right:100px;top:1500px;height:120px;background:radial-gradient(50% 50% at 50% 50%,rgba(80,150,255,.55),transparent 70%);filter:blur(12px)}
.st{animation:rise 1s cubic-bezier(.2,.9,.2,1)}
@keyframes rise{from{opacity:0;transform:translateY(160px) scale(.9)}to{opacity:1;transform:none}}
.rotbox{position:absolute;left:0;right:0;top:560px;height:110px}
.rot{position:absolute;left:0;right:0;text-align:center;font-family:Sora,sans-serif;font-weight:800;font-size:96px;line-height:110px;background:linear-gradient(90deg,#4b93fb,#5fd3e6);-webkit-background-clip:text;color:transparent;animation-name:rot;animation-timing-function:ease-in-out}
.rot.last{animation-name:rotlast}
@keyframes rot{0%{opacity:0;transform:translateY(60px)}22%{opacity:1;transform:none}80%{opacity:1;transform:none}100%{opacity:0;transform:translateY(-60px)}}
@keyframes rotlast{0%{opacity:0;transform:translateY(60px)}22%{opacity:1;transform:none}100%{opacity:1;transform:none}}
/* cartes services, listes, étapes */
.svc{position:absolute;left:90px;right:90px;display:flex;align-items:center;gap:34px;padding:38px 40px;border-radius:34px;background:rgba(14,28,66,.78);border:2px solid rgba(120,170,255,.35);box-shadow:0 30px 70px rgba(0,0,0,.5);animation:svc .6s cubic-bezier(.2,1.3,.4,1)}
@keyframes svc{from{opacity:0;transform:translateX(-120px) scale(.9)}to{opacity:1;transform:none}}
.svc .ti{flex:none;display:grid;place-items:center;width:120px;height:120px;border-radius:30px;background:linear-gradient(135deg,#4b93fb,#5fd3e6);color:#071233}
.svc .ti svg{width:62px;height:62px}
.svc h3{font:800 46px/1.1 Sora,sans-serif}
.svc p{margin-top:8px;font-size:32px;font-weight:600;color:#9fd8ff}
.row{position:absolute;left:80px;right:80px;display:flex;align-items:center;gap:30px;padding:30px 36px;border-radius:30px;background:rgba(14,28,66,.78);border:2px solid rgba(120,170,255,.3);font:700 40px/1.2 Manrope,sans-serif;box-shadow:0 24px 60px rgba(0,0,0,.45);animation:svc .55s cubic-bezier(.2,1.3,.4,1)}
.mk{flex:none;display:grid;place-items:center;width:84px;height:84px;border-radius:50%;animation:stamp .5s cubic-bezier(.2,1.8,.4,1)}
.mk svg{width:48px;height:48px;stroke-width:3}
.mk.ok{background:#25d366;color:#fff;box-shadow:0 0 34px rgba(37,211,102,.55)}
.mk.no{background:#ef4444;color:#fff;box-shadow:0 0 34px rgba(239,68,68,.5)}
@keyframes stamp{from{transform:scale(0) rotate(-90deg)}to{transform:none}}
.tl{position:absolute;left:161px;top:560px;width:6px;height:840px;border-radius:6px;background:linear-gradient(#4b93fb,#5fd3e6);transform-origin:top;animation-name:grow;animation-timing-function:linear}
@keyframes grow{from{transform:scaleY(0)}to{transform:scaleY(1)}}
.stp{position:absolute;left:110px;right:70px;display:flex;align-items:center;gap:40px;font:700 42px/1.2 Manrope,sans-serif;animation:svc .5s cubic-bezier(.2,1.3,.4,1)}
.num{flex:none;display:grid;place-items:center;width:110px;height:110px;border-radius:50%;background:linear-gradient(135deg,#4b93fb,#5fd3e6);color:#071233;font:800 50px/1 Sora,sans-serif;box-shadow:0 0 40px rgba(75,147,251,.6)}
/* prix */
.stat{position:absolute;left:0;right:0;top:780px;text-align:center;font:800 140px/1 Sora,sans-serif;letter-spacing:-6px;background:linear-gradient(90deg,#4b93fb,#5fd3e6);-webkit-background-clip:text;color:transparent;filter:drop-shadow(0 10px 50px rgba(75,147,251,.6));animation:zoom .8s cubic-bezier(.2,1.5,.4,1)}
@keyframes zoom{from{opacity:0;transform:scale(.4)}to{opacity:1;transform:none}}
/* WhatsApp */
.p3 .in{background:#efeae2}
.wah{position:absolute;left:0;right:0;top:0;height:150px;padding:76px 26px 0;display:flex;align-items:center;gap:16px;background:#075e54;color:#fff;z-index:2}
.wah .logo{width:56px;height:56px}
.wah b{display:block;font-size:28px}.wah small{font-size:20px;opacity:.8}
.wab{position:absolute;left:0;right:0;top:150px;bottom:0}
.bub{position:absolute;max-width:400px;padding:16px 22px;border-radius:22px;font:600 28px/1.35 Manrope,sans-serif;color:#111b21;box-shadow:0 2px 4px rgba(0,0,0,.12);animation:bub .35s cubic-bezier(.2,1.5,.4,1)}
.bub.cl{left:22px;background:#fff;border-top-left-radius:6px;transform-origin:left top}
.bub.jb{right:22px;background:#d9fdd3;border-top-right-radius:6px;transform-origin:right top}
@keyframes bub{from{opacity:0;transform:scale(.4)}to{opacity:1;transform:none}}
.dots{position:absolute;right:22px;display:flex;gap:8px;padding:20px 24px;border-radius:22px;background:#d9fdd3;animation:dots .45s steps(1)}
.dots i{width:12px;height:12px;border-radius:50%;background:#7a9a7a}
@keyframes dots{0%{opacity:0}2%{opacity:1}98%{opacity:1}100%{opacity:0}}
/* boutique + paiement */
.shop{position:absolute;inset:0;background:#fff}
.sh-top{height:150px;padding:86px 30px 0;font:800 30px/1 Sora,sans-serif;color:#1d1d1f}
.prod{margin:10px 30px;height:420px;border-radius:26px;background:repeating-linear-gradient(45deg,#d9822b 0 26px,#1f6f5c 26px 52px,#f2c14e 52px 78px,#7a2e2e 78px 104px)}
.sh-b{padding:10px 30px}.sh-b b{display:block;font:800 36px/1.2 Sora,sans-serif;color:#1d1d1f}.sh-b span{font-size:30px;font-weight:800;color:#0f8b5f}
.btn-add{margin-top:24px;height:84px;border-radius:20px;background:#111;color:#fff;display:grid;place-items:center;font:800 30px/1 Manrope,sans-serif;animation:press .3s ease-out}
@keyframes press{50%{transform:scale(.94)}}
.tap{position:absolute;left:240px;top:760px;width:70px;height:70px;margin:-35px;border-radius:50%;background:rgba(75,147,251,.55);animation:ripple .6s ease-out}
@keyframes ripple{0%{opacity:0;transform:scale(.3)}30%{opacity:1}100%{opacity:0;transform:scale(2.2)}}
.sheet{position:absolute;left:0;right:0;bottom:0;height:560px;padding:36px 30px;border-radius:40px 40px 0 0;background:#fff;box-shadow:0 -20px 60px rgba(0,0,0,.25);animation:sheet .5s cubic-bezier(.2,.9,.2,1);z-index:2}
@keyframes sheet{from{transform:translateY(600px)}to{transform:none}}
.sheet b{display:block;margin-bottom:24px;font:800 34px/1 Sora,sans-serif;color:#111}
.opt{display:flex;align-items:center;gap:20px;margin-top:18px;padding:22px;border-radius:22px;border:3px solid #e6e6e6;font:700 28px/1 Manrope,sans-serif;color:#222}
.opt i{display:grid;place-items:center;width:84px;height:56px;border-radius:12px;font:800 20px/1 Manrope,sans-serif;font-style:normal}
.momo i{background:#ffcb05;color:#003b5c}.moov i{background:#0066b3;color:#fff}.card i{background:#222;color:#fff}
.momo{animation:sel .3s ease-out}
@keyframes sel{to{border-color:#ffcb05;background:#fff8d6}}
.paid{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:30px;background:#fff;font:800 44px/1 Sora,sans-serif;color:#0f8b5f;z-index:3;animation:fadeup .4s ease-out}
.paid span{display:grid;place-items:center;width:170px;height:170px;border-radius:50%;background:#25d366;color:#fff;animation:stamp .6s cubic-bezier(.2,1.8,.4,1)}
.paid svg{width:100px;height:100px;stroke-width:3}
.notif{position:absolute;left:18px;right:18px;top:70px;display:flex;align-items:center;gap:18px;padding:22px;border-radius:30px;background:rgba(255,255,255,.95);box-shadow:0 20px 50px rgba(0,0,0,.3);z-index:4;animation:notif .5s cubic-bezier(.2,1.4,.4,1)}
@keyframes notif{from{opacity:0;transform:translateY(-180px)}to{opacity:1;transform:none}}
.notif .logo{width:64px;height:64px}.notif b{display:block;font:800 28px/1.2 Manrope,sans-serif;color:#111}.notif small{font-size:24px;color:#555}
/* classement Google */
.rk{position:absolute;left:30px;right:30px;height:112px;padding:6px 24px;border-radius:20px;background:#fff;border:2px solid #eee}
.rk.me{display:flex;flex-direction:column;justify-content:center;background:#eaf2ff;border:3px solid #4b93fb;box-shadow:0 14px 40px rgba(75,147,251,.35);z-index:2}
.rk.me b{font:800 30px/1.2 Sora,sans-serif;color:#1a0dab}.rk.me small{font-size:22px;color:#0f8b5f;font-weight:700}
.rk .up{position:absolute;right:22px;top:26px;display:grid;place-items:center;width:58px;height:58px;border-radius:50%;background:#25d366;color:#fff}
.rk .up svg{width:34px;height:34px;stroke-width:2.6}
/* courbe */
.chart{position:absolute;left:90px;top:620px;width:900px;height:500px;animation:fadeup .5s ease-out}
.chart svg{width:100%;height:100%;overflow:visible}
.ln{fill:none;stroke:#5fd3e6;stroke-width:10;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1300;filter:drop-shadow(0 0 16px rgba(95,211,230,.8));animation:draw2 1.4s ease-out}
@keyframes draw2{from{stroke-dashoffset:1300}to{stroke-dashoffset:0}}
.area{animation:fadeup .8s ease-out}
.chips{position:absolute;left:60px;right:60px;top:1230px;display:flex;flex-wrap:wrap;justify-content:center;gap:20px}
.chips span{display:flex;align-items:center;gap:14px;padding:20px 30px;border-radius:999px;background:rgba(14,28,66,.85);border:2px solid rgba(95,211,230,.5);font:700 34px/1 Manrope,sans-serif;animation:svc .5s cubic-bezier(.2,1.3,.4,1)}
.chips svg{width:36px;height:36px;color:#25d366}
/* appel à l'action */
.burst{position:absolute;left:50%;top:860px;width:1400px;height:1400px;margin:-700px;border-radius:50%;background:radial-gradient(circle,rgba(75,147,251,.45),transparent 60%);animation:pulse 3.4s ease-out}
@keyframes pulse{from{transform:scale(.3);opacity:0}30%{opacity:1}to{transform:scale(1);opacity:.8}}
.brand{position:absolute;left:0;right:0;top:330px;display:flex;justify-content:center;align-items:center;gap:26px;animation:fadeup .6s ease-out}
.logo{width:120px;height:120px;filter:drop-shadow(0 14px 40px rgba(75,147,251,.6))}
.name{font:800 110px/1 Sora,sans-serif;letter-spacing:-4px}
.name b{background:linear-gradient(90deg,#4b93fb,#5fd3e6);-webkit-background-clip:text;color:transparent}
.wa{position:absolute;left:50%;top:1150px;transform:translateX(-50%);display:flex;align-items:center;gap:22px;padding:24px 44px 24px 24px;border-radius:999px;background:#25d366;color:#fff;font:800 52px/1 Sora,sans-serif;white-space:nowrap;box-shadow:0 20px 60px rgba(37,211,102,.5)}
.wa .ic{display:grid;place-items:center;width:84px;height:84px;border-radius:50%;background:#fff;color:#25d366}
.wa svg{width:54px;height:54px}
@keyframes wa{from{opacity:0;transform:translateX(-50%) scale(.5)}to{opacity:1;transform:translateX(-50%) scale(1)}}
@keyframes beat{50%{transform:translateX(-50%) scale(1.06)}}
.handles{position:absolute;left:0;right:0;top:1330px;display:flex;justify-content:center;gap:26px;font-size:32px;font-weight:700;color:rgba(238,243,255,.9)}
.handles span{display:flex;align-items:center;gap:10px;animation:fadeup .5s ease-out}
.handles svg{width:38px;height:38px}
CSS
my $PRO_CSS = slurp("$dir/pro.css");

# ------------------------------------------------------------------ assemblage et rendu
# ------------------------------------------------------------------ voix off (synthèse vocale macOS)
# Voix off. « naturelle-1/2/3 » = voix Siri du Mac (bien plus humaines), sinon une voix de « say » (Thomas, Jacques…)
#   JBDIGIT_VOIX=naturelle-1 perl tools/video/video.pl 2-boutique-en-ligne
my %NATURAL = (
  'naturelle-1' => 'com.apple.siri.natural.Daniel',
  'naturelle-2' => 'com.apple.siri.natural.fr-FR-C',
  'naturelle-3' => 'com.apple.ttsbundle.gryphon-neural_fr-FR-D_fr-FR_premium',
);
my $VOICE = $ENV{JBDIGIT_VOIX} // 'Thomas';
my $RATE  = 198;                               # mots par minute (voix « say »)
my $NRATE = $ENV{JBDIGIT_DEBIT} // 0.5;          # débit des voix naturelles (0,5 = normal)
# Prononciation : la voix lit mal certains mots, on les lui écrit comme ils se disent.
# Dans les scénarios, on écrit les mots normalement (WhatsApp, JBDigit…).
my @SAY_AS = (
  [qr/\bWhatsApp\b/i, 'Ouatsape'],
  [qr/\bJBDigit\b/i,  'Jé-Bé Dijite'],
  [qr/\bMoMo\b/,      'Momo'],
  [qr/01 97 30 79 77/, "zéro un, quatre-vingt-dix-sept, trente, soixante-dix-neuf, soixante-dix-sept"],
);
sub raw_clip {
  my ($text) = @_;
  $text =~ s/$_->[0]/$_->[1]/g for @SAY_AS;
  require Digest::MD5; require Encode;
  my $id = Digest::MD5::md5_hex(Encode::encode('UTF-8', "$VOICE|$RATE|$NRATE|$text"));
  my $wav = "$dir/build/voix/$id.wav";
  unless (-s $wav) {
    mkdir "$dir/build/voix";
    my $aiff = "$dir/build/voix/$id.aiff";
    if (my $vid = $NATURAL{$VOICE}) {
      $aiff = "$dir/build/voix/$id.caf";
      open my $jf, '>:encoding(UTF-8)', "$dir/build/voix/$id.tsv" or die $!;
      print $jf join("\t", $vid, $NRATE, 1.0, $text, $aiff), "\n"; close $jf;
      system("swift \"$dir/tts.swift\" \"$dir/build/voix/$id.tsv\" >/dev/null 2>&1");
      unlink "$dir/build/voix/$id.tsv";
      # voix naturelle : blancs coupés et volume remis à niveau, comme une voix enregistrée
      (-s $aiff && tidy_wav($aiff, $wav)) or die "Synthèse vocale impossible (voix « $VOICE »)\n";
    } else {
      system('say', '-v', $VOICE, '-r', $RATE, '-o', $aiff, '--', Encode::encode('UTF-8', $text)) == 0 or die "Synthèse vocale impossible (voix « $VOICE »)\n";
      system('afconvert', '-f', 'WAVE', '-d', 'LEI16@44100', '-c', '1', $aiff, $wav) == 0 or die "Conversion audio impossible\n";
    }
    unlink $aiff;
  }
  my ($secs) = `afinfo "$wav"` =~ /estimated duration: ([\d.]+)/;
  return ($wav, $secs // 0);
}

# Jeu de voix : la voix du Mac lit tout sur le même ton, on la retravaille après coup (voixfx.swift).
# Dans un scénario : ton => 'sourire' pour toute la phrase, et des repères dans le texte pour changer en cours de route :
#   voice => "Et change ton mot de passe. [bas] Sérieusement. [rire]"
# Tons : hauteur (cents), débit (1 = normal), volume (dB), brillance (dB, plus = voix plus « souriante »)
my %TON = (
  normal  => [0,   1.00,  0,   0],
  sourire => [60,  1.03,  .5,  3],    # on entend le sourire : voix un peu plus haute et plus claire
  energie => [100, 1.06,  1.5, 3],    # ça s'emballe
  fort    => [40,  1.00,  2.5, 2],    # on appuie, on monte le son
  bas     => [-90, .95,  -6,  -3],    # confidence, à voix basse
  grave   => [-60, .93,   0,  -1],    # sérieux, dramatique
  lent    => [0,   .90,   0,   0],    # on pose les mots
  doute   => [30,  .96,  -2,   0],    # hésitation, question
);
my %RIRE = (rire => [420, 5, -1], petitrire => [300, 3, -3]);   # hauteur de départ, éclats, volume
our $VOIXFX = 2;   # version du traitement (change le cache)
sub strip_marks { (my $t = shift) =~ s/\s*\[\w+\]\s*/ /g; $t =~ s/^\s+|\s+$//g; $t =~ s/ {2,}/ /g; $t }
sub voice_clip {
  my ($text, $ton) = @_;
  $ton //= 'normal';
  return raw_clip($text) if $ton eq 'normal' && $text !~ /\[\w+\]/;
  my @plan; my $cur = $ton;
  for my $tok (split /(\[\w+\])/, $text) {
    if ($tok =~ /^\[(\w+)\]$/) {
      my $m = $1;
      if ($TON{$m}) { $cur = $m }
      elsif ($m eq 'pause') { $plan[-1][6] = .4 if @plan }
      elsif (my $r = $RIRE{$m}) { my ($syl) = raw_clip('Ha !'); push @plan, ['rire', $syl, $r->[0], $r->[1], $r->[2], 3, .1] }
      else { die "Repère de voix inconnu « [$m] »\n" }
      next;
    }
    $tok =~ s/^\s+|\s+$//g; next unless length $tok;
    my ($w) = raw_clip($tok); my $p = $TON{$cur} or die "Ton de voix inconnu « $cur »\n";
    push @plan, ['seg', $w, @$p, .06];
  }
  $plan[-1][6] = 0 if @plan;
  my $tsv = join '', map { join("\t", @$_) . "\n" } @plan;
  require Digest::MD5; require Encode;
  my $wav = "$dir/build/voix/fx-" . Digest::MD5::md5_hex(Encode::encode('UTF-8', "$VOIXFX|$tsv")) . '.wav';
  unless (-s $wav) {
    my $bin = "$dir/build/voixfx";
    if (!-x $bin || -M "$dir/voixfx.swift" < -M $bin) { system('swiftc', '-O', "$dir/voixfx.swift", '-o', $bin) == 0 or die "Compilation de voixfx impossible\n" }
    open my $o, '>:encoding(UTF-8)', "$wav.tsv" or die $!; print $o $tsv; close $o;
    system($bin, $wav, "$wav.tsv") == 0 or die "Jeu de voix impossible\n";
    unlink "$wav.tsv";
  }
  my ($secs) = `afinfo "$wav"` =~ /estimated duration: ([\d.]+)/;
  return ($wav, $secs // 0);
}

# Événements sonores de chaque scène (même minutage que les animations)
our @EV;
sub ev { push @EV, { t => 0 + sprintf('%.3f', $_[0]), k => $_[1], (defined $_[2] ? (d => 0 + $_[2]) : ()), ($_[3] ? (f => $_[3]) : ()) } }
sub scene_events {
  my ($type, $t, $dur, $p) = @_;
  if ($type eq 'search') {
    my $i = 0; for (split //, $p->{query}) { ev($t + .35 + .045 * $i, 'tick') unless $_ eq ' '; $i++ }
    ev($t + 2.15, 'alert');
  } elsif ($type eq 'checklist') {
    my $n = @{ $p->{items} }; my $g = ($dur - 1.4) / $n; $g = .55 if $g > .55;
    ev($t + .7 + $g * $_, $p->{cross} ? 'rowx' : 'row') for 0 .. $n - 1;
  } elsif ($type eq 'sketch') { ev($t + .15, 'scratch', 1.2); ev($t + 1.55, 'sparkle');
  } elsif ($type eq 'carousel') { my $n = @{ $p->{images} }; ev($t + $dur / $n * $_, 'slide') for 1 .. $n - 1;
  } elsif ($type eq 'devices') { my $n = @{ $p->{words} }; my $g = ($dur - 1.1) / $n; ev($t + .1, 'rise'); ev($t + 1.0 + $g * $_, 'pop') for 0 .. $n - 1;
  } elsif ($type eq 'services') { ev($t + .5 + .35 * $_, 'row') for 0 .. $#{ $p->{items} };
  } elsif ($type eq 'steps') { my $n = @{ $p->{items} }; my $g = ($dur - 1.3) / $n; $g = .6 if $g > .6; ev($t + .6 + $g * $_, 'row') for 0 .. $n - 1;
  } elsif ($type eq 'stat') { ev($t + .6, 'stat');
  } elsif ($type eq 'chat') { my $g = $p->{gap} // .8; my $k = 0; ev($t + .5 + $g * $k++, $_->[0] eq 'out' ? 'bubble_out' : 'bubble_in') for @{ $p->{msgs} };
  } elsif ($type eq 'checkout') { ev($t + .95, 'tap'); ev($t + 1.35, 'sheet'); ev($t + 2.05, 'tap'); ev($t + 2.95, 'success'); ev($t + 3.4, 'notif');
  } elsif ($type eq 'ranking') { ev($t + .95, 'climb', 1.8);
  } elsif ($type eq 'growth') { ev($t + .4, 'chart', 1.4); ev($t + 1.4 + .3 * $_, 'pop') for 0 .. $#{ $p->{labels} };
  } elsif ($type eq 'cta') { ev($t + 1.4, 'ding'); ev($t + 1.8 + .15 * $_, 'pop') for 0 .. 2;
  } elsif ($type eq 'hook') { ev($t + .05, 'stat');
  } elsif ($type eq 'browser') { ev($t + .05, 'rise'); ev($t + 1.0, 'alert') unless $p->{image};
  } elsif ($type eq 'photo') { ev($t, 'slide'); ev($t + .9, 'alert');
  } elsif ($type eq 'post') { if (($p->{mode} // '') eq 'gone') { ev($t + 1.2, 'scratch', .4); ev($t + 1.5, 'alert') } else { ev($t + 1.1, 'pop') }
  } elsif ($type eq 'waclick') { ev($t + .95, 'tap'); ev($t + 1.4, 'sheet'); ev($t + 2.05, 'tap'); ev($t + 2.25, 'bubble_out');
  } elsif ($type eq 'notifs') { my $g = $p->{gap} // .5; ev($t + .6 + $g * $_, $p->{red} ? 'alert' : 'notif') for 0 .. $#{ $p->{items} };
  } elsif ($type eq 'stories') { ev($t + $dur * .62, 'sheet');
  } elsif ($type eq 'share') { ev($t + .2, 'pop'); ev($t + .9 + .35 * $_, 'row') for 0 .. $#{ $p->{targets} };
  } elsif ($type eq 'versus') { ev($t + .2, 'slide'); ev($t + .8, 'stat'); ev($t + 1.0, 'slide');
  } elsif ($type eq 'counters') { ev($t + 1.2 + .4 * $_, 'rowx') for 0 .. $#{ $p->{items} };
  } elsif ($type eq 'badge') { ev($t + .1, 'stat');
  } elsif ($type eq 'funnel') { ev($t + .3 + .5 * $_, 'row') for 0 .. $#{ $p->{nodes} };
  } elsif ($type eq 'stamp') { ev($t + .8, 'stat');
  } elsif ($type eq 'map') { ev($t + .9 + .3 * $_, 'pop') for 0 .. $#{ $p->{places} }; ev($t + 1.7, 'sheet');
  } elsif ($type eq 'reviews') { ev($t + .5, 'sparkle'); ev($t + 1.0 + .45 * $_, 'row') for 0 .. $#{ $p->{items} };
  } elsif ($type eq 'launch') { ev($t + .4, 'chart', 1.4); ev($t + 1.9, 'success');
  } elsif ($type eq 'outro') { ev($t + 1.2, 'ding');
  }
}

# ------------------------------------------------------------------ ta propre voix
# Dépose tes enregistrements dans  voix-off/<nom de la vidéo>/01.m4a, 02.m4a…  (un fichier par scène qui a une voix,
# numéroté comme dans voix-off/<nom>/texte-a-lire.txt). Formats : m4a (Dictaphone), mp3, wav, aiff, caf.
# Un fichier présent remplace la voix de synthèse pour cette phrase ; les autres phrases gardent la voix du Mac.
sub own_voice {
  my ($name, $n) = @_;
  my ($src) = grep { -s } map { sprintf('%s/voix-off/%s/%02d.%s', $root, $name, $n, $_) } qw(m4a mp3 wav aiff aif caf M4A MP3 WAV);
  return unless $src;
  require Digest::MD5;
  my @st = stat $src;
  my $id = Digest::MD5::md5_hex("$src|$st[7]|$st[9]");
  my $wav = "$dir/build/voix/perso-$id.wav";
  unless (-s $wav) {
    mkdir "$dir/build/voix";
    tidy_wav($src, $wav) or die "Impossible de lire ton enregistrement : $src\n";
  }
  my ($secs) = `afinfo "$wav"` =~ /estimated duration: ([\d.]+)/;
  print "  voix perso : ", $src =~ s{.*/voix-off/}{voix-off/}r, "\n";
  return ($wav, $secs // 0);
}

# Convertit en WAV 44,1 kHz mono, coupe les blancs du début et de la fin, remet le volume à niveau
sub tidy_wav {
  my ($src, $wav) = @_;
  my $tmp = "$wav.brut.wav";
  system('afconvert', '-f', 'WAVE', '-d', 'LEI16@44100', '-c', '1', $src, $tmp) == 0 or return 0;
  open my $f, '<:raw', $tmp or return 0; local $/; my $d = <$f>; close $f; unlink $tmp;
  my $p = index($d, 'data'); my $len = unpack('V', substr($d, $p + 4, 4));
  my @s = unpack('s<*', substr($d, $p + 8, $len));
  my $peak = 1; $peak < abs($_) and $peak = abs($_) for @s;
  my $thr = $peak * .06; my ($a, $b) = (0, $#s);
  $a++ while $a < $#s && abs($s[$a]) < $thr;
  $b-- while $b > $a && abs($s[$b]) < $thr;
  $a = $a > 4410 ? $a - 4410 : 0; $b = $b + 6615 < $#s ? $b + 6615 : $#s;   # garde 0,1 s avant et 0,15 s après
  my $g = 29000 / $peak;
  my $pcm = pack('s<*', map { my $x = int($s[$_] * $g); $x > 32767 ? 32767 : $x < -32768 ? -32768 : $x } $a .. $b);
  open my $o, '>:raw', $wav or return 0;
  print $o 'RIFF', pack('V', 36 + length $pcm), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, 44100, 88200, 2, 16), 'data', pack('V', length $pcm), $pcm;
  close $o;
  return 1;
}

# Fiche des phrases à enregistrer : voix-off/<nom>/texte-a-lire.txt
sub write_reading_sheet {
  my ($name, @lines) = @_;
  my $d = "$root/voix-off/$name";
  require File::Path; File::Path::make_path($d);
  open my $o, '>:encoding(UTF-8)', "$d/texte-a-lire.txt" or return;
  print $o "Phrases à enregistrer pour la vidéo « $name »\n",
    "Un fichier par phrase, nommé avec son numéro (01.m4a, 02.m4a…), à déposer dans ce dossier.\n",
    "Parle avec énergie, sans pause au début ni à la fin. Puis relance : perl tools/video/video.pl $name\n\n";
  for (@lines) { (my $l = $_->[1]) =~ s{zéro un quatre-vingt-dix-sept trente soixante-dix-neuf soixante-dix-sept}{01 97 30 79 77}; printf $o "%02d  %s\n", $_->[0], $l }
  close $o;
}

# Sous-titres dynamiques : la phrase dite, en petits morceaux, les mots s'allument au rythme de la voix.
sub captions {
  my ($text, $t0, $len) = @_;
  (my $s = $text) =~ s/(\d\d)(?: (?=\d\d\b))/$1\x{a0}/g;          # un numéro de téléphone reste d'un seul tenant
  my @w = split /\s+/, $s; my @chunks = ([]); my $chars = 0;
  for my $w (@w) {
    my $c = $chunks[-1];
    if (@$c && ($chars + length($w) > 24 || @$c >= 5)) { push @chunks, []; $c = $chunks[-1]; $chars = 0 }
    push @$c, $w; $chars += length($w) + 1;
    if ($w =~ /[.?!…:]$/ && $w ne $w[-1]) { push @chunks, []; $chars = 0 }
  }
  @chunks = grep { @$_ } @chunks;
  # poids de chaque mot : ses lettres + une petite pause après la ponctuation
  my $wt = sub { my $w = shift; length($w) + 2 + ($w =~ /[.?!…]$/ ? 7 : $w =~ /[,:;]$/ ? 4 : 0) };
  my $tot = 0; $tot += $wt->($_) for @w; my $u = $len / ($tot || 1);
  my $h = ''; my $tt = $t0;
  for my $c (@chunks) {
    my $start = $tt; my $inner = '';
    for my $w (@$c) { $inner .= qq{<span class="cw" style="animation-delay:} . d($tt) . '">' . esc($w) . '</span> '; $tt += $wt->($w) * $u }
    my $dur = $tt - $start + ($c == $chunks[-1] ? .25 : 0);
    $h .= qq{<div class="cap" style="animation-delay:} . d($start - .05) . ';animation-duration:' . sprintf('%.2f', $dur) . "s\"><span>$inner</span></div>";
  }
  return $h;
}

sub build_page {
  my ($name, $spec) = @_;
  my $pro = ($spec->{design} // '') eq 'pro';
  my $t = 0; my $html = ''; my @starts; my @sheet; my $vn = 0; my $caps = ''; my $fx = ''; my $cta;
  @EV = ();
  my @sc = @{ $spec->{scenes} };
  my @tr = qw(tz tw tr);
  for my $k (0 .. $#sc) {
    my ($type, $dur, $p) = @{ $sc[$k] };
    my $fn = $SCENE{$type} or die "$name : type de scène inconnu « $type »\n";
    # la scène dure au moins le temps que la voix lise son texte
    if (defined $p->{voice} && length $p->{voice}) {
      my $off = $type eq 'cta' ? .5 : .3;
      push @sheet, [++$vn, strip_marks($p->{voice})];
      my ($wav, $vd) = own_voice($name, $vn);
      ($wav, $vd) = voice_clip($p->{voice}, $p->{ton}) unless $wav;
      my $need = $off + $vd + ($k == $#sc ? 1.2 : .4);
      $dur = sprintf('%.2f', $need) if $need > $dur;
      ev($t + $off, 'voice', $vd, $wav);
      $caps .= captions($p->{caption} // strip_marks($p->{voice}), $t + $off, $vd) if $pro && $spec->{soustitres};   # sous-titres : seulement sur demande (le texte est déjà à l'écran)
    }
    push @starts, $t;
    $cta = $t if $type eq 'cta';
    ev($t, 'whoosh') if $k > 0;
    scene_events($type, $t, $dur, $p);
    my $cls = $k == $#sc ? 'scene last' : 'scene';
    my $inner = $fn->($t, $dur, $p);
    if ($pro) {
      $cls .= ' ' . $tr[$k % 3];
      # caméra qui dérive lentement en 3D + éclair lumineux au changement de scène
      $inner = '<div class="cam c' . ($k % 3) . '" style="animation-delay:' . d($t) . ";animation-duration:${dur}s\">$inner</div>";
      $inner .= '<div class="tag ' . ($p->{tagc} // 'red') . '" style="animation-delay:' . d($t + .15) . '">' . esc($p->{tag}) . '</div>' if $p->{tag};
      $fx .= '<div class="flash" style="animation-delay:' . d($t - .12) . '"></div>' if $k;
    }
    $html .= qq{\n<section class="$cls" data-type="$type" style="animation-delay:} . d($t) . ";animation-duration:${dur}s\">$inner</section>";
    $t += $dur;
  }
  write_reading_sheet($name, @sheet) if @sheet;
  $spec->{_audio} = { duration => 0 + sprintf('%.3f', $t), style => $spec->{music} // 'agence', drop => $starts[1] // 0, cta => $cta // $starts[-1], events => [@EV] };
  my $over = $pro ? qq{$fx<div class="caps">$caps</div><div class="vig"></div><div class="grain"></div>} : '';
  my $page = qq{<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Manrope:wght\@500;600;700;800&family=Sora:wght\@600;700;800&display=block" rel="stylesheet">
<style>$CSS$PRO_CSS</style></head><body class="} . ($pro ? 'pro' : '') . qq{" style="--total:${t}s">
<div class="bg"></div><div class="glow g1"></div><div class="glow g2"></div><div class="grid"></div>$html$over
<script>window.seek=function(t){document.getAnimations().forEach(function(a){a.pause();a.currentTime=t*1000;});return t;};seek(0);</script>
</body></html>};
  return ($page, $t);
}

my @frames; my @names; my $SOUND_ONLY = 0; my $SHEETS_ONLY = 0;
for (my $i = 0; $i < @ARGV; $i++) { if ($ARGV[$i] eq '--son') { $SOUND_ONLY = 1; next } if ($ARGV[$i] eq '--textes') { $SHEETS_ONLY = 1; next } if ($ARGV[$i] eq '--frame') { @frames = @ARGV[$i + 1 .. $#ARGV]; last } push @names, $ARGV[$i]; }
@names = map { basename($_, '.pl') } sort(bsd_glob("$dir/videos/*.pl")) unless @names;
mkdir "$dir/build"; mkdir "$root/exports"; mkdir "$root/exports/videos";

for my $name (@names) {
  my $file = "$dir/videos/$name.pl";
  my $spec = do $file or die "Scénario illisible : $file\n" . ($@ || $!) . "\n";
  my ($page, $total) = build_page($name, $spec);
  if ($SHEETS_ONLY) { print "voix-off/$name/texte-a-lire.txt\n"; next }
  my $html = "$dir/build/$name.html";
  open my $o, '>:encoding(UTF-8)', $html or die; print $o $page; close $o;
  my $out = "$root/exports/videos/pub-jbdigit-$name.mp4";
  my $mute = "$dir/build/$name-muet.mp4";
  printf "%s : %.1f s, %d scènes, musique « %s », voix « %s »\n", $name, $total, scalar @{ $spec->{scenes} }, $spec->{_audio}{style}, $VOICE;
  if (@frames) { system('swift', "$dir/render.swift", $html, $out, $total, $FPS, '--frame', @frames) == 0 or die "Rendu échoué : $name\n"; next; }

  # 1. image (sautée avec --son si la vidéo muette existe déjà)
  unless ($SOUND_ONLY) {
    system('swift', "$dir/render.swift", $html, $mute, $total, $FPS) == 0 or die "Rendu échoué : $name\n";
  }
  # 2. son : musique + effets + voix
  my $bin = "$dir/build/audio";
  if (!-x $bin || -M "$dir/audio.swift" < -M $bin) { system('swiftc', '-O', "$dir/audio.swift", '-o', $bin) == 0 or die "Compilation du son impossible\n"; }
  require JSON::PP;
  my $json = "$dir/build/$name-son.json";
  open my $j, '>', $json or die; print $j JSON::PP->new->utf8->canonical->encode($spec->{_audio}); close $j;
  my $wav = "$dir/build/$name-son.wav";
  system($bin, $json, $wav) == 0 or die "Création du son impossible : $name\n";
  # 3. assemblage final
  unless (-s $mute) { print "son seul (pas encore d'image) : $wav\n"; next }
  system('swift', "$dir/mux.swift", $mute, $wav, $out) == 0 or die "Assemblage impossible : $name\n";
}
