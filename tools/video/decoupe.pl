#!/usr/bin/perl
# Découpe un enregistrement « une phrase, une pause d'environ 2 s, la phrase suivante… »
# en fichiers 01.wav, 02.wav… pour voix-off/<vidéo>/.
# usage : perl tools/video/decoupe.pl enregistrement.wav <nombre de phrases> voix-off/<vidéo>
#   (WAV 16 bits mono ; passez d'abord le fichier dans debruit.swift si besoin)
# Les pauses les plus longues séparent les phrases : les petites respirations à l'intérieur
# d'une phrase ne la coupent pas.
use strict;
use warnings;
use File::Path qw(make_path);

my ($in, $count, $outdir) = @ARGV;
die "usage : perl decoupe.pl enregistrement.wav nombre dossier\n" unless $outdir && $count && $count > 0;
open my $h, '<:raw', $in or die "$in : $!\n"; local $/; my $d = <$h>; close $h;
my $sr = unpack('V', substr($d, index($d, 'fmt ') + 12, 4));
my $p = index($d, 'data'); my $len = unpack('V', substr($d, $p + 4, 4));
my @s = unpack('s<*', substr($d, $p + 8, $len));

# enveloppe par tranches de 50 ms
my $w = int($sr / 20); my @db;
for (my $i = 0; $i + $w <= @s; $i += $w) {
  my $e = 0; $e += $_ * $_ for @s[$i .. $i + $w - 1];
  push @db, 10 * log(($e / $w + 1e-9) / 32768**2) / log(10);
}
my @sorted = sort { $a <=> $b } @db;
my ($floor, $loud) = ($sorted[@sorted * .1], $sorted[@sorted * .9]);
my $thr = $floor + ($loud - $floor) * .3;

# blocs de parole, sans les petits bruits isolés (< 0,25 s)
my @blocks; my $start;
for my $k (0 .. $#db) {
  if ($db[$k] > $thr) { $start //= $k }
  elsif (defined $start) { push @blocks, [$start, $k]; undef $start }
}
push @blocks, [$start, scalar @db] if defined $start;
# (un vrai passage parlé monte à moins de 12 dB du niveau habituel de la voix)
@blocks = grep {
  my ($b0, $b1) = @$_; my $mx = -200; $mx < $_ and $mx = $_ for @db[$b0 .. $b1 - 1];
  ($b1 - $b0) * .05 >= .2 && $mx >= $loud - 12
} @blocks;
die sprintf("Seulement %d passages parlés trouvés pour %d phrases attendues\n", scalar @blocks, $count) if @blocks < $count;

# garde les ($count - 1) plus grandes pauses comme séparations
my @gaps = sort { ($blocks[$b + 1][0] - $blocks[$b][1]) <=> ($blocks[$a + 1][0] - $blocks[$a][1]) } 0 .. $#blocks - 1;
my %cut = map { $_ => 1 } @gaps[0 .. $count - 2];
my @phr = ([@{ $blocks[0] }]);
for my $i (1 .. $#blocks) {
  if ($cut{$i - 1}) { push @phr, [@{ $blocks[$i] }] } else { $phr[-1][1] = $blocks[$i][1] }
}

make_path($outdir);
unlink glob("$outdir/[0-9][0-9].*");
for my $i (0 .. $#phr) {
  my ($a, $b) = map { $_ * $w } @{ $phr[$i] };
  my $prevEnd = $i ? $phr[$i - 1][1] * $w : 0;
  my $nextBeg = $i < $#phr ? $phr[$i + 1][0] * $w : scalar @s;
  $a = $a - int(.12 * $sr); $a = $prevEnd + int(($phr[$i][0] * $w - $prevEnd) / 2) if $i && $a < $prevEnd + ($phr[$i][0] * $w - $prevEnd) / 2;
  $a = 0 if $a < 0;
  $b = $b + int(.2 * $sr); $b = $nextBeg - int(($nextBeg - $phr[$i][1] * $w) / 2) if $i < $#phr && $b > $nextBeg - ($nextBeg - $phr[$i][1] * $w) / 2;
  $b = $#s if $b > $#s;
  my $pcm = pack('s<*', @s[$a .. $b]);
  my $f = sprintf('%s/%02d.wav', $outdir, $i + 1);
  open my $o, '>:raw', $f or die "$f : $!\n";
  print $o 'RIFF', pack('V', 36 + length $pcm), 'WAVEfmt ', pack('VvvVVvv', 16, 1, 1, $sr, $sr * 2, 2, 16), 'data', pack('V', length $pcm), $pcm;
  close $o;
  printf "  %02d  %5.1f s → %5.1f s  (%.1f s)\n", $i + 1, $a / $sr, $b / $sr, ($b - $a) / $sr;
}
