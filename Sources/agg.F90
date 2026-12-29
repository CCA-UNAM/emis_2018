!>  @brief does VOC speciation and aggregation for AREA, MOBILE or POINT emissions.
!>
!>  splits VOC in chemical species and agregates those chemical species  into classes
!>  for a specific mechanism selected in namelist_emis.nml
!>
!>  Replaces agg_a.F90, agg_m.F90 and agg_p.F90. The source type is set at
!>  compile time with -DISOURCE=1 (area, spa.exe), 2 (mobile, spm.exe) or 3 (point, spp.exe).
!>   @author  Jose Agustin Garcia Reynoso
!>   @date  12/29/2026
!>   @version  3.2
!>   @copyright Universidad Nacional Autonoma de Mexico 2026
#ifndef ISOURCE
#error "Defina ISOURCE: -DISOURCE=1 (area), 2 (moviles) o 3 (puntuales)"
#endif
program voc_speciation
   use voc_split
   use master
   integer, parameter :: isource = ISOURCE ! 1 area 2 mobile 3 point

    call lee_namelist

    call lee_voc(isource)

    call voc_agregation(isource)

    call guarda_voc(isource)

end program voc_speciation
