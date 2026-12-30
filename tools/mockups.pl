#!/usr/bin/perl
# Génère les maquettes SVG du site (hero, services, portfolio) : perl tools/mockups.pl
use strict;
use warnings;
use utf8;
use File::Basename qw(dirname);
use Cwd qw(abs_path);

binmode STDOUT, ":encoding(UTF-8)";
my $OUT = dirname(dirname(abs_path(__FILE__))) . '/src/assets/img';
mkdir $OUT unless -d $OUT;
my $FONT = q{font-family="Sora, Manrope, 'Segoe UI', Arial, sans-serif"};

sub save { my ($name, $svg) = @_; open my $fh, '>:encoding(UTF-8)', "$OUT/$name" or die $!; print $fh $svg; close $fh; printf "  %-34s %5.1f Ko\n", $name, length($svg) / 1024; }
sub txt { my ($x, $y, $size, $w, $fill, $s, $extra) = @_; $extra //= ''; $s =~ s{&(?!amp;|lt;|gt;|#)}{&amp;}g; return qq{<text x="$x" y="$y" font-size="$size" font-weight="$w" fill="$fill" $extra>$s</text>}; }
sub bar { my ($x, $y, $w, $h, $fill, $op) = @_; $op //= 1; return qq{<rect x="$x" y="$y" width="$w" height="$h" rx="} . ($h / 2) . qq{" fill="$fill" opacity="$op"/>}; }
sub grad { my ($id, $a, $b, $dir) = @_; my ($x2, $y2) = ($dir // 'd') eq 'h' ? (1, 0) : ($dir // 'd') eq 'v' ? (0, 1) : (1, 1); return qq{<linearGradient id="$id" x1="0" y1="0" x2="$x2" y2="$y2"><stop offset="0" stop-color="$a"/><stop offset="1" stop-color="$b"/></linearGradient>}; }

# ---------------------------------------------------------------- illustrations
sub art {
  my ($kind, $x, $y, $w, $h, $t, $p) = @_;
  my $cx = $x + $w / 2; my $cy = $y + $h / 2;
  if ($kind eq 'food') {
    return qq{<circle cx="$cx" cy="$cy" r="} . ($h * .36) . qq{" fill="#f4ede2"/><circle cx="$cx" cy="$cy" r="} . ($h * .28) . qq{" fill="} . ($p // '#d9822b') . qq{"/>}
      . qq{<circle cx="} . ($cx - $h * .1) . qq{" cy="} . ($cy - $h * .06) . qq{" r="} . ($h * .08) . qq{" fill="#b5452a"/><circle cx="} . ($cx + $h * .1) . qq{" cy="} . ($cy + $h * .05) . qq{" r="} . ($h * .07) . qq{" fill="#6c8f3a"/><circle cx="} . ($cx + $h * .02) . qq{" cy="} . ($cy - $h * .14) . qq{" r="} . ($h * .05) . qq{" fill="#f2c14e"/>}
      . qq{<ellipse cx="} . ($x + $w * .18) . qq{" cy="} . ($y + $h * .8) . qq{" rx="} . ($h * .13) . qq{" ry="} . ($h * .1) . qq{" fill="#f4ede2" opacity=".9"/><ellipse cx="} . ($x + $w * .18) . qq{" cy="} . ($y + $h * .8) . qq{" rx="} . ($h * .09) . qq{" ry="} . ($h * .065) . qq{" fill="#7a3b1d"/>};
  }
  if ($kind eq 'hotel') {
    my $wy = $y + $h * .68;
    return qq{<circle cx="} . ($x + $w * .78) . qq{" cy="} . ($y + $h * .26) . qq{" r="} . ($h * .12) . qq{" fill="#ffd27a"/>}
      . qq{<rect x="} . ($x + $w * .12) . qq{" y="} . ($y + $h * .3) . qq{" width="} . ($w * .5) . qq{" height="} . ($h * .38) . qq{" rx="6" fill="#f3efe6"/>}
      . join('', map { my $i = $_; join '', map { qq{<rect x="} . ($x + $w * (.16 + $_ * .11)) . qq{" y="} . ($y + $h * (.36 + $i * .1)) . qq{" width="} . ($w * .07) . qq{" height="} . ($h * .06) . qq{" rx="2" fill="#2b6f8a" opacity=".75"/>} } 0 .. 3 } 0 .. 2)
      . qq{<rect x="$x" y="$wy" width="$w" height="} . ($h * .32) . qq{" fill="#1fb5c9"/><path d="M$x } . ($wy + 14) . qq{ q 40 -10 80 0 t 80 0 t 80 0 t 80 0 t 80 0 t 80 0 t 80 0" fill="none" stroke="#bff3fa" stroke-width="4" opacity=".7"/>}
      . qq{<path d="M} . ($x + $w * .86) . qq{ $wy V} . ($y + $h * .3) . qq{" stroke="#6b4b2a" stroke-width="7"/><path d="M} . ($x + $w * .86) . qq{ } . ($y + $h * .3) . qq{ q -60 -10 -90 30 M} . ($x + $w * .86) . qq{ } . ($y + $h * .3) . qq{ q 60 -12 88 28 M} . ($x + $w * .86) . qq{ } . ($y + $h * .3) . qq{ q -20 -40 -70 -40 M} . ($x + $w * .86) . qq{ } . ($y + $h * .3) . qq{ q 30 -40 72 -34" stroke="#2f8a4a" stroke-width="12" fill="none" stroke-linecap="round"/>};
  }
  if ($kind eq 'office') {
    my $s = '';
    my @b = ([.08, .42, .16], [.26, .22, .18], [.46, .34, .14], [.62, .12, .2], [.84, .46, .12]);
    for my $bd (@b) {
      my ($bx, $by, $bw) = @$bd;
      $s .= qq{<rect x="} . ($x + $w * $bx) . qq{" y="} . ($y + $h * $by) . qq{" width="} . ($w * $bw) . qq{" height="} . ($h * (1 - $by)) . qq{" fill="$t->{accent}" opacity="} . (0.35 + $bx * .5) . qq{"/>};
      for (my $wy2 = $by + .06; $wy2 < .95; $wy2 += .09) { $s .= qq{<rect x="} . ($x + $w * ($bx + .03)) . qq{" y="} . ($y + $h * $wy2) . qq{" width="} . ($w * ($bw - .06)) . qq{" height="} . ($h * .025) . qq{" fill="#fff" opacity=".35"/>}; }
    }
    return $s;
  }
  if ($kind eq 'school') {
    return qq{<circle cx="$cx" cy="} . ($cy - $h * .02) . qq{" r="} . ($h * .3) . qq{" fill="#fff" opacity=".12"/>}
      . qq{<path d="M} . ($cx - $w * .28) . qq{ } . ($cy + $h * .1) . qq{ L$cx } . ($cy - $h * .12) . qq{ L} . ($cx + $w * .28) . qq{ } . ($cy + $h * .1) . qq{ L$cx } . ($cy + $h * .32) . qq{ Z" fill="#ffd166"/><path d="M$cx } . ($cy - $h * .12) . qq{ L$cx } . ($cy + $h * .32) . qq{" stroke="#b8860b" stroke-width="4"/>}
      . qq{<path d="M} . ($cx - $w * .2) . qq{ } . ($cy - $h * .26) . qq{ L$cx } . ($cy - $h * .36) . qq{ L} . ($cx + $w * .2) . qq{ } . ($cy - $h * .26) . qq{ L$cx } . ($cy - $h * .16) . qq{ Z" fill="#1d2b5a"/>};
  }
  if ($kind eq 'build') {
    return qq{<rect x="} . ($x + $w * .1) . qq{" y="} . ($y + $h * .5) . qq{" width="} . ($w * .5) . qq{" height="} . ($h * .5) . qq{" fill="#d8dde6"/>}
      . join('', map { qq{<rect x="} . ($x + $w * (.14 + $_ * .14)) . qq{" y="} . ($y + $h * .58) . qq{" width="} . ($w * .08) . qq{" height="} . ($h * .1) . qq{" fill="#5a6b85"/>} } 0 .. 2)
      . qq{<path d="M} . ($x + $w * .72) . qq{ } . ($y + $h) . qq{ V} . ($y + $h * .12) . qq{ M} . ($x + $w * .3) . qq{ } . ($y + $h * .16) . qq{ H} . ($x + $w * .95) . qq{" stroke="$t->{accent}" stroke-width="10" stroke-linecap="square"/><path d="M} . ($x + $w * .4) . qq{ } . ($y + $h * .16) . qq{ V} . ($y + $h * .38) . qq{" stroke="#2b3447" stroke-width="3"/><rect x="} . ($x + $w * .36) . qq{" y="} . ($y + $h * .38) . qq{" width="} . ($w * .08) . qq{" height="} . ($h * .07) . qq{" fill="#2b3447"/>};
  }
  if ($kind eq 'fabric') {
    my $s = '';
    my @c = ('#f2b134', '#e4572e', '#2e86ab', '#1b1b3a', '#f5f0e6');
    my $n = 0;
    for (my $yy = $y + 14; $yy < $y + $h - 10; $yy += 38) {
      for (my $xx = $x + 14; $xx < $x + $w - 10; $xx += 38) {
        my $col = $c[$n++ % @c];
        $s .= qq{<path d="M$xx } . ($yy + 15) . qq{ l15 -15 l15 15 l-15 15z" fill="$col"/>};
      }
      $n += 2;
    }
    return $s;
  }
  if ($kind eq 'produce') {
    return qq{<ellipse cx="$cx" cy="} . ($y + $h * .82) . qq{" rx="} . ($w * .36) . qq{" ry="} . ($h * .1) . qq{" fill="#8a5a2b"/>}
      . qq{<circle cx="} . ($cx - $w * .16) . qq{" cy="} . ($y + $h * .6) . qq{" r="} . ($h * .17) . qq{" fill="#f28c28"/><circle cx="} . ($cx + $w * .02) . qq{" cy="} . ($y + $h * .52) . qq{" r="} . ($h * .19) . qq{" fill="#e9c46a"/><circle cx="} . ($cx + $w * .2) . qq{" cy="} . ($y + $h * .62) . qq{" r="} . ($h * .15) . qq{" fill="#7cb342"/>}
      . qq{<path d="M} . ($cx + $w * .02) . qq{ } . ($y + $h * .33) . qq{ q 14 -22 34 -16" stroke="#3d7a2a" stroke-width="6" fill="none" stroke-linecap="round"/>};
  }
  if ($kind eq 'dress') {
    return qq{<path d="M} . ($cx - $w * .1) . qq{ } . ($y + $h * .14) . qq{ h} . ($w * .2) . qq{ l} . ($w * .06) . qq{ } . ($h * .26) . qq{ l} . ($w * .12) . qq{ } . ($h * .5) . qq{ h-} . ($w * .56) . qq{ l} . ($w * .12) . qq{ -} . ($h * .5) . qq{z" fill="$p"/>}
      . qq{<path d="M} . ($cx - $w * .14) . qq{ } . ($y + $h * .5) . qq{ h} . ($w * .28) . qq{" stroke="#fff" stroke-width="5" opacity=".6"/>};
  }
  if ($kind eq 'bag') {
    return qq{<rect x="} . ($cx - $w * .22) . qq{" y="} . ($y + $h * .38) . qq{" width="} . ($w * .44) . qq{" height="} . ($h * .44) . qq{" rx="14" fill="$p"/><path d="M} . ($cx - $w * .12) . qq{ } . ($y + $h * .4) . qq{ v-} . ($h * .1) . qq{ a } . ($w * .12) . qq{ } . ($w * .12) . qq{ 0 0 1 } . ($w * .24) . qq{ 0 v} . ($h * .1) . qq{" stroke="#1b1b3a" stroke-width="6" fill="none"/>};
  }
  if ($kind eq 'shoe') {
    return qq{<path d="M} . ($cx - $w * .3) . qq{ } . ($y + $h * .7) . qq{ q0 -} . ($h * .3) . qq{ } . ($w * .14) . qq{ -} . ($h * .32) . qq{ l} . ($w * .1) . qq{ } . ($h * .16) . qq{ q} . ($w * .24) . qq{ 0 } . ($w * .34) . qq{ } . ($h * .14) . qq{ v} . ($h * .06) . qq{ z" fill="$p"/><rect x="} . ($cx - $w * .3) . qq{" y="} . ($y + $h * .7) . qq{" width="} . ($w * .6) . qq{" height="} . ($h * .06) . qq{" rx="6" fill="#fff"/>};
  }
  if ($kind eq 'jar') {
    return qq{<rect x="} . ($cx - $w * .16) . qq{" y="} . ($y + $h * .3) . qq{" width="} . ($w * .32) . qq{" height="} . ($h * .52) . qq{" rx="18" fill="$p"/><rect x="} . ($cx - $w * .18) . qq{" y="} . ($y + $h * .22) . qq{" width="} . ($w * .36) . qq{" height="} . ($h * .1) . qq{" rx="6" fill="#5b3a1e"/><rect x="} . ($cx - $w * .12) . qq{" y="} . ($y + $h * .46) . qq{" width="} . ($w * .24) . qq{" height="} . ($h * .16) . qq{" rx="4" fill="#fff" opacity=".85"/>};
  }
  return '';
}

# ------------------------------------------------------------- écrans de site
# Tous dessinés dans un repère 1200 x 752
sub nav {
  my ($t, $cta) = @_;
  my $s = qq{<rect width="1200" height="80" fill="$t->{nav}"/>};
  $s .= qq{<rect x="44" y="24" width="32" height="32" rx="9" fill="$t->{accent}"/>} . txt(88, 48, 21, 800, $t->{fg}, $t->{brand});
  $s .= join '', map { bar(560 + $_ * 92, 36, 64, 8, $t->{muted}, .55) } 0 .. 3;
  $s .= qq{<rect x="1006" y="22" width="150" height="38" rx="19" fill="$t->{accent}"/>} . txt(1081, 46, 14, 700, $t->{onaccent}, $cta, 'text-anchor="middle"');
  return $s;
}

sub screen_vitrine {
  my ($t, $id) = @_;
  my $s = qq{<defs>} . grad("$id-ph", $t->{ph1}, $t->{ph2}) . qq{</defs><rect width="1200" height="752" fill="$t->{bg}"/>};
  $s .= nav($t, $t->{cta});
  $s .= qq{<rect x="48" y="126" width="210" height="30" rx="15" fill="$t->{accent}" opacity=".16"/>} . txt(66, 146, 13, 700, $t->{accent}, $t->{eyebrow});
  $s .= txt(48, 222, 52, 800, $t->{fg}, $t->{h1a}, 'letter-spacing="-1.5"') . txt(48, 284, 52, 800, $t->{fg}, $t->{h1b}, 'letter-spacing="-1.5"');
  $s .= bar(48, 318, 470, 12, $t->{muted}, .45) . bar(48, 342, 420, 12, $t->{muted}, .45) . bar(48, 366, 300, 12, $t->{muted}, .45);
  $s .= qq{<rect x="48" y="404" width="184" height="54" rx="27" fill="$t->{accent}"/>} . txt(140, 437, 16, 700, $t->{onaccent}, $t->{btn}, 'text-anchor="middle"');
  $s .= qq{<rect x="248" y="404" width="160" height="54" rx="27" fill="none" stroke="$t->{fg}" stroke-opacity=".3" stroke-width="2"/>} . txt(328, 437, 16, 700, $t->{fg}, 'Contact', 'text-anchor="middle"');
  $s .= qq{<g><rect x="610" y="112" width="542" height="372" rx="26" fill="url(#$id-ph)"/><svg x="610" y="112" width="542" height="372"><rect width="542" height="372" rx="26" fill="none"/>} . art($t->{art}, 0, 0, 542, 372, $t) . qq{</svg></g>};
  $s .= qq{<rect x="640" y="444" width="200" height="72" rx="18" fill="$t->{card}"/><circle cx="676" cy="480" r="18" fill="$t->{accent}"/>} . txt(706, 474, 13, 800, $t->{fg}, $t->{badge1}) . bar(706, 486, 100, 8, $t->{muted}, .5);
  for my $i (0 .. 2) {
    my $x = 48 + $i * 376;
    $s .= qq{<rect x="$x" y="548" width="352" height="160" rx="22" fill="$t->{card}"/><rect x="} . ($x + 26) . qq{" y="574" width="46" height="46" rx="14" fill="$t->{accent}" opacity=".18"/><circle cx="} . ($x + 49) . qq{" cy="597" r="9" fill="$t->{accent}"/>}
      . txt($x + 26, 652, 18, 800, $t->{fg}, $t->{feat}[$i]) . bar($x + 26, 670, 260, 9, $t->{muted}, .45) . bar($x + 26, 688, 190, 9, $t->{muted}, .45);
  }
  return $s;
}

sub screen_shop {
  my ($t, $id) = @_;
  my $s = qq{<defs>} . grad("$id-bn", $t->{ph1}, $t->{ph2}, 'h') . join('', map { grad("$id-p$_", $t->{prod}[$_][0], $t->{prod}[$_][1], 'v') } 0 .. 3) . qq{</defs><rect width="1200" height="752" fill="$t->{bg}"/>};
  $s .= qq{<rect width="1200" height="80" fill="$t->{nav}"/><rect x="44" y="24" width="32" height="32" rx="9" fill="$t->{accent}"/>} . txt(88, 48, 21, 800, $t->{fg}, $t->{brand});
  $s .= qq{<rect x="380" y="22" width="420" height="38" rx="19" fill="$t->{card}"/><circle cx="406" cy="41" r="8" fill="none" stroke="$t->{muted}" stroke-width="2.5"/>} . txt(426, 46, 14, 500, $t->{muted}, 'Rechercher un produit…');
  $s .= qq{<path d="M1070 30h8l7 22h22l5-16h-30" fill="none" stroke="$t->{fg}" stroke-width="2.6" stroke-linejoin="round"/><circle cx="1088" cy="58" r="3" fill="$t->{fg}"/><circle cx="1104" cy="58" r="3" fill="$t->{fg}"/><circle cx="1114" cy="28" r="11" fill="$t->{accent}"/>} . txt(1114, 33, 13, 800, $t->{onaccent}, '3', 'text-anchor="middle"');
  $s .= qq{<rect x="1132" y="26" width="30" height="30" rx="15" fill="$t->{card}"/>};
  $s .= qq{<rect x="48" y="104" width="1104" height="200" rx="26" fill="url(#$id-bn)"/><svg x="760" y="104" width="392" height="200">} . art($t->{art}, 0, 0, 392, 200, $t) . qq{</svg>};
  $s .= txt(88, 168, 15, 700, $t->{bannerfg}, $t->{eyebrow}, 'opacity=".8"') . txt(88, 218, 42, 800, $t->{bannerfg}, $t->{h1a}, 'letter-spacing="-1"') . txt(88, 250, 16, 600, $t->{bannerfg}, $t->{h1b}, 'opacity=".85"');
  $s .= qq{<rect x="560" y="196" width="160" height="48" rx="24" fill="$t->{bannerfg}"/>} . txt(640, 226, 15, 800, $t->{ph1}, $t->{btn}, 'text-anchor="middle"');
  my @chips = @{ $t->{chips} };
  my $cx = 48;
  for my $c (@chips) { my $w = 26 + length($c) * 8.4; $s .= qq{<rect x="$cx" y="324" width="$w" height="34" rx="17" fill="} . ($cx == 48 ? $t->{accent} : $t->{card}) . qq{"/>} . txt($cx + $w / 2, 346, 13, 700, $cx == 48 ? $t->{onaccent} : $t->{fg}, $c, 'text-anchor="middle"'); $cx += $w + 12; }
  for my $i (0 .. 3) {
    my $x = 48 + $i * 282;
    my $pr = $t->{prod}[$i];
    $s .= qq{<rect x="$x" y="378" width="258" height="350" rx="22" fill="$t->{card}"/><rect x="} . ($x + 12) . qq{" y="390" width="234" height="190" rx="16" fill="url(#$id-p$i)"/><svg x="} . ($x + 12) . qq{" y="390" width="234" height="190">} . art($pr->[2], 0, 0, 234, 190, $t, $pr->[3]) . qq{</svg>};
    $s .= qq{<rect x="} . ($x + 24) . qq{" y="402" width="64" height="24" rx="12" fill="$t->{accent}"/>} . txt($x + 56, 419, 11, 800, $t->{onaccent}, $pr->[6], 'text-anchor="middle"') if $pr->[6];
    $s .= txt($x + 20, 612, 16, 700, $t->{fg}, $pr->[4]) . txt($x + 20, 640, 17, 800, $t->{accent}, $pr->[5]);
    $s .= qq{<rect x="} . ($x + 20) . qq{" y="660" width="218" height="46" rx="23" fill="$t->{fg}" opacity=".08"/>} . txt($x + 129, 689, 14, 700, $t->{fg}, 'Ajouter au panier', 'text-anchor="middle"');
  }
  return $s;
}

sub screen_seo {
  my ($t, $id) = @_;
  my $s = qq{<defs>} . grad("$id-ar", $t->{accent}, $t->{bg}, 'v') . qq{</defs><rect width="1200" height="752" fill="$t->{bg}"/>};
  $s .= qq{<rect width="230" height="752" fill="$t->{nav}"/><rect x="28" y="28" width="32" height="32" rx="9" fill="$t->{accent}"/>} . txt(72, 51, 18, 800, $t->{fg}, $t->{brand});
  my @menu = ('Vue d’ensemble', 'Mots-clés', 'Pages', 'Concurrents', 'Rapports');
  for my $i (0 .. $#menu) { my $y = 110 + $i * 50; $s .= ($i == 0 ? qq{<rect x="16" y="} . ($y - 24) . qq{" width="198" height="40" rx="12" fill="$t->{accent}" opacity=".16"/>} : '') . txt(36, $y, 14, $i == 0 ? 800 : 600, $i == 0 ? $t->{accent} : $t->{muted}, $menu[$i]); }
  $s .= txt(262, 62, 24, 800, $t->{fg}, $t->{h1a}) . txt(262, 88, 14, 500, $t->{muted}, $t->{h1b});
  $s .= qq{<rect x="1012" y="40" width="148" height="40" rx="20" fill="$t->{card}"/>} . txt(1086, 65, 13, 700, $t->{fg}, '90 derniers jours', 'text-anchor="middle"');
  my @kpi = (['Clics organiques', '12,4 k', '+182 %'], ['Impressions', '248 k', '+96 %'], ['Position moyenne', '3,2', '+11 places'], ['Mots-clés top 10', '64', '+38']);
  for my $i (0 .. 3) {
    my $x = 262 + $i * 228;
    $s .= qq{<rect x="$x" y="112" width="208" height="112" rx="20" fill="$t->{card}"/>} . txt($x + 22, 144, 13, 600, $t->{muted}, $kpi[$i][0]) . txt($x + 22, 186, 30, 800, $t->{fg}, $kpi[$i][1]);
    $s .= qq{<rect x="} . ($x + 22) . qq{" y="198" width="} . (20 + length($kpi[$i][2]) * 7.5) . qq{" height="18" rx="9" fill="#22c55e" opacity=".16"/>} . txt($x + 32, 211, 11, 800, '#4ade80', '▲ ' . $kpi[$i][2]);
  }
  $s .= qq{<rect x="262" y="244" width="560" height="484" rx="22" fill="$t->{card}"/>} . txt(288, 282, 16, 800, $t->{fg}, 'Trafic Google');
  $s .= join '', map { qq{<line x1="288" x2="796" y1="} . (330 + $_ * 80) . qq{" y2="} . (330 + $_ * 80) . qq{" stroke="$t->{muted}" stroke-opacity=".15"/>} } 0 .. 4;
  my @pts = (680, 668, 672, 650, 640, 646, 612, 590, 596, 560, 530, 520, 478, 452, 430, 396, 372, 350);
  my $path = 'M288 ' . $pts[0]; my $step = 508 / $#pts;
  for my $i (1 .. $#pts) { $path .= sprintf(' L%.1f %d', 288 + $i * $step, $pts[$i] - 0); }
  my @pts2 = map { $_ + 40 + ($_ % 7) } @pts;
  $s .= qq{<path d="$path L796 700 L288 700Z" fill="url(#$id-ar)" opacity=".45"/><path d="$path" fill="none" stroke="$t->{accent}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/>};
  $s .= qq{<circle cx="796" cy="350" r="8" fill="$t->{accent}"/><circle cx="796" cy="350" r="16" fill="$t->{accent}" opacity=".25"/>};
  $s .= qq{<rect x="842" y="244" width="318" height="484" rx="22" fill="$t->{card}"/>} . txt(866, 282, 16, 800, $t->{fg}, 'Positions des mots-clés');
  my @kw = (['agence web cotonou', 1], ['création site bénin', 1], ['site e-commerce bénin', 2], ['référencement cotonou', 2], ['boutique en ligne bénin', 3], ['site vitrine cotonou', 4]);
  for my $i (0 .. $#kw) {
    my $y = 330 + $i * 64;
    $s .= qq{<line x1="866" x2="1136" y1="} . ($y + 24) . qq{" y2="} . ($y + 24) . qq{" stroke="$t->{muted}" stroke-opacity=".12"/>} . txt(866, $y + 4, 14, 600, $t->{fg}, $kw[$i][0]);
    $s .= qq{<rect x="1090" y="} . ($y - 16) . qq{" width="46" height="28" rx="10" fill="$t->{accent}" opacity="} . ($kw[$i][1] == 1 ? 1 : .2) . qq{"/>} . txt(1113, $y + 3, 14, 800, $kw[$i][1] == 1 ? $t->{onaccent} : $t->{accent}, '#' . $kw[$i][1], 'text-anchor="middle"');
  }
  return $s;
}

sub screen_phone_shop {
  my ($t, $id) = @_;
  my $s = qq{<defs>} . grad("$id-pp", $t->{prod}[0][0], $t->{prod}[0][1], 'v') . qq{</defs><rect width="390" height="850" fill="$t->{bg}"/>};
  $s .= qq{<rect width="390" height="110" fill="$t->{nav}"/>} . txt(24, 86, 20, 800, $t->{fg}, $t->{brand}) . qq{<circle cx="350" cy="78" r="16" fill="$t->{accent}"/>} . txt(350, 83, 13, 800, $t->{onaccent}, '3', 'text-anchor="middle"');
  $s .= qq{<rect x="20" y="130" width="350" height="330" rx="26" fill="url(#$id-pp)"/><svg x="20" y="130" width="350" height="330">} . art($t->{prod}[0][2], 0, 0, 350, 330, $t, $t->{prod}[0][3]) . qq{</svg>};
  $s .= qq{<rect x="36" y="146" width="78" height="28" rx="14" fill="$t->{accent}"/>} . txt(75, 165, 12, 800, $t->{onaccent}, 'Nouveau', 'text-anchor="middle"');
  $s .= txt(24, 506, 22, 800, $t->{fg}, $t->{prod}[0][4]) . txt(24, 542, 22, 800, $t->{accent}, $t->{prod}[0][5]);
  $s .= join '', map { qq{<circle cx="} . (44 + $_ * 34) . qq{" cy="580" r="11" fill="} . ('#f2b134', '#e4572e', '#2e86ab', '#1b1b3a')[$_] . qq{"/>} } 0 .. 3;
  $s .= bar(24, 614, 330, 10, $t->{muted}, .4) . bar(24, 636, 250, 10, $t->{muted}, .4);
  $s .= qq{<rect x="20" y="676" width="350" height="58" rx="29" fill="#ffcc00"/>} . txt(195, 711, 16, 800, '#1b1b3a', 'Payer avec Mobile Money', 'text-anchor="middle"');
  $s .= qq{<rect x="20" y="746" width="350" height="58" rx="29" fill="none" stroke="$t->{fg}" stroke-opacity=".25" stroke-width="2"/>} . txt(195, 781, 16, 700, $t->{fg}, 'Payer à la livraison', 'text-anchor="middle"');
  return $s;
}

# Site vitrine « riche » (bandeau photo, cartes, horaires) — style des exemples de référence
sub screen_showcase {
  my ($t, $id) = @_;
  my $s = qq{<defs>} . grad("$id-hb", $t->{ph1}, $t->{ph2}) . qq{<linearGradient id="$id-ov" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$t->{bg}" stop-opacity=".95"/><stop offset=".45" stop-color="$t->{bg}" stop-opacity=".75"/><stop offset=".75" stop-color="$t->{bg}" stop-opacity="0"/></linearGradient></defs>};
  $s .= qq{<rect width="1200" height="752" fill="$t->{low}"/>};
  # barre de navigation
  $s .= qq{<rect width="1200" height="72" fill="$t->{nav}"/><circle cx="66" cy="36" r="18" fill="none" stroke="$t->{accent}" stroke-width="3"/><circle cx="66" cy="36" r="7" fill="$t->{accent}"/>};
  $s .= txt(96, 36, 22, 700, $t->{accent}, uc $t->{brand}, q{font-family="Georgia, 'Times New Roman', serif" letter-spacing="1.5"}) . txt(97, 54, 9, 700, $t->{muted}, $t->{tagline}, 'letter-spacing="2.5"');
  my $nx = 470;
  for my $i (0 .. $#{ $t->{menu} }) { my $m = $t->{menu}[$i]; $s .= txt($nx, 41, 11, 700, $i == 0 ? $t->{accent} : $t->{navfg}, $m, 'letter-spacing="1"'); $s .= qq{<rect x="$nx" y="50" width="} . (length($m) * 7.6) . qq{" height="2" fill="$t->{accent}"/>} if $i == 0; $nx += length($m) * 7.6 + 34; }
  $s .= qq{<rect x="1000" y="20" width="160" height="34" rx="6" fill="#2f9e44"/><circle cx="1022" cy="37" r="7" fill="none" stroke="#fff" stroke-width="2"/>} . txt(1036, 41, 11, 800, '#ffffff', $t->{cta}, 'letter-spacing=".5"');
  # bandeau « photo »
  $s .= qq{<rect y="72" width="1200" height="330" fill="url(#$id-hb)"/><svg x="300" y="72" width="900" height="330">} . art($t->{art}, 0, 0, 900, 330, $t) . qq{</svg>};
  $s .= qq{<rect y="72" width="1200" height="330" fill="url(#$id-ov)"/>};
  $s .= txt(48, 196, 50, 800, $t->{herofg}, uc $t->{h1a}, 'letter-spacing="-.5"') . txt(48, 252, 50, 800, $t->{accent}, uc $t->{h1b}, 'letter-spacing="-.5"');
  $s .= txt(48, 288, 15, 500, $t->{herofg}, $t->{sub}, 'opacity=".85"');
  $s .= qq{<rect x="48" y="310" width="150" height="40" rx="5" fill="$t->{accent}"/>} . txt(123, 335, 12, 800, $t->{onaccent}, uc $t->{btn}, 'text-anchor="middle" letter-spacing="1"');
  # cartes
  $s .= txt(48, 446, 19, 800, $t->{lowfg}, $t->{section}, 'letter-spacing=".5"') . txt(724, 446, 10, 800, $t->{accent}, 'VOIR TOUT', 'text-anchor="end" letter-spacing="1"');
  $s .= qq{<rect x="48" y="456" width="676" height="1" fill="$t->{accent}" opacity=".35"/>};
  for my $i (0 .. 3) {
    my $x = 48 + $i * 172; my $it = $t->{items}[$i];
    $s .= qq{<rect x="$x" y="472" width="160" height="248" rx="8" fill="$t->{cardbg}"/><rect x="$x" y="472" width="160" height="112" rx="8" fill="$it->[4]"/><svg x="$x" y="472" width="160" height="112">} . art($it->[0], 0, 0, 160, 112, $t, $it->[5]) . qq{</svg>};
    $s .= txt($x + 12, 608, 12, 800, $t->{lowfg}, $it->[1], 'letter-spacing=".5"') . txt($x + 12, 628, 10, 500, $t->{lowmuted}, $it->[2]) . bar($x + 12, 640, 120, 6, $t->{lowmuted}, .35) . bar($x + 12, 652, 90, 6, $t->{lowmuted}, .35);
    $s .= txt($x + 12, 700, 14, 800, $t->{price}, $it->[3]);
  }
  # encart latéral
  $s .= qq{<rect x="760" y="402" width="440" height="350" fill="$t->{side}"/><circle cx="800" cy="444" r="12" fill="none" stroke="$t->{accent}" stroke-width="2.5"/><path d="M800 437 v7 h5" stroke="$t->{accent}" stroke-width="2.5" fill="none"/>} . txt(824, 450, 16, 800, $t->{accent}, $t->{sidetitle}, 'letter-spacing="1"');
  my $y = 490;
  for my $row (@{ $t->{hours} }) { $s .= txt(790, $y, 12, 500, $t->{sidefg}, $row->[0]) . txt(980, $y, 12, 500, $t->{sidefg}, $row->[1]); $y += 28; }
  $s .= qq{<rect x="790" y="} . ($y + 4) . qq{" width="300" height="44" rx="6" fill="#2f9e44"/>} . txt(940, $y + 32, 12, 800, '#ffffff', uc $t->{sidecta}, 'text-anchor="middle" letter-spacing="1"');
  $s .= txt(940, $y + 72, 11, 500, $t->{sidefg}, $t->{sidenote}, 'text-anchor="middle" opacity=".75"');
  return $s;
}

# Ordinateur portable argenté sur fond clair (format 4:3, comme les exemples de référence)
sub laptop_scene {
  my ($screen, $id) = @_;
  my $s = qq{<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 768" $FONT role="img"><defs>}
    . qq{<linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f4f3f1"/><stop offset="1" stop-color="#e3e2df"/></linearGradient>}
    . qq{<radialGradient id="hl" cx=".5" cy=".35" r=".6"><stop offset="0" stop-color="#fff" stop-opacity=".9"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>}
    . qq{<radialGradient id="sh" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#000" stop-opacity=".35"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>}
    . qq{<linearGradient id="deck" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#d4d6d9"/><stop offset=".55" stop-color="#e8e9eb"/><stop offset="1" stop-color="#c2c4c8"/></linearGradient>}
    . qq{<linearGradient id="lip" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b9bbbf"/><stop offset="1" stop-color="#7f8287"/></linearGradient>}
    . qq{<linearGradient id="gl" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".10"/><stop offset=".5" stop-color="#fff" stop-opacity="0"/></linearGradient>}
    . qq{</defs><rect width="1024" height="768" fill="url(#bg)"/><rect width="1024" height="768" fill="url(#hl)"/>}
    . qq{<g transform="translate(512 384) scale(1.08) translate(-512 -374)">}
    . qq{<ellipse cx="512" cy="690" rx="480" ry="26" fill="url(#sh)"/>}
    . qq{<rect x="130" y="58" width="764" height="498" rx="24" fill="#1b1c1f" stroke="#a7a9ad" stroke-width="3"/><circle cx="512" cy="67" r="2.6" fill="#3a3b3f"/>}
    . qq{<svg x="146" y="76" width="732" height="459" viewBox="0 0 1200 752">$screen</svg>}
    . qq{<rect x="146" y="76" width="732" height="459" fill="url(#gl)"/>}
    . qq{<rect x="168" y="554" width="688" height="8" rx="2" fill="#2a2b2e"/>}
    . qq{<path d="M130 560 H894 L972 662 H52 Z" fill="url(#deck)"/>};
  # clavier en perspective
  my $kb = '';
  for my $r (0 .. 4) {
    my $y0 = 570 + $r * 11.5; my $y1 = $y0 + 9;
    my $lx0 = 190 - ($y0 - 566) * .72; my $rx0 = 834 + ($y0 - 566) * .72;
    my $lx1 = 190 - ($y1 - 566) * .72; my $rx1 = 834 + ($y1 - 566) * .72;
    my $n = 14;
    for my $k (0 .. $n - 1) {
      my ($a0, $b0) = ($lx0 + ($rx0 - $lx0) * $k / $n + 2, $lx0 + ($rx0 - $lx0) * ($k + 1) / $n - 2);
      my ($a1, $b1) = ($lx1 + ($rx1 - $lx1) * $k / $n + 2, $lx1 + ($rx1 - $lx1) * ($k + 1) / $n - 2);
      $kb .= sprintf('M%.1f %.1f L%.1f %.1f L%.1f %.1f L%.1f %.1f Z ', $a0, $y0, $b0, $y0, $b1, $y1, $a1, $y1);
    }
  }
  $s .= qq{<path d="M184 564 H840 L886 630 H138 Z" fill="#9fa2a7" opacity=".35"/><path d="$kb" fill="#1d1e21"/>};
  $s .= qq{<path d="M432 636 H592 L598 656 H426 Z" fill="#d7d8db" stroke="#b3b5b9" stroke-width="1.2"/>};
  $s .= qq{<path d="M52 662 H972 Q972 680 952 682 H72 Q52 680 52 662 Z" fill="url(#lip)"/><rect x="450" y="662" width="124" height="6" rx="3" fill="#9a9da2"/></g></svg>};
  return $s;
}

# ------------------------------------------------------------------ cadres
sub browser_frame {
  my ($screen, $domain) = @_;
  return qq{<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 800" $FONT role="img">}
    . qq{<rect width="1200" height="800" rx="22" fill="#1a2138"/><circle cx="34" cy="24" r="7" fill="#ff5f57"/><circle cx="58" cy="24" r="7" fill="#febc2e"/><circle cx="82" cy="24" r="7" fill="#28c840"/>}
    . qq{<rect x="420" y="11" width="360" height="26" rx="13" fill="#0e1428"/>} . txt(600, 29, 13, 600, '#8b95ad', "🔒 $domain", 'text-anchor="middle"')
    . qq{<svg x="0" y="48" width="1200" height="752" viewBox="0 0 1200 752">$screen</svg></svg>};
}

# ------------------------------------------------------------------ thèmes
my %T = (
  resto => { brand => 'Saveurs de Ganvié', bg => '#1c120c', nav => '#160e09', card => '#2a1c13', fg => '#fbf3e8', muted => '#c9b39b', accent => '#e8a33d', onaccent => '#1c120c',
    ph1 => '#4a2a17', ph2 => '#8a4b22', art => 'food', eyebrow => 'Cuisine béninoise · Cotonou', h1a => 'Le goût du Bénin,', h1b => 'servi avec passion.', btn => 'Voir la carte', cta => 'Réserver',
    badge1 => '4,9 ★ Avis clients', feat => ['Notre carte', 'Réservation', 'Livraison'] },
  hotel => { brand => 'Les Cocotiers', bg => '#f5f1ea', nav => '#ffffff', card => '#ffffff', fg => '#12303a', muted => '#7d8f96', accent => '#0f8b8d', onaccent => '#ffffff',
    ph1 => '#9be3f0', ph2 => '#ffe1a8', art => 'hotel', eyebrow => 'Hôtel & spa · Grand-Popo', h1a => 'Votre escale', h1b => 'au bord de l’océan.', btn => 'Réserver', cta => 'Réserver',
    badge1 => 'Vue sur mer', feat => ['Chambres', 'Restaurant', 'Séminaires'] },
  cabinet => { brand => 'Adjovi & Associés', bg => '#0d1b2a', nav => '#0a1622', card => '#13263a', fg => '#f2f4f7', muted => '#9fb0c3', accent => '#d4af6a', onaccent => '#0d1b2a',
    ph1 => '#1b3a5c', ph2 => '#0f2236', art => 'office', eyebrow => 'Expertise comptable · Cotonou', h1a => 'Des chiffres clairs,', h1b => 'des décisions sûres.', btn => 'Prendre RDV', cta => 'Rendez-vous',
    badge1 => 'OHADA · Fiscalité', feat => ['Comptabilité', 'Fiscalité', 'Conseil'] },
  ecole => { brand => 'Les Étoiles', bg => '#f7f5ff', nav => '#ffffff', card => '#ffffff', fg => '#1d2b5a', muted => '#8790b3', accent => '#5b4bdb', onaccent => '#ffffff',
    ph1 => '#6c5ce7', ph2 => '#a29bfe', art => 'school', eyebrow => 'Complexe scolaire · Porto-Novo', h1a => 'Apprendre,', h1b => 'grandir, réussir.', btn => 'Inscriptions', cta => 'Inscription',
    badge1 => '98 % de réussite', feat => ['Maternelle', 'Primaire', 'Collège'] },
  btp => { brand => 'Bâtir Bénin', bg => '#111418', nav => '#0c0e11', card => '#1b2027', fg => '#f4f5f7', muted => '#9aa3ae', accent => '#f5a524', onaccent => '#111418',
    ph1 => '#3a4250', ph2 => '#7a8698', art => 'build', eyebrow => 'BTP · Abomey-Calavi', h1a => 'Vos projets,', h1b => 'construits pour durer.', btn => 'Demander un devis', cta => 'Devis gratuit',
    badge1 => '10 ans de chantiers', feat => ['Construction', 'Rénovation', 'Études'] },
  mode => { brand => 'Kanvô Store', bg => '#fbf7f2', nav => '#ffffff', card => '#ffffff', fg => '#1b1b3a', muted => '#8a8aa0', accent => '#e4572e', onaccent => '#ffffff', bannerfg => '#ffffff',
    ph1 => '#1b1b3a', ph2 => '#3d3d7a', art => 'fabric', eyebrow => 'NOUVELLE COLLECTION', h1a => 'Le pagne, réinventé.', h1b => 'Livraison 24 h à Cotonou · Paiement MoMo', btn => 'Découvrir',
    chips => ['Tout', 'Robes', 'Chemises', 'Sacs', 'Accessoires'],
    prod => [['#ffe3d3', '#ffc7a8', 'dress', '#e4572e', 'Robe Wax Atinkè', '18 500 FCFA', 'Nouveau'], ['#e0ecff', '#c3d8ff', 'bag', '#2e86ab', 'Sac Kanvô tissé', '12 000 FCFA', ''], ['#fff2cc', '#ffe08a', 'dress', '#1b1b3a', 'Chemise Bazin', '15 000 FCFA', '-20 %'], ['#e6f6ea', '#c5ebcf', 'shoe', '#b5452a', 'Sandales cuir', '9 500 FCFA', '']] },
  agri => { brand => 'Terroir Market', bg => '#f3f8f1', nav => '#ffffff', card => '#ffffff', fg => '#173b1f', muted => '#7a917e', accent => '#2f9e44', onaccent => '#ffffff', bannerfg => '#ffffff',
    ph1 => '#1f5f2c', ph2 => '#3f8f4a', art => 'produce', eyebrow => 'PRODUITS LOCAUX', h1a => 'Du champ à votre table.', h1b => 'Producteurs du Bénin · Livraison partout', btn => 'Commander',
    chips => ['Tout', 'Fruits', 'Céréales', 'Épices', 'Huiles'],
    prod => [['#fff1dc', '#ffd9a0', 'produce', '', 'Panier de saison', '7 500 FCFA', 'Bio'], ['#fdeccc', '#f7d28c', 'jar', '#d98e04', 'Miel de Djougou', '4 000 FCFA', ''], ['#ffe5e0', '#ffc9bf', 'jar', '#c0392b', 'Piment séché', '2 500 FCFA', '-15 %'], ['#eef7e4', '#d6ecbf', 'jar', '#e9c46a', 'Gari premium', '3 000 FCFA', '']] },
  seo => { brand => 'JBDigit SEO', bg => '#0b1122', nav => '#0e1529', card => '#141c33', fg => '#f3f5fa', muted => '#9aa5bd', accent => '#4b93fb', onaccent => '#ffffff',
    h1a => 'Performance Google', h1b => 'Suivi des positions et du trafic organique' },
);

# Contenus des sites vitrines (bandeau, cartes, encart horaires)
my %SHOW = (
  resto => { tagline => 'CUISINE BÉNINOISE', menu => ['ACCUEIL', 'LA CARTE', 'À PROPOS', 'TRAITEUR', 'GALERIE', 'CONTACT'], cta => 'COMMANDER',
    ph1 => '#3b2214', ph2 => '#7a4520', herofg => '#fbf3e8', navfg => '#e9dccb', h1a => 'Le goût', h1b => 'du Bénin', sub => 'Saveurs authentiques. Accueil chaleureux. Moments inoubliables.', btn => 'Voir la carte',
    low => '#f6efe3', lowfg => '#2a1c13', lowmuted => '#8a7360', cardbg => '#ffffff', price => '#2f7d32', section => 'NOTRE CARTE',
    items => [['food', 'AMIWO', 'Pâte rouge et poulet', '3 500 FCFA', '#efe2cf', '#c0392b'], ['food', 'ATASSI', 'Riz et haricots', '2 000 FCFA', '#efe2cf', '#8d6e63'], ['food', 'PÂTE NOIRE', 'Sauce gombo', '2 500 FCFA', '#efe2cf', '#3e5f2a'], ['food', 'ALOKO', 'Plantain frit', '1 500 FCFA', '#efe2cf', '#e8a33d']],
    side => '#24170f', sidefg => '#e9dccb', sidetitle => 'HORAIRES', hours => [['Lundi', 'Fermé'], ['Mar. – Ven.', '11h – 22h'], ['Samedi', '12h – 23h'], ['Dimanche', '12h – 20h']], sidecta => 'Commander sur WhatsApp', sidenote => 'Livraison à Cotonou et Calavi' },
  hotel => { tagline => 'HÔTEL & SPA · GRAND-POPO', menu => ['ACCUEIL', 'CHAMBRES', 'RESTAURANT', 'SPA', 'SÉMINAIRES', 'CONTACT'], cta => 'RÉSERVER',
    ph1 => '#8fd8ea', ph2 => '#ffe1a8', herofg => '#12303a', navfg => '#12303a', h1a => 'Luxe, confort,', h1b => 'hospitalité.', sub => "Votre escale au bord de l'océan Atlantique.", btn => 'Réserver',
    low => '#ffffff', lowfg => '#12303a', lowmuted => '#7d8f96', cardbg => '#f5f1ea', price => '#0f8b8d', section => 'NOS CHAMBRES',
    items => [['hotel', 'STANDARD', 'Vue jardin', '35 000 FCFA', '#9be3f0'], ['hotel', 'SUPÉRIEURE', 'Balcon privé', '48 000 FCFA', '#9be3f0'], ['hotel', 'SUITE OCÉAN', 'Vue sur mer', '75 000 FCFA', '#9be3f0'], ['hotel', 'BUNGALOW', 'Pieds dans le sable', '60 000 FCFA', '#9be3f0']],
    side => '#12303a', sidefg => '#d9e6ea', sidetitle => 'RÉCEPTION', hours => [['Arrivée', 'dès 14h'], ['Départ', "jusqu'à 12h"], ['Restaurant', '7h – 23h'], ['Spa', '9h – 20h']], sidecta => 'Réserver sur WhatsApp', sidenote => 'Réservation directe, sans commission' },
  cabinet => { tagline => 'EXPERTISE COMPTABLE', menu => ['ACCUEIL', 'EXPERTISES', 'ÉQUIPE', 'ACTUALITÉS', 'CONTACT'], cta => 'RENDEZ-VOUS',
    ph1 => '#1b3a5c', ph2 => '#0f2236', herofg => '#f2f4f7', navfg => '#cfd8e3', h1a => 'Des chiffres clairs,', h1b => 'des décisions sûres.', sub => 'Comptabilité, fiscalité et conseil pour les PME du Bénin.', btn => 'Nous consulter',
    low => '#f4f1ea', lowfg => '#0d1b2a', lowmuted => '#6b7a8c', cardbg => '#ffffff', price => '#a07c38', section => 'NOS EXPERTISES',
    items => [['office', 'COMPTABILITÉ', 'Tenue et bilans', 'Sur devis', '#1b3a5c'], ['office', 'FISCALITÉ', 'Déclarations, OHADA', 'Sur devis', '#16324f'], ['office', 'JURIDIQUE', "Création d'entreprise", 'Sur devis', '#1b3a5c'], ['office', 'CONSEIL', 'Gestion et finance', 'Sur devis', '#16324f']],
    side => '#0d1b2a', sidefg => '#cfd8e3', sidetitle => 'RENDEZ-VOUS', hours => [['Lun. – Ven.', '8h – 18h'], ['Samedi', '9h – 13h'], ['Dimanche', 'Fermé'], ['Visio', 'Sur demande']], sidecta => 'Prendre rendez-vous', sidenote => 'Cotonou · Haie Vive' },
  ecole => { tagline => 'COMPLEXE SCOLAIRE', menu => ['ACCUEIL', 'CYCLES', 'VIE SCOLAIRE', 'ACTUALITÉS', 'CONTACT'], cta => 'INSCRIPTION',
    ph1 => '#a29bfe', ph2 => '#ffeaa7', herofg => '#1d2b5a', navfg => '#1d2b5a', h1a => 'Apprendre,', h1b => 'grandir, réussir.', sub => 'Un cadre bienveillant et exigeant à Porto-Novo.', btn => "S'inscrire",
    low => '#ffffff', lowfg => '#1d2b5a', lowmuted => '#8790b3', cardbg => '#f7f5ff', price => '#5b4bdb', section => 'NOS CYCLES',
    items => [['school', 'MATERNELLE', 'De 3 à 5 ans', 'En savoir plus', '#6c5ce7'], ['school', 'PRIMAIRE', 'Du CI au CM2', 'En savoir plus', '#5b4bdb'], ['school', 'COLLÈGE', 'De la 6e à la 3e', 'En savoir plus', '#6c5ce7'], ['school', 'ACTIVITÉS', 'Sport, arts, clubs', 'En savoir plus', '#5b4bdb']],
    side => '#1d2b5a', sidefg => '#dfe3f5', sidetitle => 'INSCRIPTIONS', hours => [['Dossiers', 'Ouverts'], ['Lun. – Ven.', '7h30 – 17h'], ['Samedi', '8h – 12h'], ['Rentrée', 'Septembre']], sidecta => 'Nous écrire sur WhatsApp', sidenote => "Visite de l'école sur rendez-vous" },
  btp => { tagline => 'BÂTIMENT & TRAVAUX', menu => ['ACCUEIL', 'SERVICES', 'RÉALISATIONS', 'À PROPOS', 'CONTACT'], cta => 'DEVIS',
    ph1 => '#5a6372', ph2 => '#9aa6b8', herofg => '#f4f5f7', navfg => '#c9ced6', h1a => 'Vos projets,', h1b => 'construits pour durer.', sub => 'Construction, rénovation et études à Abomey-Calavi.', btn => 'Nos réalisations',
    low => '#f3f4f6', lowfg => '#111418', lowmuted => '#6b7480', cardbg => '#ffffff', price => '#d98a0b', section => 'NOS RÉALISATIONS',
    items => [['build', 'VILLA R+1', 'Clé en main', 'Voir le projet', '#cfd6e0'], ['build', 'IMMEUBLE', 'Bureaux et logements', 'Voir le projet', '#c3ccd8'], ['build', 'RÉNOVATION', 'Remise à neuf', 'Voir le projet', '#cfd6e0'], ['build', 'ÉTUDES', 'Plans et suivi', 'Voir le projet', '#c3ccd8']],
    side => '#111418', sidefg => '#c9ced6', sidetitle => 'CONTACT CHANTIER', hours => [['Lun. – Ven.', '7h – 18h'], ['Samedi', '8h – 14h'], ['Zones', 'Atlantique, Littoral'], ['Visite', 'Sur rendez-vous']], sidecta => 'Demander un devis', sidenote => 'Abomey-Calavi · Cotonou' },
);

# ------------------------------------------------------------------ fichiers
my %files = (
  'concept-marche-local.svg'  => [\&screen_shop, 'agri'],
  'concept-seo-dashboard.svg' => [\&screen_seo, 'seo'],
);
for my $f (sort keys %files) {
  my ($fn, $th) = @{ $files{$f} };
  (my $id = $f) =~ s/\W.*//;
  my $theme = { %{ $T{$th} }, %{ $SHOW{$th} // {} } };
  save($f, laptop_scene($fn->($theme, $id), $id));
}

# Hero : ordinateur portable + smartphone
{
  my $laptop = screen_showcase({ %{ $T{resto} }, %{ $SHOW{resto} } }, 'hl');
  my $phone = screen_phone_shop($T{mode}, 'hp');
  my $svg = qq{<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 860" $FONT role="img"><defs>}
    . qq{<radialGradient id="sh" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#000" stop-opacity=".55"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>}
    . grad('lid', '#2a3350', '#151b2e') . grad('base', '#323b58', '#1a2036', 'v') . grad('glare', '#ffffff', '#ffffff')
    . qq{</defs><ellipse cx="560" cy="760" rx="560" ry="40" fill="url(#sh)"/>}
    . qq{<rect x="96" y="40" width="928" height="616" rx="30" fill="url(#lid)" stroke="#3b4566" stroke-width="2"/><rect x="118" y="62" width="884" height="572" rx="10" fill="#05070d"/>}
    . qq{<svg x="122" y="66" width="876" height="549" viewBox="0 0 1200 752">$laptop</svg>}
    . qq{<path d="M122 66 L640 66 L380 615 L122 615Z" fill="#fff" opacity=".035"/>}
    . qq{<path d="M40 656 H1080 L1040 712 Q1030 724 1010 724 H110 Q90 724 80 712 Z" fill="url(#base)"/><rect x="480" y="656" width="160" height="14" rx="7" fill="#0f1426"/>}
    . qq{<ellipse cx="1010" cy="822" rx="150" ry="18" fill="url(#sh)"/>}
    . qq{<rect x="880" y="248" width="268" height="566" rx="46" fill="#10162a" stroke="#3b4566" stroke-width="3"/>}
    . qq{<svg x="892" y="260" width="244" height="542" viewBox="0 0 390 866"><rect width="390" height="866" rx="58" fill="#000"/><svg width="390" height="866" viewBox="0 0 390 850">$phone</svg></svg>}
    . qq{<rect x="975" y="270" width="78" height="22" rx="11" fill="#05070d"/>}
    . qq{</svg>};
  save('hero-mockup.svg', $svg);
}

# Image de partage (Open Graph) 1200 x 630 — convertie ensuite en JPG
{
  my $svg = qq{<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 630" width="1200" height="630" $FONT>}
    . qq{<defs><radialGradient id="g1" cx=".85" cy=".1" r=".7"><stop offset="0" stop-color="#3d7ef0" stop-opacity=".55"/><stop offset="1" stop-color="#0b1122" stop-opacity="0"/></radialGradient>}
    . qq{<radialGradient id="g2" cx=".05" cy="1" r=".6"><stop offset="0" stop-color="#5fd0e2" stop-opacity=".3"/><stop offset="1" stop-color="#0b1122" stop-opacity="0"/></radialGradient></defs>}
    . qq{<rect width="1200" height="630" fill="#0b1122"/><rect width="1200" height="630" fill="url(#g1)"/><rect width="1200" height="630" fill="url(#g2)"/>}
    . qq{<rect x="80" y="80" width="64" height="64" rx="18" fill="#4b93fb"/>} . txt(162, 126, 40, 800, '#f3f5fa', 'JB<tspan fill="#4b93fb">DIGIT</tspan>')
    . txt(80, 290, 70, 800, '#f3f5fa', 'Votre agence digitale', 'letter-spacing="-2"') . txt(80, 370, 70, 800, '#5fd0e2', 'au Bénin.', 'letter-spacing="-2"')
    . txt(80, 450, 30, 600, '#a3adc2', 'Sites vitrines · Sites e-commerce · SEO')
    . qq{<rect x="80" y="500" width="330" height="60" rx="30" fill="#4b93fb"/>} . txt(245, 539, 22, 700, '#ffffff', 'jbdigit.pages.dev', 'text-anchor="middle"')
    . qq{</svg>};
  open my $og, '>:encoding(UTF-8)', dirname(abs_path(__FILE__)) . '/og-source.svg' or die; print $og $svg; close $og;
}
print "Maquettes générées dans src/assets/img/\n";
