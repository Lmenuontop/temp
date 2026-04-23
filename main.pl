#!/usr/bin/perl
use strict;
use warnings;
use POSIX qw(round);
#TODO: add the rectangle function 
# --- Setup / Constants ---
my $width = 800;
my $height = 600;

my $white = { r => 255, g => 255, b => 255 };
my $red   = { r => 255, g => 0,   b => 0   };
my $blue  = { r => 0,   g => 0,   b => 255 };
my $green = { r => 0,   g => 255, b => 0   };

# 1. Initialize Framebuffer
my @framebuffer;
for my $y (0 .. $height - 1) {
    for my $x (0 .. $width - 1) {
        $framebuffer[$y][$x] = { r => 0, g => 0, b => 0 };
    }
}

# 2. Pixel and Line Functions
sub set_pixel {
	my ($fb, $x, $y, $colour) = @_;
    return if $x < 0 || $x >= $width || $y < 0 || $y >= $height;
    $fb->[int($y)][int($x)] = $colour;
}

sub Line {
    my ($fb, $x1, $y1, $x2, $y2, $colour) = @_;
    my $dx = $x2 - $x1;
    my $dy = $y2 - $y1;
    my $steps = abs($dx) > abs($dy) ? abs($dx) : abs($dy);
    $steps = 1 if $steps == 0;
    
    for (my $i = 0; $i <= $steps; $i++) {
        my $t = $i / $steps;
        set_pixel($fb, round($x1 + $dx * $t), round($y1 + $dy * $t), $colour);
    }
}

# 3. Triangle Filling Logic
sub Triangle {
    my ($fb, $ax, $ay, $bx, $by, $cx, $cy, $colour) = @_;

    # Sort vertices by Y-coordinate
    my @pts = sort { $a->[1] <=> $b->[1] } ( [$ax, $ay], [$bx, $by], [$cx, $cy] );
    my ($v1x, $v1y) = @{$pts[0]};
    my ($v2x, $v2y) = @{$pts[1]};
    my ($v3x, $v3y) = @{$pts[2]};

    if ($v2y == $v3y) {
        fillFlatBottomTriangle($fb, $v1x, $v1y, $v2x, $v2y, $v3x, $v3y, $colour);
    } elsif ($v1y == $v2y) {
        fillFlatTopTriangle($fb, $v1x, $v1y, $v2x, $v2y, $v3x, $v3y, $colour);
    } else {
        my $v4y = $v2y;
        my $v4x = $v1x + (($v2y - $v1y) / ($v3y - $v1y)) * ($v3x - $v1x);
        fillFlatBottomTriangle($fb, $v1x, $v1y, $v2x, $v2y, $v4x, $v4y, $colour);
        fillFlatTopTriangle($fb, $v2x, $v2y, $v4x, $v4y, $v3x, $v3y, $colour);
    }
}

sub fillFlatBottomTriangle {
    my ($fb, $v1x, $v1y, $v2x, $v2y, $v3x, $v3y, $colour) = @_;
    my $invSlope1 = ($v2x - $v1x) / ($v2y - $v1y);
    my $invSlope2 = ($v3x - $v1x) / ($v3y - $v1y);
    my ($curX1, $curX2) = ($v1x, $v1x);

    for (my $y = $v1y; $y <= $v2y; $y++) {
        Line($fb, $curX1, $y, $curX2, $y, $colour);
        $curX1 += $invSlope1;
        $curX2 += $invSlope2;
    }
}

sub fillFlatTopTriangle {
    my ($fb, $v1x, $v1y, $v2x, $v2y, $v3x, $v3y, $colour) = @_;
    my $invSlope1 = ($v3x - $v1x) / ($v3y - $v1y);
    my $invSlope2 = ($v3x - $v2x) / ($v3y - $v2y);
    my ($curX1, $curX2) = ($v1x, $v2x);

    for (my $y = $v1y; $y <= $v3y; $y++) {
        Line($fb, $curX1, $y, $curX2, $y, $colour);
        $curX1 += $invSlope1;
        $curX2 += $invSlope2;
    }
}

Triangle(\@framebuffer, 70, 30, 120, 370, 620, 530, $red);
#Triangle(\@framebuffer, 80, 40, 130, 380, 630, 540, $blue);
Triangle(\@framebuffer, 30, 70, 370, 120, 530, 620, $blue);

# 5. Write to File
open(my $fh, '>', "framebuffer.ppm") or die $!;
print $fh "P3\n$width $height\n255\n";
for my $y (0 .. $height - 1) {
    for my $x (0 .. $width - 1) {
        my $p = $framebuffer[$y][$x];
        print $fh "$p->{r} $p->{g} $p->{b} ";
    }
    print $fh "\n";
}
close($fh);
print "Output saved to framebuffer.ppm";
