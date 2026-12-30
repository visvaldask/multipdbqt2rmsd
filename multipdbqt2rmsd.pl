#!/usr/bin/perl -w
#
# based on smina_mergeflexrigid_score_v2_retain.pl
use strict;
use warnings;
use Getopt::Std;

#die "Usage: $0 -r receptor.pdbqt -l dockedlig.pdbqt\n" if (@ARGV==0);
die "Usage: $0 -l docked.pdbqt -r xray.mol2\n" if (@ARGV==0);


my %options=();
getopts("r:l:",\%options);
my $reff=$options{r};
my $ligf=$options{l};
#(my $root = $flexf) =~ s/\..*$//; #remove extension
(my $root = $ligf) =~ s/(.+)\.[^.]+$/$1/; #remove extension
my $outfile="$root" . ".rmsd";
die "no such file $reff" unless (-e $reff);
die "no such file $ligf" unless (-e $ligf);

print "$reff $ligf root $root\n";

open(LIGF,"<$ligf") or die "Error while opening $ligf $!\n";
open(OUTF,">$outfile") or die "Error while opening $outfile $!\n";
my $modl=-1;
my $doprint=0;
while(<LIGF>){
	#if(/^MODEL/ .. /^ENDMDL/){
	if(/^MODEL/){
		chomp; my @tmp=split;
		$modl=$tmp[1];
		open(LIG1F,">${root}_$modl.pdbqt") or die "Error while opening ${root}_$modl.pdbqt $!\n";
	}
	if(/^MODEL/ or /^ENDMDL/){
		$doprint=0;
	}else{
		$doprint=1;
	}
	if($doprint){
		print LIG1F "$_";
	}
	if(/^ENDMDL/){
		close(LIG1F);
        system("obabel ${root}_$modl.pdbqt -h -omol2 -O ${root}_$modl.mol2");
        #system("DockRMSD frag.mol2 2YI7_resorcinol.mol2");
        my $rmsd="NA";
        open(RMSOUT,"DockRMSD ${root}_$modl.mol2 $reff -s|");
        while(<RMSOUT>){
            chomp; my @tmp=split;
           $rmsd=$tmp[0];
          print "output from DockRMSD: $_\n";
        }
        close(RMSOUT);
        print "${root}_$modl.mol2 RMSD: $rmsd\n";
        #unlink("tmp111"); 
        print OUTF "${root}_$modl.mol2\tRMSD:\t$rmsd\n";
        unlink("${root}_$modl.pdbqt"); 
        unlink("${root}_$modl.mol2"); 
    }
}
close(OUTF);
close(LIGF);
