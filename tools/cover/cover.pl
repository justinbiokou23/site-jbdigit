#!/usr/bin/perl
# Couverture Facebook JBDigit (1640 x 924, format 16:9 recommandé par Facebook).
# Usage (serveur local lancé : perl tools/serve.pl) :  perl tools/cover/cover.pl
# Écrit tools/cover/cover-facebook.html puis l'exporte en PNG dans exports/.
use strict;
use warnings;
use utf8;
use File::Basename qw(dirname);
use Cwd qw(abs_path);

binmode STDOUT, ':encoding(UTF-8)';
my $dir  = dirname(abs_path(__FILE__));
my $root = dirname(dirname($dir));

# Icônes reprises de build.pl et coordonnées de config.json
open my $b, '<:encoding(UTF-8)', "$root/build.pl" or die; my $build = do { local $/; <$b> }; close $b;
my %ic; $ic{$1} = $2 while $build =~ /^  '(instagram|facebook|tiktok)'\s+=> '(.*)',$/mg;
($ic{whatsapp}) = $build =~ /^my \$WHATSAPP = '(.*)';$/m;
open my $c, '<:encoding(UTF-8)', "$root/config.json" or die; my $cfg = do { local $/; <$c> }; close $c;
my ($phone) = $cfg =~ /"phone_display": "([^"]+)"/;
my ($tagline) = $cfg =~ /"tagline": "([^"]+)"/;
open my $l, '<:encoding(UTF-8)', "$root/src/partials/logo-mark.html" or die; my $logo = do { local $/; <$l> }; close $l;
$logo =~ s/class="[^"]*"/class="logo"/;

sub icon { my ($n, $cls) = @_; qq{<svg class="$cls" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">$ic{$n}</svg>} }

my $site = 'http://localhost:4321/';
my $html = <<"HTML";
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8">
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Manrope:wght\@400;500;600;700&family=Sora:wght\@600;700;800&display=block" rel="stylesheet">
<style>
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:1640px;height:924px;overflow:hidden}
body{position:relative;font-family:Manrope,sans-serif;color:#eef3ff;
  background:
    radial-gradient(60% 70% at 74% 48%, rgba(37,99,235,.55), transparent 70%),
    radial-gradient(40% 50% at 10% 15%, rgba(56,140,255,.22), transparent 70%),
    radial-gradient(30% 40% at 95% 90%, rgba(95,211,230,.18), transparent 70%),
    linear-gradient(160deg,#071233 0%,#0a1840 45%,#050a1e 100%)}
.grid{position:absolute;inset:0;background-image:linear-gradient(rgba(120,160,255,.07) 1px,transparent 1px),linear-gradient(90deg,rgba(120,160,255,.07) 1px,transparent 1px);background-size:56px 56px;
  -webkit-mask-image:radial-gradient(70% 80% at 60% 50%,#000 30%,transparent 80%)}
.streaks{position:absolute;inset:0}
.floor{position:absolute;left:640px;top:690px;width:1000px;height:120px;background:radial-gradient(50% 50% at 50% 50%,rgba(80,150,255,.45),transparent 70%);filter:blur(10px)}
/* bloc marque */
.brand{position:absolute;left:110px;top:300px;width:680px}
.wordmark{display:flex;align-items:center;gap:26px}
.logo{width:108px;height:108px;filter:drop-shadow(0 12px 40px rgba(75,147,251,.55))}
.name{font-family:Sora,sans-serif;font-weight:800;font-size:116px;letter-spacing:-4px;line-height:1}
.name b{font-weight:800;background:linear-gradient(90deg,#4b93fb,#5fd3e6);-webkit-background-clip:text;color:transparent}
.tag{margin-top:26px;font-size:33px;font-weight:500;line-height:1.3;color:rgba(238,243,255,.92)}
.bar{margin:26px 0 22px;width:74px;height:4px;border-radius:4px;background:linear-gradient(90deg,#4b93fb,#5fd3e6)}
.services{display:flex;align-items:center;gap:14px;white-space:nowrap;font-size:17px;font-weight:700;letter-spacing:1.8px;text-transform:uppercase;color:rgba(238,243,255,.9)}
.services i{width:7px;height:7px;border-radius:50%;background:#5fd3e6;box-shadow:0 0 12px #5fd3e6}
.wa{margin-top:34px;display:inline-flex;align-items:center;gap:14px;padding:14px 26px 14px 16px;border-radius:999px;background:rgba(37,211,102,.12);border:1.5px solid rgba(37,211,102,.55);font-size:25px;font-weight:700}
.wa span.ic{display:grid;place-items:center;width:42px;height:42px;border-radius:50%;background:#25d366;color:#fff}
.wa svg{width:26px;height:26px}
.wa small{font-size:17px;font-weight:600;color:rgba(238,243,255,.7);margin-left:6px}
/* ordinateur */
.laptop{position:absolute;left:800px;top:250px;width:640px}
.lid{position:relative;padding:14px 14px 18px;border-radius:22px;background:linear-gradient(160deg,#2b3550,#0d1222);border:2px solid #56617d;
  box-shadow:0 40px 80px rgba(0,0,0,.55),0 0 60px rgba(75,147,251,.35)}
.screen{position:relative;width:608px;height:380px;overflow:hidden;border-radius:6px;background:#0b1122}
.screen iframe{width:1440px;height:900px;border:0;transform:scale(.4222);transform-origin:0 0}
.deck{height:26px;margin:0 -46px;background:linear-gradient(#aeb7c9,#5c6680 60%,#2a3146);clip-path:polygon(4% 0,96% 0,100% 100%,0 100%);border-radius:0 0 18px 18px}
.notch{width:130px;height:7px;margin:-26px auto 0;position:relative;border-radius:0 0 8px 8px;background:#3b4560}
/* téléphone */
.phone{position:absolute;left:1350px;top:372px;width:196px;height:390px;padding:9px;border-radius:34px;background:linear-gradient(160deg,#3a4664,#0c1222);border:2px solid #6a7694;
  box-shadow:0 30px 70px rgba(0,0,0,.6),0 0 50px rgba(95,211,230,.3)}
.phone .in{width:100%;height:100%;padding-top:30px;overflow:hidden;border-radius:26px;background:#0b1122}
.phone iframe{width:390px;height:750px;border:0;transform:scale(.4564);transform-origin:0 0}
.phone:after{content:"";position:absolute;top:16px;left:50%;width:60px;height:16px;margin-left:-30px;border-radius:10px;background:#05080f}
/* réseaux + carte résultats */
.tile{position:absolute;display:grid;place-items:center;width:66px;height:66px;border-radius:18px;color:#fff;border:1.5px solid rgba(255,255,255,.25);box-shadow:0 14px 30px rgba(0,0,0,.45)}
.tile svg{width:34px;height:34px}
.tk{left:1196px;top:206px;background:#0b0b10;transform:rotate(-8deg)}
.tk svg{filter:drop-shadow(2px 1px 0 #fe2c55) drop-shadow(-2px -1px 0 #25f4ee)}
.ig{left:1278px;top:190px;background:radial-gradient(circle at 30% 107%,#fdf497 0%,#fd5949 45%,#d6249f 60%,#285aeb 90%)}
.fb{left:1238px;top:270px;width:58px;height:58px;background:#1877f2;transform:rotate(6deg)}
.fb svg{width:30px;height:30px}
.card{position:absolute;left:1372px;top:196px;width:212px;padding:18px 18px 16px;border-radius:18px;background:rgba(14,28,66,.72);border:1.5px solid rgba(120,170,255,.35);backdrop-filter:blur(10px);box-shadow:0 18px 40px rgba(0,0,0,.45)}
.card svg{width:100%;height:40px}
.card p{margin-top:8px;font-size:15px;font-weight:600;line-height:1.55;color:rgba(238,243,255,.88)}
.card p:before{content:"";display:inline-block;width:7px;height:7px;margin-right:8px;border-radius:50%;background:#5fd3e6;vertical-align:2px}
</style></head>
<body>
<div class="grid"></div>
<svg class="streaks" viewBox="0 0 1640 924" preserveAspectRatio="none">
  <defs>
    <linearGradient id="s1" x1="0" x2="1"><stop offset="0" stop-color="#5fd3e6" stop-opacity="0"/><stop offset=".55" stop-color="#5fd3e6" stop-opacity=".95"/><stop offset="1" stop-color="#4b93fb" stop-opacity="0"/></linearGradient>
    <linearGradient id="s2" x1="0" x2="1"><stop offset="0" stop-color="#4b93fb" stop-opacity="0"/><stop offset=".5" stop-color="#4b93fb" stop-opacity=".8"/><stop offset="1" stop-color="#4b93fb" stop-opacity="0"/></linearGradient>
    <filter id="glow"><feGaussianBlur stdDeviation="4" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  </defs>
  <path d="M520 760 C 820 640, 1080 330, 1640 150" stroke="url(#s1)" stroke-width="3" fill="none" filter="url(#glow)"/>
  <path d="M600 820 C 900 700, 1180 420, 1640 300" stroke="url(#s2)" stroke-width="2" fill="none" filter="url(#glow)"/>
  <path d="M0 210 C 260 150, 520 160, 760 90" stroke="url(#s2)" stroke-width="1.5" fill="none" opacity=".6"/>
</svg>
<div class="floor"></div>

<div class="brand">
  <div class="wordmark">$logo<div class="name">JB<b>DIGIT</b></div></div>
  <p class="tag">Votre vision. Notre expertise.<br>Des résultats en ligne.</p>
  <div class="bar"></div>
  <div class="services">Sites vitrines <i></i> Sites e-commerce <i></i> Référencement SEO</div>
  <div class="wa"><span class="ic">@{[ icon('whatsapp','') ]}</span>$phone<small>· Cotonou, Bénin</small></div>
</div>

<div class="laptop">
  <div class="lid"><div class="screen"><iframe src="$site" scrolling="no" sandbox="allow-same-origin"></iframe></div></div>
  <div class="deck"></div><div class="notch"></div>
</div>
<div class="phone"><div class="in"><iframe src="$site" scrolling="no" sandbox="allow-same-origin"></iframe></div></div>

<div class="tile tk">@{[ icon('tiktok','') ]}</div>
<div class="tile ig">@{[ icon('instagram','') ]}</div>
<div class="tile fb">@{[ icon('facebook','') ]}</div>
<div class="card">
  <svg viewBox="0 0 176 54"><defs><linearGradient id="cg" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#4b93fb" stop-opacity=".45"/><stop offset="1" stop-color="#4b93fb" stop-opacity="0"/></linearGradient></defs>
    <path d="M2 48 L34 40 L62 43 L92 28 L120 31 L150 12 L174 4 L174 54 L2 54Z" fill="url(#cg)"/>
    <path d="M2 48 L34 40 L62 43 L92 28 L120 31 L150 12 L174 4" stroke="#5fd3e6" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M160 4 h14 v14" stroke="#5fd3e6" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <p>Plus de visibilité<br>Plus de clients<br>Plus de résultats</p>
</div>
</body></html>
HTML
$html =~ s{<p>Plus de visibilité<br>Plus de clients<br>Plus de résultats</p>}{<p>Plus de visibilité</p><p style="margin-top:2px">Plus de clients</p><p style="margin-top:2px">Plus de résultats</p>};

open my $o, '>:encoding(UTF-8)', "$dir/cover-facebook.html" or die; print $o $html; close $o;
print "Maquette : $dir/cover-facebook.html\n";

mkdir "$root/exports";
my $out = "$root/exports/couverture-facebook-jbdigit.png";
system('swift', "$dir/snapshot.swift", "$dir/cover-facebook.html", $out, 1640, 924) == 0 or die "export échoué\n";
print "Image : $out\n";
