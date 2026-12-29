#
# This file is processed by automake (produces file Makefile.in)
# Cofiguration file for emis_2018
#
bin_PROGRAMS = ASpatial.exe
bin_PROGRAMS += Aanual.exe
bin_PROGRAMS += carr.exe vial.exe agrega.exe
bin_PROGRAMS += Atemporal.exe
bin_PROGRAMS += MSpatial.exe
bin_PROGRAMS += Mannual.exe
bin_PROGRAMS += Mtemporal.exe
bin_PROGRAMS += Puntual.exe
bin_PROGRAMS += Panual.exe
bin_PROGRAMS += spa.exe spm.exe spp.exe
bin_PROGRAMS += spm25a.exe spm25m.exe spm25p.exe
bin_PROGRAMS += emiss.exe

# Compiler flags
  FC =$(NC_FC)
  AM_FCFLAGS = $(NC_INC)
  AM_FCFLAGS += $(NC_LIB)

if WITH_GFOR
  AM_FCFLAGS +=-DPGI
endif
  
# Parallel version
if WITH_OMPI
  AM_FCFLAGS += $(OPENMP_FCFLAGS)
endif

# Additional files to be cleaned with 'make clean'
CLEANFILES = *.o *.mod *~

# Los programas con FCFLAGS propios recompilan los modulos comunes y
# escriben los mismos .mod; se evita la compilacion en paralelo en este directorio.
.NOTPARALLEL:

# Area emissions spatial distribution and temporal
ASpatial_exe_SOURCES = master_mod.F90 area_espacial.F90
Atemporal_exe_SOURCES = master_mod.F90 atemporal.F90
# Mobile  spatial allocation
carr_exe_SOURCES = master_mod.F90 mobile_mod.F90 suma_carretera.F90
vial_exe_SOURCES = master_mod.F90 mobile_mod.F90 suma_vialidades.F90
agrega_exe_SOURCES    = master_mod.F90 mobile_mod.F90 agrega.F90
#
MSpatial_exe_SOURCES  = sort_uniq.F90 movil_spatial.F90
Mtemporal_exe_SOURCES = check.F90 master_mod.F90 movil_temp.F90
# Point emissions temporal
Puntual_exe_SOURCES   = master_mod.F90 t_puntal.F90
# Gas Chemical speciation (un solo fuente, agg.F90; ISOURCE 1 area, 2 moviles, 3 puntuales)
spa_exe_SOURCES = sort_uniq.F90 agg_mod.F90 master_mod.F90 agg.F90
spm_exe_SOURCES = sort_uniq.F90 agg_mod.F90 master_mod.F90 agg.F90
spp_exe_SOURCES = sort_uniq.F90 agg_mod.F90 master_mod.F90 agg.F90
spa_exe_FCFLAGS = $(AM_FCFLAGS) -DISOURCE=1
spm_exe_FCFLAGS = $(AM_FCFLAGS) -DISOURCE=2
spp_exe_FCFLAGS = $(AM_FCFLAGS) -DISOURCE=3
# Particle speciation (un solo fuente, pm25_speci.F90)
spm25a_exe_SOURCES = sort_uniq.F90 e_pm25_mod.F90 master_mod.F90 pm25_speci.F90
spm25m_exe_SOURCES = sort_uniq.F90 e_pm25_mod.F90 master_mod.F90 pm25_speci.F90
spm25p_exe_SOURCES = sort_uniq.F90 e_pm25_mod.F90 master_mod.F90 pm25_speci.F90
spm25a_exe_FCFLAGS = $(AM_FCFLAGS) -DISOURCE=1
spm25m_exe_FCFLAGS = $(AM_FCFLAGS) -DISOURCE=2
spm25p_exe_FCFLAGS = $(AM_FCFLAGS) -DISOURCE=3
# Storage
emiss_exe_SOURCES = check.F90 master_mod.F90 g_emis2.F90

# Annual Emissions in netcdf files
Aanual_exe_SOURCES = check.F90 master_mod.F90 areaanual.F90
Panual_exe_SOURCES  = check.F90 master_mod.F90 f_anual.F90
Mannual_exe_SOURCES = check.F90 master_mod.F90 movil_anual.F90
