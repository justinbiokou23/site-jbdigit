#!/usr/bin/perl
# Petit serveur local pour prévisualiser dist/ :  perl tools/serve.pl [port] [--lan]
# --lan : rend le site accessible aux appareils du même Wi-Fi (ex. votre téléphone)
use strict;
use warnings;
use IO::Socket::INET;
use IO::Select;
use File::Basename qw(dirname);
use Cwd qw(abs_path);

my $root = dirname(dirname(abs_path(__FILE__))) . '/dist';
my $lan  = grep { $_ eq '--lan' } @ARGV;
my ($port) = grep { /^\d+$/ } @ARGV;
$port //= 4321;
# sous-dossier éventuel (url de config.json, ex. /site-jbdigit sur GitHub Pages)
my $prefix = "";
if (open my $cf, "<", dirname($root) . "/config.json") { local $/; my ($u) = <$cf> =~ /"url"\s*:\s*"([^"]*)"/; ($prefix) = ($u // "") =~ m{^https?://[^/]+(/[^"]*?)/*$}; $prefix //= ""; }
my %mime = (html => 'text/html; charset=utf-8', css => 'text/css; charset=utf-8', js => 'text/javascript; charset=utf-8',
  svg => 'image/svg+xml', png => 'image/png', jpg => 'image/jpeg', jpeg => 'image/jpeg', webp => 'image/webp', avif => 'image/avif',
  ico => 'image/x-icon', xml => 'application/xml; charset=utf-8', txt => 'text/plain; charset=utf-8', json => 'application/json',
  webmanifest => 'application/manifest+json', woff2 => 'font/woff2');

my $srv = IO::Socket::INET->new(LocalAddr => ($lan ? '0.0.0.0' : '127.0.0.1'), LocalPort => $port, Listen => 20, ReuseAddr => 1) or die "port $port : $!";
$| = 1;
print "JBDigit en local : http://localhost:$port\n";
if ($lan) { for my $if (qw(en0 en1)) { my $ip = `ipconfig getifaddr $if 2>/dev/null`; chomp $ip; print "Sur votre téléphone (même Wi-Fi) : http://$ip:$port\n" if $ip; } }

sub send_file {
  my ($c, $status, $path) = @_;
  my ($ext) = $path =~ /\.(\w+)$/;
  open my $fh, '<:raw', $path or return;
  local $/; my $body = <$fh>; close $fh;
  print $c "HTTP/1.1 $status\r\nContent-Type: " . ($mime{lc($ext // '')} // 'application/octet-stream') .
           "\r\nContent-Length: " . length($body) . "\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n$body";
}

while (my $c = $srv->accept) {
  # ignore les connexions ouvertes mais muettes (préconnexion des navigateurs)
  unless (IO::Select->new($c)->can_read(5)) { close $c; next; }
  my $req = <$c> // ''; while (my $l = <$c>) { last if $l =~ /^\r?\n$/; }
  my ($path) = $req =~ m{^\w+ ([^ ?#]*)};
  $path //= '/';
  $path =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
  $path =~ s{\.\.}{}g;
  if (length $prefix) {
    if ($path eq "/" || $path eq $prefix) { print $c "HTTP/1.1 302 Found\r\nLocation: $prefix/\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"; close $c; next; }
    $path =~ s{^\Q$prefix\E(?=/)}{};
  }
  my $f = "$root$path";
  if (-d $f && $path !~ m{/$}) { print $c "HTTP/1.1 301 Moved\r\nLocation: $path/\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"; close $c; next; }
  $f .= 'index.html' if -d $f;
  if (-f $f) { send_file($c, '200 OK', $f); } else { send_file($c, '404 Not Found', "$root/404.html"); }
  print "$req" =~ s/\r?\n//r, "\n";
  close $c;
}
