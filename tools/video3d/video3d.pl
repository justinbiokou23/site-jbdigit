#!/usr/bin/perl
# Vidéos 3D JBDigit : voix, son, image, assemblage.
#   perl video3d.pl compile
#   perl video3d.pl voix 11 12 …     (textes lus par la voix du Mac puis retravaillés par « voix »)
#   perl video3d.pl rendu 11 12 …    (image + son + couverture → exports/videos et exports/couvertures)
#   perl video3d.pl son 11 12 …      (seulement la piste son, puis réassemblage)
use strict; use warnings; use utf8; use open qw(:std :encoding(UTF-8)); use Encode; use Digest::MD5 qw(md5_hex);
use File::Path 'make_path'; use File::Basename 'dirname'; use Cwd 'abs_path';
my $d = decode('UTF-8', dirname(abs_path($0))); my $v = "$d/../video"; my $x = "$d/../../exports"; my $b = "$d/build"; make_path("$b/brut", "$x/videos", "$x/couvertures");
my $VOIX = $ENV{JBDIGIT_VOIX} // 'com.apple.ttsbundle.gryphon-neural_fr-FR-D_fr-FR_premium';
# ton => [demi-tons, intonation, débit, formants (sourire), gain dB]
my %TON = (normal => [0.3,1.3,0.97,1.015,0], sourire => [0.9,1.4,0.98,1.025,0], energie => [1.3,1.45,1.02,1.025,0.5], grave => [-1.2,1.18,0.92,0.99,0], bas => [-0.7,1.2,0.91,1.0,-1], doute => [0.6,1.5,0.93,1.01,0], lent => [0,1.3,0.86,1.0,0.5]);
my @DIT = ([qr/\bWhatsApp\b/i,'Ouatsape'],[qr/\bJBDigit\b/i,'Jé-Bé Dijite'],[qr/01 97 30 79 77/,'zéro un, quatre-vingt-dix-sept, trente, soixante-dix-neuf, soixante-dix-sept'],[qr/24 h\/24/i,'vingt-quatre heures sur vingt-quatre']);
my $PY = "$ENV{HOME}/.local/share/jbdigit-son/env/bin/python";   # Python et Earshot (voir tools/son)
sub run { my @c = map { encode('UTF-8', $_) } @_; system(@c) == 0 or die "échec : @_\n" }
sub lit { open my $f, '-|', map { encode('UTF-8', $_) } @_ or die; my @l = <$f>; close $f; chomp @l; @l }
sub nom { my ($n) = @_; my ($r) = grep { /^\Q$n\E(-|$)/ } lit("$b/studio", 'liste'); $r // die "vidéo inconnue : $n\n" }
# image calculée en trois morceaux en même temps, puis collés sans perte
sub rendu3 { my ($q, $nom) = @_; my @p = map { my $k = $_; my $pid = fork // die; if (!$pid) { exec(map { encode('UTF-8', $_) } "$b/studio", $q, 'part', $k, 3) or exit 1 } $pid } 0..2; my $e = 0; for (@p) { waitpid $_, 0; $e ||= $? } die "échec du rendu\n" if $e; my @m = map { "$b/$nom-part$_.mp4" } 0..2; run("$b/joint", "$b/$nom-muet.mp4", @m); unlink map { encode('UTF-8', $_) } @m }
my ($cmd, @n) = @ARGV; $cmd //= '';
if ($cmd eq 'compile') {
  run('sh', '-c', "cd '$d/studio' && swiftc -O *.swift -o ../build/studio"); run('swiftc','-O',"$d/voix.swift",'-o',"$b/voixfx"); run('swiftc','-O',"$v/audio.swift",'-o',"$b/audio"); run('swiftc','-O',"$v/mux.swift",'-o',"$b/mux"); run('swiftc','-O',"$d/joint.swift",'-o',"$b/joint"); make_path("$d/../son/build"); run('swiftc','-parse-as-library','-O',"$d/../son/mots.swift",'-o',"$d/../son/build/mots");
} elsif ($cmd eq 'voix') {
  for my $q (@n) { my $nom = nom($q); my $dir = "$b/voix/$nom"; make_path($dir); my (@t, @p); my $i = 0;
    if ($nom =~ /^(\d+)/ && $1 >= 21) {   # depuis la vidéo 21 : la voix de JBDigit, faite dans Voicebox sans retouche (tools/son/voicebox.py)
      my $l = "$b/$nom-lignes.tsv"; open my $o, '>', $l; print $o "$_\n" for lit("$b/studio", $q, 'lignes'); close $o;
      run($PY, "$d/../son/voicebox.py", 'dit', $nom, $l); run($PY, "$d/../son/voicebox.py", 'choisit', $nom, $l, $dir); run($PY, "$d/../son/voicebox.py", 'mots', $nom, $l, $dir) if $1 >= 22; print "voix : $nom\n"; next }
    for my $l (lit("$b/studio", $q, 'lignes')) { my ($ton, $txt) = split /\t/, $l, 2; $i++; my $rire = $txt =~ s/\s*\[rire\]// ? 6 : $txt =~ s/\s*\[petitrire\]// ? 3 : 0;
      $txt =~ s/$_->[0]/$_->[1]/g for @DIT; my $f = "$b/brut/" . md5_hex(encode('UTF-8', "$VOIX|$txt")); push @t, [$txt, $f] unless -s "$f.wav"; push @p, [$i, $ton, $f, $rire] }
    my $ah = "$d/ah.wav";   # un « Ah ! » de la même voix, qui sert à fabriquer le rire
    if (@t) { open my $o, '>', "$b/brut/$nom.tsv"; print $o join("\t", $VOIX, 0.5, 1, $_->[0], "$_->[1].caf"), "\n" for @t; close $o;
      run('sh','-c',"swift '$v/tts.swift' '$b/brut/$nom.tsv' >/dev/null 2>&1"); for (@t) { -s "$_->[1].caf" or die "voix absente : $_->[0]\n"; run('afconvert','-f','WAVE','-d','LEI16@44100','-c','1',"$_->[1].caf","$_->[1].wav"); unlink "$_->[1].caf" } }
    for (@p) { my ($k, $ton, $f, $r) = @$_; my @s = @{$TON{$ton} // $TON{normal}}; my $pl = "$b/brut/$nom-$k.tsv"; open my $o, '>', $pl;
      print $o join("\t", 'dit', "$f.wav", @s, $r ? 0.1 : 0.02, ($k > 1 && $k % 2) ? 1 : 0), "\n"; print $o join("\t", 'rire', $ah, 240, $r, -1.5, 0.05, 1), "\n" if $r; close $o;
      run("$b/voixfx", sprintf('%s/%02d.wav', $dir, $k), $pl) } print "voix : $nom ($i phrases)\n" }
} elsif ($cmd eq 'rendu' || $cmd eq 'son') {
  for my $q (@n) { my $nom = nom($q); if ($cmd eq 'rendu') { rendu3($q, $nom); run("$b/studio", $q, 'son'); run("$b/studio", $q, 'couverture', "$x/couvertures/$nom.jpg") } else { run("$b/studio", $q, 'son') }
    run("$b/audio", "$b/$nom-son.json", "$b/$nom.wav");
    my $plan = "$d/../son/plans/$nom.json"; my $piste = "$b/$nom.wav";   # vrais effets sonores, posés par tools/son/mixe.py
    if (-e encode('UTF-8', $plan)) { $piste = "$b/$nom-final.wav"; run($PY, "$d/../son/mixe.py", $plan, "$b/$nom.wav", "$b/$nom-son.json", $piste, "$b/$nom-rapport.json"); run($PY, "$d/../son/verif.py", $piste, "$b/$nom-final-effets.wav", "$b/$nom-son.json", "$b/$nom-rapport.json") }
    run("$b/mux", "$b/$nom-muet.mp4", $piste, "$x/videos/pub-jbdigit-$nom.mp4") }
} else { die "usage : perl video3d.pl compile | voix N… | rendu N… | son N…\n" }
