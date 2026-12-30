# multipdbqt2rmsd
Calculate RMSDs between the X-ray mol2 file and the pdbqt file containing multiple poses (such as the output from autodock and its multiple clones)
Requirements: obabel and DockRMSD executable (https://zhanggroup.org/DockRMSD/) must be in the path.

Usage: multipdbqt2rmsd.pl -l docked.pdbqt -r xray.mol2

where xray.mol2 is the reference file in mol2 format. The pdbqt pose conversion to mol2 will rely on openbabel, which occasionally
give problems, such as when openbabel decides to draw additional bond due to the proximity of atoms (this can happen if the ligand has intramolecular clashes). 
