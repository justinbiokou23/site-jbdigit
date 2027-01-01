#!/usr/bin/perl
# ---------------------------------------------------------------------------
#  JBDigit — assemblage du site statique
#  Usage :  perl build.pl          (génère le dossier dist/ prêt à mettre en ligne)
#
#  - src/layout.html        : gabarit commun (<head>, header, footer…)
#  - src/partials/*.html    : blocs réutilisables  {{> nom}}
#  - src/pages/*.html       : pages (front matter entre --- … ---)
#  - src/assets/            : images, js, favicon (copiés dans dist/assets)
#  - src/static/            : fichiers copiés à la racine de dist/
#  - config.json            : coordonnées de l'agence  {{site.cle}}
#  - Tailwind CSS           : src/styles/app.css -> dist/assets/css/app.css
# ---------------------------------------------------------------------------
use strict;
use warnings;
use utf8;
use Digest::MD5;
use JSON::PP;
use File::Path qw(make_path remove_tree);
use File::Copy qw(copy);
use File::Find;
use File::Basename qw(dirname);
use POSIX qw(strftime);
use Encode qw(encode);
use Cwd qw(abs_path);

binmode STDOUT, ':encoding(UTF-8)';
chdir dirname(abs_path(__FILE__)) or die $!;

sub slurp { my ($f) = @_; open my $fh, '<:encoding(UTF-8)', $f or die "$f: $!"; local $/; my $c = <$fh>; close $fh; return $c; }
sub spew  { my ($f, $c) = @_; make_path(dirname($f)); open my $fh, '>:encoding(UTF-8)', $f or die "$f: $!"; print $fh $c; close $fh; }

my $site = JSON::PP->new->decode(slurp('config.json'));
my $DIST = $ENV{JBDIGIT_DIST} // 'dist';   # dossier de sortie (autre dossier pour la copie GitHub Pages)
my $date = strftime('%Y-%m-%d', localtime);
my $year = strftime('%Y', localtime);
my $build = strftime('%Y%m%d%H%M', localtime);
(my $base = $site->{url}) =~ s{/+$}{};
# Sous-dossier du site (ex. /site-jbdigit sur GitHub Pages) : vide sur un vrai domaine
my ($prefix) = $base =~ m{^https?://[^/]+(/.*)?$};
$prefix //= "";
# JBDIGIT_BASE_PATH : force le sous-dossier des liens (ex. /site-jbdigit pour la copie GitHub Pages)
$prefix = $ENV{JBDIGIT_BASE_PATH} if defined $ENV{JBDIGIT_BASE_PATH};
$prefix =~ s{/+$}{};

# Préfixe les chemins absolus (/assets/…, /contact/…) quand le site vit dans un sous-dossier
sub prefix_paths {
  my ($html) = @_;
  return $html unless length $prefix;
  $html =~ s{\b(href|src)="/(?!/)}{$1="$prefix/}g;
  $html =~ s{(srcset=")([^"]*)}{$1 . join(", ", map { s{^/(?!/)}{$prefix/}r } split /,\s*/, $2)}ge;
  return $html;
}

# --------------------------------------------------------------------- icônes
my %ICON = (
  'check'        => '<path d="M20 6 9 17l-5-5"/>',
  'arrow-right'  => '<path d="M5 12h14"/><path d="m12 5 7 7-7 7"/>',
  'arrow-up-right' => '<path d="M7 7h10v10"/><path d="M7 17 17 7"/>',
  'zap'          => '<path d="M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z"/>',
  'smartphone'   => '<rect width="14" height="20" x="5" y="2" rx="2"/><path d="M12 18h.01"/>',
  'layout'       => '<rect width="18" height="7" x="3" y="3" rx="1"/><rect width="9" height="7" x="3" y="14" rx="1"/><rect width="5" height="7" x="16" y="14" rx="1"/>',
  'cart'         => '<circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/>',
  'search'       => '<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
  'trending-up'  => '<polyline points="22 7 13.5 15.5 8.5 10.5 2 17"/><polyline points="16 7 22 7 22 13"/>',
  'credit-card'  => '<rect width="20" height="14" x="2" y="5" rx="2"/><line x1="2" x2="22" y1="10" y2="10"/>',
  'truck'        => '<path d="M14 18V6a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2v11a1 1 0 0 0 1 1h2"/><path d="M15 18H9"/><path d="M19 18h2a1 1 0 0 0 1-1v-3.65a1 1 0 0 0-.22-.624l-3.48-4.35A1 1 0 0 0 17.52 8H14"/><circle cx="17" cy="18" r="2"/><circle cx="7" cy="18" r="2"/>',
  'shield'       => '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/>',
  'gauge'        => '<path d="m12 14 4-4"/><path d="M3.34 19a10 10 0 1 1 17.32 0"/>',
  'map-pin'      => '<path d="M20 10c0 4.993-5.539 10.193-7.399 11.799a1 1 0 0 1-1.202 0C9.539 20.193 4 14.993 4 10a8 8 0 0 1 16 0"/><circle cx="12" cy="10" r="3"/>',
  'mail'         => '<rect width="20" height="16" x="2" y="4" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>',
  'instagram'    => '<rect width="20" height="20" x="2" y="2" rx="5" ry="5"/><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"/><line x1="17.5" x2="17.51" y1="6.5" y2="6.5"/>',
  'facebook'     => '<path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"/>',
  'tiktok'       => '<path fill="currentColor" stroke="none" d="M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z"/>',
  'phone'        => '<path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"/>',
  'clock'        => '<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
  'sparkles'     => '<path d="M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .963 0L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.963 0z"/>',
  'target'       => '<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/>',
  'file-text'    => '<path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/><path d="M10 9H8"/><path d="M16 13H8"/><path d="M16 17H8"/>',
  'link'         => '<path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/>',
  'bar-chart'    => '<path d="M3 3v18h18"/><path d="M18 17V9"/><path d="M13 17V5"/><path d="M8 17v-3"/>',
  'store'        => '<path d="m2 7 4.41-4.41A2 2 0 0 1 7.83 2h8.34a2 2 0 0 1 1.42.59L22 7"/><path d="M4 12v8a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-8"/><path d="M15 22v-4a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4"/><path d="M2 7h20"/>',
  'globe'        => '<circle cx="12" cy="12" r="10"/><path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20"/><path d="M2 12h20"/>',
  'layers'       => '<path d="M12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83Z"/><path d="m22 17.65-9.17 4.16a2 2 0 0 1-1.66 0L2 17.65"/><path d="m22 12.65-9.17 4.16a2 2 0 0 1-1.66 0L2 12.65"/>',
  'message'      => '<path d="M7.9 20A9 9 0 1 0 4 16.1L2 22Z"/>',
  'x'            => '<path d="M18 6 6 18"/><path d="m6 6 12 12"/>',
  'plus'         => '<path d="M5 12h14"/><path d="M12 5v14"/>',
  'package'      => '<path d="m7.5 4.27 9 5.15"/><path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>',
  'pen'          => '<path d="M12 20h9"/><path d="M16.376 3.622a1 1 0 0 1 3.002 3.002L7.368 18.635a2 2 0 0 1-.855.506l-2.872.838a.5.5 0 0 1-.62-.62l.838-2.872a2 2 0 0 1 .506-.854z"/>',
  'users'        => '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
  'rocket'       => '<path d="M4.5 16.5c-1.5 1.26-2 5-2 5s3.74-.5 5-2c.71-.84.7-2.13-.09-2.91a2.18 2.18 0 0 0-2.91-.09z"/><path d="m12 15-3-3a22 22 0 0 1 2-3.95A12.88 12.88 0 0 1 22 2c0 2.72-.78 7.5-6 11a22.35 22.35 0 0 1-4 2z"/><path d="M9 12H4s.55-3.03 2-4c1.62-1.08 5 0 5 0"/><path d="M12 15v5s3.03-.55 4-2c1.08-1.62 0-5 0-5"/>',
  'wrench'       => '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
  'menu'         => '<path d="M4 7h16"/><path d="M4 12h16"/><path d="M4 17h10"/>',
  'chevron-down' => '<path d="m6 9 6 6 6-6"/>',
  'award'        => '<circle cx="12" cy="8" r="6"/><path d="M15.477 12.89 17 22l-5-3-5 3 1.523-9.11"/>',
  'code'         => '<polyline points="16 18 22 12 16 6"/><polyline points="8 6 2 12 8 18"/>',
  'image'        => '<rect width="18" height="18" x="3" y="3" rx="2" ry="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/>',
  'calendar'     => '<rect width="18" height="18" x="3" y="4" rx="2"/><path d="M16 2v4"/><path d="M8 2v4"/><path d="M3 10h18"/>',
  'x-circle'     => '<circle cx="12" cy="12" r="10"/><path d="m15 9-6 6"/><path d="m9 9 6 6"/>',
);
my $WHATSAPP = '<path fill="currentColor" stroke="none" d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 0 1-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 0 1-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 0 1 2.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0 0 12.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 0 0 5.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 0 0-3.48-8.413Z"/>';

sub icon {
  my ($name, $cls) = @_;
  $cls = defined $cls && length $cls ? $cls : 'size-5';
  my $inner = $name eq 'whatsapp' ? $WHATSAPP : $ICON{$name};
  die "Icône inconnue : $name\n" unless defined $inner;
  return qq{<svg class="$cls shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false">$inner</svg>};
}

sub urlenc { my $s = encode('UTF-8', shift); $s =~ s/([^A-Za-z0-9\-_.~])/sprintf('%%%02X', ord $1)/ge; return $s; }
sub esc_attr { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/"/&quot;/g; $s =~ s/</&lt;/g; return $s; }
sub json_str { my $s = JSON::PP->new->allow_nonref->encode(shift); return $s; }

# ------------------------------------------------------------------- partials
my %partial;
for my $f (glob 'src/partials/*.html') { (my $n = $f) =~ s{.*/|\.html$}{}g; $partial{$n} = slurp($f); }
my $layout = slurp('src/layout.html');

sub render {
  my ($html, $page) = @_;
  # inclusions (imbriquées)
  for (1 .. 6) { last unless $html =~ s/\{\{>\s*([\w-]+)\s*\}\}/exists $partial{$1} ? $partial{$1} : die "Partial inconnu : $1\n"/ge; }
  $html =~ s/\{\{page\.(\w+)\}\}/exists $page->{$1} ? $page->{$1} : ''/ge;
  $html =~ s/\{\{site\.(\w+)\}\}/exists $site->{$1} ? $site->{$1} : die "Clé config inconnue : $1\n"/ge;
  $html =~ s/\{\{year\}\}/$year/g;
  $html =~ s/\{\{build\}\}/$build/g;
  $html =~ s/\{\{base\}\}/$base/g;
  # lien WhatsApp avec message pré-rempli : {{wa:Bonjour…}}
  $html =~ s/\{\{wa:(.*?)\}\}/'https:\/\/wa.me\/' . $site->{whatsapp} . '?text=' . urlenc($1)/ge;
  $html =~ s/\{\{wa\}\}/'https:\/\/wa.me\/' . $site->{whatsapp}/ge;
  # icônes : {{icon:nom}} ou {{icon:nom:classes}}
  $html =~ s/\{\{icon:([\w-]+)(?::([^}]*))?\}\}/icon($1, $2)/ge;
  # lien actif dans la navigation : {{active:cle}}
  $html =~ s{\{\{current:([\w-]+)\}\}}{(defined $page->{service} && $page->{service} eq $1) ? ' aria-current="page"' : ''}ge;
  $html =~ s{\{\{active:([\w-]+)\}\}}{(defined $page->{nav} && $page->{nav} eq $1) ? ' aria-current="page"' : ''}ge;
  # numéro de version des images (change avec leur contenu, pour éviter les anciennes copies en cache)
  $html =~ s{(?<=["\s,])(/assets/img/[\w/.-]+\.(?:svg|jpg|png|webp))(?=["\s,])}{$1 . img_version($1)}ge;
  return $html;
}
my %img_version;
sub img_version {
  my $path = shift;
  return $img_version{$path} //= do {
    open my $fh, '<:raw', "src$path" or die "Image introuvable : $path\n";
    '?v=' . substr(Digest::MD5->new->addfile($fh)->hexdigest, 0, 8);
  };
}

# --------------------------------------------------------------------- pages
remove_tree($DIST);
make_path($DIST);
my @sitemap;

for my $file (sort glob 'src/pages/*.html') {
  my $src = slurp($file);
  my %page = (changefreq => 'monthly', priority => '0.7', robots => 'index, follow', og_image => '/assets/img/og-jbdigit.jpg?v=3', sitemap => 'yes', nav => '', head => '');
  if ($src =~ s/\A---\s*\n(.*?)\n---\s*\n//s) {
    for my $line (split /\n/, $1) { $page{$1} = $2 if $line =~ /^\s*(\w+)\s*:\s*(.*?)\s*$/; }
  }
  die "$file : 'path' manquant\n" unless $page{path};
  if ($src =~ s/<!--\s*HEAD\s*-->(.*?)<!--\s*\/HEAD\s*-->//s) { $page{head} = $1; }

  $page{canonical} = $base . $page{path};
  $page{title_attr} = esc_attr($page{title});
  $page{description_attr} = esc_attr($page{description});

  # Fil d'Ariane (HTML + données structurées)
  if ($page{crumb}) {
    my @items = (['Accueil', '/']);
    push @items, [$page{crumb_parent}, $page{crumb_parent_path}] if $page{crumb_parent};
    push @items, [$page{crumb}, $page{path}];
    my @li; my @ld; my $i = 0;
    for my $it (@items) {
      $i++;
      my $last = $i == @items;
      push @li, $last
        ? qq{<li aria-current="page" class="text-fg/90">$it->[0]</li>}
        : qq{<li><a class="hover:text-fg transition-colors" href="$it->[1]">$it->[0]</a></li><li aria-hidden="true" class="opacity-40">/</li>};
      push @ld, '{"@type":"ListItem","position":' . $i . ',"name":' . json_str($it->[0]) . ',"item":"' . $base . $it->[1] . '"}';
    }
    $page{breadcrumb} = qq{<nav aria-label="Fil d'Ariane" data-reveal><ol class="flex flex-wrap items-center gap-2 text-sm text-muted">} . join('', @li) . '</ol></nav>';
    $page{head} .= "\n" . '<script type="application/ld+json">{"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[' . join(',', @ld) . ']}</script>';
  }

  my $html = $layout;
  $html =~ s/\{\{content\}\}/$src/;
  $html = render($html, \%page);
  $html = prefix_paths($html);
  if ($html =~ /\{\{[^}]*\}\}/) { warn "Attention : balise non résolue dans $file : $&\n"; }

  my $out = $page{path} eq '/' ? "$DIST/index.html"
          : $page{path} =~ /\.html$/ ? "$DIST$page{path}"
          : "$DIST$page{path}index.html";
  spew($out, $html);
  push @sitemap, \%page if $page{sitemap} eq 'yes';
  print "  page  $page{path}\n";
}

# ------------------------------------------------------- sitemap & robots.txt
my $xml = qq{<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n};
for my $p (sort { $b->{priority} <=> $a->{priority} || $a->{path} cmp $b->{path} } @sitemap) {
  $xml .= "  <url>\n    <loc>$p->{canonical}</loc>\n    <lastmod>$date</lastmod>\n    <changefreq>$p->{changefreq}</changefreq>\n    <priority>$p->{priority}</priority>\n  </url>\n";
}
$xml .= "</urlset>\n";
spew("$DIST/sitemap.xml", $xml);
spew("$DIST/robots.txt", "User-agent: *\nAllow: /\nDisallow: /404.html\n\nSitemap: $base/sitemap.xml\n");
print "  sitemap.xml + robots.txt\n";

# ---------------------------------------------------------- fichiers statiques
sub copy_tree {
  my ($from, $to) = @_;
  return unless -d $from;
  find({ no_chdir => 1, wanted => sub {
    return if -d $_ || /\.DS_Store$/;
    (my $rel = $File::Find::name) =~ s{^\Q$from\E/?}{};
    make_path(dirname("$to/$rel"));
    copy($_, "$to/$rel") or die "copie $_ : $!";
  } }, $from);
}
copy_tree('src/assets', "$DIST/assets");
copy_tree('src/static', $DIST);
if (length $prefix) {
  my $m = slurp("$DIST/site.webmanifest");
  $m =~ s{"/}{"$prefix/}g;
  spew("$DIST/site.webmanifest", $m);
}
if (length $prefix) {
  my $js = slurp("$DIST/assets/js/main.js");
  $js =~ s{url: '/}{url: '$prefix/}g;
  spew("$DIST/assets/js/main.js", $js);
}
spew("$DIST/.nojekyll", "");   # GitHub Pages : servir les fichiers tels quels

# --------------------------------------------------------------- Tailwind CSS
my $tw = './tools/tailwindcss';
if (-x $tw) {
  system($tw, '-i', 'src/styles/app.css', '-o', "$DIST/assets/css/app.css", '--minify') == 0
    or die "Tailwind a échoué\n";
  print "  css   assets/css/app.css\n";
} else {
  warn "tools/tailwindcss introuvable : CSS non généré\n";
}
print "Site généré dans $DIST/ ($build)\n";
