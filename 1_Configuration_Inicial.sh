#!/usr/bin/bash

##REVISIÓN DE REGLAS
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
##Sección 1.1.1.x Sistemas de archivos no usados
function Sistema_Archivos() {
CHECK_REGLA=$(modprobe -n -v $1 | grep -E '($1|install)')
if [[ "$CHECK_REGLA" == *"install /bin/true"* ]]; then
	echo "1.1.1.$2,Deshabilitar $1,Configurado,$CHECK_REGLA"
else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "1.1.1.$2,Deshabilitar $1,No configurado,NO-OUTPUT"
	else
		echo "1.1.1.$2,Deshabilitar $1,No configurado,$CHECK_REGLA"
	fi
fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
#Sección 1.1.x Configuración de particion /tmp
function particiones(){
CHECK_REGLA=$(findmnt -n /$1)
if [[ "$CHECK_REGLA" == "/$1"* ]]; then
	echo "1.1.$2,Configurar partición /$1,Configurado,$CHECK_REGLA"
else
	echo "1.1.$2,Configurar partición /$1,No Configurado,$CHECK_REGLA"
fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
#Sección 1.1.x Validar que las opciones de una partición estén configuradas
function conf_particiones(){
#Revisar si están mandando una partición de red o Network File System NFS
if [[ "$1" == "nfs" ]]; then
	CHECK_REGLA=$(more /etc/fstab | grep -E "$1.*$2")
else
	CHECK_REGLA=$(findmnt -n /$1 | grep -E "\b$2\b")
fi


if [[ "$CHECK_REGLA" == "/$1"*"$2"* ]]; then
	echo "1.1.$3,Configurar $2 en /$1,Configurado,$CHECK_REGLA"
else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "1.1.$3,Configurar $2 en /$1,No Configurado,NO-OUTPUT"
	else
		echo "1.1.$3,Configurar $2 en /$1,No Configurado,$CHECK_REGLA"
	fi

fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
#Sección 1.1.X Validar que las opciones de una partición removible estén configuradas
function conf_particion_removible(){
for rmpo in $(lsblk -o RM,MOUNTPOINT | awk -F " " '/1/ {print $2}'); do
	REGLA=$(findmnt -n "$rmpo" | grep -Ev "\b$1\b")
	CHECK_REGLA="$CHECK_REGLA $REGLA"
done
if [[ "$CHECK_REGLA" == "" ]]; then
	echo "1.1.$2,Configurar $1 en /$rmpo,Configurado,NO-OUTPUT"
else
	echo "1.1.$2,Configurar $1 en /$rmpo,No Configurado,$CHECK_REGLA"
fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
#Asegurarse que los directorios públicos tengan sticky bit configurado
function sticky_bit(){
CHECK_REGLA=$(df --local -P 2> /dev/null | awk '{if (NR!=1) print $6}' | xargs -I '{}' find '{}' -xdev -type d \( -perm -0002 -a ! -perm -1000 \) 2>/dev/null)
if [[ $CHECK_REGLA == "" ]]; then
	echo "1.1.$1,Configurar Sticky Bit en direcotrios Públicos,Configurado,NO-OUTPUT"
else
	echo "1.1.$1,Configurar Sticky Bit en direcotrios Públicos,No Configurado,$CHECK_REGLA"
fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function grupos_propietarios(){
 CHECK_REGLA=$(find / -xdev -perm -002 -type d -fstype xfs -exec ls -lLd {} \;)

regla="([ldrwxt.\-]{11}\s+[0-9]+\s[^\s]+\s)($1)([^\n]|\w$)+(\n|\w$)"

if [[ $CHECK_REGLA =~ $regla ]]; then
 echo "$2,Todos los directorios publicos son propiedad de $1,Configurado,$CHECK_REGLA"
else
 echo "$2,Todos los directorios publicos son propiedad de $1,No Configurado,$CHECK_REGLA"
fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_servicio_grep(){
 CHECK_REGLA=$(systemctl show $1 | grep -i $2)
 if [[ $CHECK_REGLA == "" ]]; then
	echo "$3,Deshabilitar Automounting,Configurado,NO-OUTPUT"
 else
	echo "$3,Deshabilitar Automounting,No Configurado,$CHECK_REGLA"
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function check_lsmod(){
 CHECK_REGLA=$(lsmod | grep $1)
 if [[ $CHECK_REGLA == "" ]]; then
	echo "$2,Deshabilitar Almacenamiento USB,Configurado,NO-OUTPUT"
 else
	echo "$2,Deshabilitar Almacenamiento USB,No Configurado,$CHECK_REGLA"
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_gpg_keys(){
 CHECK_REGLA=$(rpm -q gpg-pubkey --qf '%{name}-%{version}-%{release} --> %{summary}\n')
 if [[ $CHECK_REGLA == "" ]]; then
	echo "$1,GPG Keys,No Configurado,NO-OUTPUT"
 else
	res=$(sed "s/,//g" <<< "$CHECK_REGLA")
	echo "$1,GPG Keys,Revisar,$res"
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_repos(){
 CHECK_REGLA=$(yum repolist)
 if [[ $CHECK_REGLA == "" ]]; then
	echo "$1,Repositorios,No Configurado,NO-OUTPUT"
 else
	res=$(sed "s/,//g" <<< "$CHECK_REGLA")
	echo "$1,Repositorios,Revisar,$res"
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_yum_conf(){
 CHECK_REGLA=$(grep ^\s*$1 /etc/yum.conf)
 if [[ $CHECK_REGLA == "$1=1" ]]; then
	echo "$2,Configuración de yum $1,Configurado,$CHECK_REGLA"
 else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "$2,Configuración de yum $1,No Configurado,NO-OUTPUT"
	else
		echo "$2,Configuración de yum $1,No Configurado,$CHECK_REGLA"
	fi
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_suscripcion(){
 CHECK_REGLA=$(subscription-manager identity)
 regex="[\w+-]+\w"
 if [[ $CHECK_REGLA =~ $regex ]]; then
	echo "$1,Estatus de Suscripción de RHEL,Configurado,$CHECK_REGLA"
 else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "$1,Estatus de Suscripción de RHEL,No Configurado,NO-OUTPUT"
	else
		echo "$1,Estatus de Suscripción de RHEL,No Configurado,$CHECK_REGLA"
	fi
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function servicio_deshabilitado(){
 CHECK_REGLA=$(systemctl is-enabled $1 2> /dev/null)
 regex="enabled"
 if [[ $CHECK_REGLA =~ $regex ]]; then
	echo "$2,Servicio de $1 Deshabilitado,No Configurado,$CHECK_REGLA"
 else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "$2,Servicio de $1 Deshabilitado,No Configurado,NO-OUTPUT"
	else
		echo "$2,Servicio de $1 Deshabilitado,Configurado,$CHECK_REGLA"
	fi
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revision_firmas_paquetes(){
 CHECK_REGLA=$(grep localpkg_gpgcheck /etc/yum.conf)
 if [[ $CHECK_REGLA =~ $regex ]]; then
	echo "$2,Servicio de $1 Deshabilitado,No Configurado,$CHECK_REGLA"
 else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "$2,Servicio de $1 Deshabilitado,No Configurado,NO-OUTPUT"
	else
		echo "$2,Servicio de $1 Deshabilitado,Configurado,$CHECK_REGLA"
	fi
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_version(){
 CHECK_REGLA=$(cat /etc/redhat-release)
 regex="release (7\.9|[8-9]\.[0-9]{1,2}|[1-7][0-9]\.[0-9]{1,2}) "
 if [[ $CHECK_REGLA =~ $regex ]]; then
	echo "$1,Versión del SO en soporte,Configurado,$CHECK_REGLA"
 else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "$1,No se encontró información del SO,No Configurado,NO-OUTPUT"
	else
		echo "$1,Versión del SO fuera de su ciclo de vida,No Configurado,$CHECK_REGLA"
	fi
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_paquete_instalado(){
  CHECK_REGLA=$(rpm -q $1)
  regex="$1-([0-9]|\.|\-|_|x)+[a-z]{2,3}([0-9]|\.|\-|_|x)+"
  if [[ $CHECK_REGLA =~ $regex ]]; then
    echo "$2,$1 está instalado,Configurado,$CHECK_REGLA"
  else
    if [[ $CHECK_REGLA == "" ]]; then
      echo "$2,$1 No está instalado,No Configurado,NO-OUTPUT"
    else
      echo "$2,$1 No está instalado,No Configurado,$CHECK_REGLA"
    fi
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_paquete_no_instalado(){
  CHECK_REGLA=$(rpm -q $1)
  regex="(el paquete |package )$1( no está instalado| is not installed)"
  if [[ $CHECK_REGLA =~ $regex ]]; then
    echo "$2,$1 NO está instalado,Configurado,$CHECK_REGLA"
  else
    if [[ $CHECK_REGLA == "" ]]; then
      echo "$2,$1 está instalado,No Configurado,NO-OUTPUT"
    else
      echo "$2,$1 está instalado,No Configurado,$CHECK_REGLA"
    fi
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_proceso_crontab(){
 CHECK_REGLA=$(sudo grep -Ers '^([^#]+\s+)?(\/usr\/s?bin\/|^\s*)aide(\.wrapper)?\s(--?\S+\s)*(--(check|update)|\$AIDEARGS)\b' /etc/cron.* /etc/crontab /var/spool/cron)
 regex="$1"
 if [[ $CHECK_REGLA =~ $regex ]]; then
	echo "$2,$3 está programado para ejecutarse,Configurado,$CHECK_REGLA"
 else
	if [[ $CHECK_REGLA == "" ]]; then
		echo "$2,$3 no está programado para ejecutarse,No Configurado,NO-OUTPUT"
	else
		echo "$2,$3 no está programado para ejecutarse,No Configurado,$CHECK_REGLA"
	fi
 fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function aide_params(){
 CHECK_REGLA=$(sudo cat /etc/aide.conf | grep -E "(\/s?bin\/ *)(\w)*$")
 regex="(\/s?bin\/?\s*)(\w*)"
 iters=1
 matches=0
 matchTemp=""
 while [[ $iters -le 2 ]]; do
	if [[ $CHECK_REGLA =~ $regex ]]; then
		regla="${BASH_REMATCH[2]}"
		CHECK_REGLA_PT_2=$(sudo cat /etc/aide.conf | grep -E "^${BASH_REMATCH[2]}")
		matchTemp="$matchTemp$CHECK_REGLA_PT_2 "
		REGLAS_ACL=$(echo $CHECK_REGLA_PT_2 | grep -o "$2")
		if [[ $REGLAS_ACL =~ "$2" ]]; then
			matches=$(( $matches+1 ))
		fi
		# Quitar la parte de la regla que ya hizo Match
		CHECK_REGLA=${CHECK_REGLA#${BASH_REMATCH}}
	fi
	iters=$(( $iters+1 ))
 done
 if [[ $matches -eq 2 ]]; then
	echo $1,"Aide verifica las $2","Configurado",$matchTemp
 else
	echo $1,"Aide no verifica las $2","No Configurado",$matchTemp
 fi
}

##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function pass_bootloader(){ 
	tst1=""
	tst2=""
	output="" 
	grubfile=$(find /boot -type f \( -name 'grubenv' -o -name 'grub.conf' -o -name 'grub.cfg' \) -exec grep -El '^\s*(kernelopts=|linux|kernel)' {} \;)
	grubdir=$(dirname "$grubfile")
	userfile="$grubdir/user.cfg" 
 
	if [ -f "$userfile" ]; then 
		grep -Pq '^\h*GRUB2_PASSWORD\h*=\h*.+$' "$userfile" && output="bootloader password set in \"$userfile\"" 
	fi
	if [ -z "$output" ]; then 
		grep -Piq '^\h*set\h+superusers\h*=\h*"?[^"\n\r]+"?(\h+.*)?$' "$grubfile" && tst1=pass 
		grep -Piq '^\h*password(_pbkdf2)?\h+\H+\h+.+$' "$grubfile" && tst2=pass 
		[ "$tst1" = pass ] && [ "$tst2" = pass ] && output="bootloader password set in \"$grubfile\"" 
	fi
	if [[ $output =~ "bootloader password set in" ]]; then
		echo -e "$1,Contraseña Bootloader,Configurado,$output"
	else
		if [[ $output == "" ]]; then
			echo -e "$1,Contraseña Bootloader,No Configurado,NO-OUTPUT"
		else
			echo -e "$1,Contraseña Bootloader,No Configurado,$output"
		fi
	fi
	#[ -n "$output" ] && echo -e "$1,Contraseña Bootloader,Configurado,$output"
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function revisar_permisos_bootloader(){
	tst1=""
	tst2=""
	tst3=""
	tst4=""
	tst5=""
	tst6=""
	output=""
	output2=""
	output3=""
	output4=""
	output5=""
	output6="" 
	grubfile=$(find /boot -type f \( -name 'grubenv' -o -name 'grub.conf' -o -name 'grub.cfg' \) -exec grep -Pl '^\h*(kernelopts=|linux|kernel)' {} \;) 
	grubdir=$(dirname "$grubfile") 
	stat -c "%a" "$grubfile" | grep -Pq '^\h*[0-7]00$' && tst1=pass 
	output="Permissions on \"$grubfile\" are \"$(stat -c "%a" "$grubfile")\"" 
	stat -c "%u:%g" "$grubfile" | grep -Pq '^\h*0:0$' && tst2=pass 
	output2="\"$grubfile\" is owned by \"$(stat -c "%U" "$grubfile")\" and belongs to group \"$(stat -c "%G" "$grubfile")\"" 
	if [ -f "$grubdir/user.cfg" ]; then
		stat -c "%a" "$grubdir/user.cfg" | grep -Pq '^\h*[0-7]00$' && tst3=pass 
		output3="Permissions on \"$grubdir/user.cfg\" are \"$(stat -c "%a" "$grubdir/user.cfg")\"" 
		stat -c "%u:%g" "$grubdir/user.cfg" | grep -Pq '^\h*0:0$' && tst4=pass
		output4="\"$grubdir/user.cfg\" is owned by \"$(stat -c "%U" "$grubdir/user.cfg")\" and belongs to group \"$(stat -c "%G" "$grubdir/user.cfg")\""
	else
		tst3=pass;tst4=pass
	fi 
	if [ -f "$grubdir/grub.cfg" ]; then 
		stat -c "%a" "$grubdir/grub.cfg" | grep -Pq '^\h*[0-7]00$' && tst5=pass 
		output5="Permissions on \"$grubdir/grub.cfg\" are \"$(stat -c "%a" "$grubdir/grub.cfg")\"" 
		stat -c "%u:%g" "$grubdir/grub.cfg" | grep -Pq '^\h*0:0$' && tst6=pass
		output6="\"$grubdir/grub.cfg\" is owned by \"$(stat -c "%U" "$grubdir/grub.cfg")\" and belongs to group \"$(stat -c "%G" "$grubdir/grub.cfg")\""
	else
		tst5=pass;tst6=pass 
	fi
	OUT=$([ -n "$output" ] && echo "$output";[ -n "$output2" ] && echo "$output2";[ -n "$output3" ] && echo "$output3"
	[ -n "$output4" ] && echo "$output4";[ -n "$output5" ] && echo "$output5";[ -n "$output6" ] && echo "$output6")
	if [ "$tst1" = "pass" ] && [ "$tst2" = "pass" ] && [ "$tst3" = "pass" ] && [ "$tst4" = "pass" ] && [ "$tst5" = "pass" ] && [ "$tst6" = "pass" ]; then 
		echo "$1,Permisos de Config Bootloader,Configurado,$OUT"
	else 
		echo "$1,Permisos de Config Bootloader,No Configurado,$OUT: " 
	fi 
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function login_rescue_mode(){
	CHECK_REGLA1=$(grep -o /sbin/sulogin /usr/lib/systemd/system/rescue.service)
	CHECK_REGLA2=$(grep -o /sbin/sulogin /usr/lib/systemd/system/emergency.service)

	if [[ $CHECK_REGLA1 == "/sbin/sulogin" && $CHECK_REGLA2 == "/sbin/sulogin" ]]; then
		echo "$1,Modo de Rescate requiere Usuario,Configurado,$CHECK_REGLA1 | $CHECK_REGLA2"
	else
	    if [[ $CHECK_REGLA1 == "" ]]; then
	        echo "$1,Modo de Rescate requiere Usuario,No Configurado,NO-OUTPUT | $CHECK_REGLA2"
	    else
	        if [[ $CHECK_REGLA2 == "" ]]; then
		    echo "$1,Modo de Rescate requiere Usuario,No Configurado,$CHECK_REGLA1 | NO-OUTPUT"
		else
		    if [[ $CHECK_REGLA1 == "" && $CHECK_REGLA2 == "" ]]; then
		    	echo "$1,Modo de Rescate requiere Usuario,No Configurado,No-Output"
		    else
			echo "$1,Modo de Rescate requiere Usuario,No Configurado,$CHECK_REGLA1 | $CHECK_REGLA2"
		    fi
		fi
	    fi
		
	fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function boot_loader_medios_removibles(){
	BUSCA_ARCH=$(find / -name grub.cfg 2>/dev/null) 
	MENU_ENTRY=$(grep -c menuentry /boot/grub2/grub.cfg)
	CHECK_REGLA=$(grep 'set root' $BUSCA_ARCH)
	regex="set root='hd0,$MENU_ENTRY'"

	if [[ $CHECK_REGLA =~ $regex ]]; then
		echo "$1,Asegurar que Bootloader no permita medios removibles,Configurado,$CHECK_REGLA"
	else
		if [[ $CHECK_REGLA == "" ]]; then
			echo "$1,Asegurar que Bootloader no permita medios removibles,No Configurado,NO-OUTPUT"
		else
			echo "$1,Asegurar que Bootloader no permita medios removibles,No Configurado,$CHECK_REGLA"
		fi
	fi
}

##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##

function grep_iw_regex(){
  CHECK_REGLA=$(grep -iw "$1" $2 2>/dev/null)
  if [[ !$(test -f $2) ]]; then
	echo "$4,Nombre único para cuenta de superusuario GRUB,Revisar,Archivo $2 No existe"
  else
    if [[ $CHECK_REGLA =~ $3 ]]; then
      echo "$4,Nombre único para cuenta de superusuario GRUB,Configurado,$CHECK_REGLA"
    else
      if [[ $CHECK_REGLA == "" ]]; then
        echo "$4,Nombre único para cuenta de superusuario GRUB,No Configurado,NO-OUTPUT"
      else
        echo "$4,Nombre único para cuenta de superusuario GRUB,No Configurado,$CHECK_REGLA"
      fi
    fi
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##

function coredumps_restringidos(){
  servicio=$(systemctl is-enabled coredump.service 2>/dev/null)
  if [[ $servicio == "" ]]; then
	echo "$1,Asegurar que los CoreDumps estén Restringidos,Configurado,No existe el sericio coredump"
  else
    REGLA_1=$(grep -E "^\s*\*\s+hard\s+core" /etc/security/limits.conf /etc/security/limits.d/*)
    REGLA_2=$(sysctl fs.suid_dumpable)
    REGLA_3=$(grep "fs\.suid_dumpable" /etc/sysctl.conf /etc/sysctl.d/*)
    regex_1="\* hard core [0-9]"
    if [[ $REGLA_1 =~ $regex_1 && $REGLA_2 == "fs.suid_dumpable = 0" && $REGLA_3 == "fs.suid_dumpable = 0" ]]; then
      echo "$1,Asegurar que los CoreDumps estén Restringidos,Configurado,out1:$REGLA_1 || out2:$REGLA_2 || out3:$REGLA_3 || out4:$servicio"
    else
      echo "$1,Asegurar que los CoreDumps estén Restringidos,No Configurado,out1:$REGLA_1 || out2:$REGLA_2 || out3:$REGLA_3 || out4:$servicio,"
    fi
  fi
}

##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function proteccion_xd_nx(){
  CHECK_REGLA=$(journalctl | grep 'protection: active')
  if [[ $CHECK_REGLA != "" ]]; then
    echo "$1,Protección XD/NX,Configurado,$CHECK_REGLA"
  else
    echo "$1,Protección XD/NX,No Configurado,NO-OUTPUT"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function aslr_habilitado(){
  CHECK_REGLA_1=$(sysctl kernel.randomize_va_space)
  CHECK_REGLA_2=$(grep "kernel\.randomize_va_space" /etc/sysctl.conf /etc/sysctl.d/*)

  if [[ $CHECK_REGLA_1 == "kernel.randomize_va_space = 2" && $CHECK_REGLA_2 == "kernel.randomize_va_space = 2" ]]; then
    echo "$1,Habilitacion ASLR,Configurado,out1:$CHECK_REGLA_1 || out2:$CHECK_REGLA_2"
  else
    echo "$1,Habilitacion ASLR,No Configurado,out1:$CHECK_REGLA_1 || out2:$CHECK_REGLA_2"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function grep_con_regex(){
  CHECK_REGLA=$(grep $1 $2)
  regex="\* hard maxlogins [0-9]+"
  if [[ $CHECK_REGLA =~ $regex ]]; then
    echo "$4,$3,Configurado,${BASH_REMATCH}"
  else
    if [[ $CHECK_REGLA == "" ]]; then
      echo "$4,$3,No Configurado,$CHECK_REGLA"
    else
      echo "$4,$3,No Configurado,$CHECK_REGLA"
    fi
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function systemctl_dead_service(){
  CHECK_REGLA=$(systemctl status $1)
  regex="Active: inactive \(dead\)"
  if [[ $CHECK_REGLA =~ $regex ]]; then
    echo "$3,$2,Configurado,${BASH_REMATCH}"
  else
    if [[ $CHECK_REGLA == "" ]]; then
      echo "$3,$2,No Configurado,$CHECK_REGLA"
    else
      echo "$3,$2,No Configurado,$CHECK_REGLA"
    fi
  fi
}

##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function dns_cliente_configurado(){
  validar_conf=$(grep hosts /etc/nsswitch.conf)
  regex="[^#](hosts:\s+.*dns.*)"
  if [[ $validar_conf =~ $regex ]]; then
    CHECK_REGLA=$(grep -E "^nameserver" /etc/resolv.conf)
    if [[ $CHECK_REGLA == "" ]]; then
      echo "$1,Validar Config. de Cliente DNS,No Configurado,$CHECK_REGLA"
    else
      echo "$1,Validar Config. de Cliente DNS,Configurado,$CHECK_REGLA"
    fi
  else
    [[ $validar_conf == "" ]] && validar_conf="NO-OUTPUT"
    echo "$1,Validar Config. de Cliente DNS,No Configurado,$validar_conf"
  fi

}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function criptografia_nist_fips(){
  paq=$(yum list installed dracut-fips | grep -o dracut-fips)
  if [[ $paq != "" ]]; then
    kernel_cmd=$(grep fips /boot/grub2/grub.cfg)
    if [[ $kernel_cmd != "" ]]; then
      CHECK_REGLA=$(cat /proc/sys/crypto/fips_enabled)
      if [[ $CHECK_REGLA == 1 ]]; then
        echo "$1,Validaacioń de Criptografía FIPS para NIST,Configurado,out1:$paq || out2:$kernel_cmd || out3:$CHECK_REGLA"
      else
        echo "$1,Validaacioń de Criptografía FIPS para NIST,No Configurado,out1:$paq || out2:$kernel_cmd || out3:$CHECK_REGLA"
      fi
    else
      echo "$1,Validaacioń de Criptografía FIPS para NIST,No Configurado,El cli del Kernel no está en modo FIPS"
    fi
  else
    echo "$1,Validaacioń de Criptografía FIPS para NIST,No Configurado,Paquete dracut-fips no instalado"
  fi
}

##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function selinux_no_deshab_en_bootloader(){
  CHECK_REGLA=$(grep -P -- '^\h*(kernelopts=|linux|kernel)' $(find /boot -type f \( -name 'grubenv' -o -name 'grub.conf' -o -name 'grub.cfg' \) -exec grep -Pl -- '^\h*(kernelopts=|linux|kernel)' {} \;) | grep -E -- '(selinux=0|enforcing=0)')
  if [[ $CHECK_REGLA == "" ]]; then
    echo "$1,Selinux no Deshabilitado en Bootloader,Configurado,NO-OUTPUT"
  else
    echo "$1,Selinux no Deshabilitado en Bootloader,No Configurado,$CHECK_REGLA"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##

function politica_selinux(){
  selinuxtype=$(grep -E "^SELINUXTYPE=targeted|^SELINUXTYPE=mls" /etc/selinux/config)
  regex1="(SELINUXTYPE=)(.*)(\s)"
  if [[ $selinuxtype =~ $regex1 ]]; then
    CHECK_REGLA=$(sestatus | grep -E "Loaded policy name: *${BASH_REMATCH[2]}")
    if [[ $CHECK_REGLA != "" ]]; then
      echo "$1,Configuracion de Política SELINUX,Configurado,out1:$selinuxtype || out2:$CHECK_REGLA"
    else
      echo "$1,Configuracion de Política SELINUX,No Configurado,out1:$selinuxtype || out2:$CHECK_REGLA"
    fi
  else
    echo "$1,Configuracion de Política SELINUX,No Configurado,out1:$selinuxtype || out2:$CHECK_REGLA"
  fi
}

##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function modo_selinux(){
  modo_actual=$(getenforce)
  if [[ $modo_actual == "Enforcing" || $modo_actual == "Permissive" ]]; then
    CHECK_REGLA=$(grep -Ei '^\s*SELINUX=(enforcing|permissive)' /etc/selinux/config)
    if [[ $CHECK_REGLA != "" ]]; then
      echo "$1,Modo de ejecución de Selinux,Configurado,MODO ACTUAL:$modo_actual || MODO CONFIGURADO: $CHECK_REGLA"
    else
      echo "$1,Modo de ejecución de Selinux,No Configurado,MODO ACTUAL:$modo_actual || MODO CONFIGURADO: $CHECK_REGLA"
    fi
  else
    echo "$1,Modo de ejecución de Selinux,No Configurado,Modo no configurado:$modo_actual"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function selinux_modo_enforcing(){
  modo_actual=$(getenforce)
  if [[ $modo_actual == "Enforcing" ]]; then
    CHECK_REGLA=$(grep -i SELINUX=enforcing /etc/selinux/config)
    if [[ $CHECK_REGLA != "" ]]; then
      echo "$1,Selinux en modo Enforcing,Configurado,MODO ACTUAL:$modo_actual || MODO CONFIGURADO: $CHECK_REGLA"
    else
      echo "$1,Selinux en modo Enforcing,No Configurado,MODO ACTUAL:$modo_actual || MODO CONFIGURADO: $CHECK_REGLA"
    fi
  else
    echo "$1,Selinux en modo Enforcing,No Configurado,Modo no configurado:$modo_actual"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function procesos_confinados(){
  CHECK_REGLA=$(ps -eZ | grep unconfined_service_t)
  if [[ $CHECK_REGLA = "" ]]; then
    echo "$1,Revisar que no haya Procesos Confinados,Configurado,NO-OUTPUT"
  else
    echo "$1,Revisar que no haya Procesos Confinados,No Configurado,$CHECK_REGLA"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function etiquetado_archivos_dev(){
  CHECK_REGLA1=$(find /dev -context *:device_t:* \( -type c -o -type b \) -printf "%p %Z\n")
  CHECK_REGLA2=$(find /dev -context *:unlabeled_t:* \( -type c -o -type b \) -printf "%p %Z\n")
  if [[ $CHECK_REGLA1 == "" && $CHECK_REGLA2 == "" ]]; then
    echo "$1,Etiquetado de Archivos device,Configurado,NO-OUTPUT"
  else
    echo "$1,Etiquetado de Archivos device,Revvisar,out1:$CHECK_REGLA1  || out2:$CHECK_REGLA2"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function info_conf_en_banners(){
  os_release=$(grep '^ID=' /etc/os-release | cut -d= -f2 | sed -e 's/"//g')
  CHECK_REGLA=$(grep -E -i -o "(\\\v|\\\r|\\\m|\\\s|$os_release)" /etc/$1)
  banner=$(cat /etc/$1)
  if [[ $CHECK_REGLA == "" ]]; then
    [[ $banner == "" ]] && banner="NO-OUTPUT"
    echo "$2,Banner de $1 no contiene Info Confidencial,Revisar,$banner"
  else
    echo "$2,Banner de $1 contiene Info Confidencial,No Configurado,Info Confidencial mostrada: $CHECK_REGLA"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function permisos_644(){
  CHECK_REGLA=$(stat $1 | grep -E "^[A|a]cces[s|o]: \(0644/[rw\-]{10}\)\s+((Uid|Gid):\s+\(\s+0/\s+root\)(\s+)?)+")
  permisos_actuales=$(stat $1 | grep -E "^[A|a]cces[s|o]:")
  if [[ $CHECK_REGLA != "" ]]; then
     echo "$2,Permisos 644, Uid root y Gid root en $1,Configurado,$CHECK_REGLA"
  else
    echo "$2,Permisos 644, Uid root y Gid root en $1,No Configurado,$permisos_actuales"
  fi
}
##--------------------------------------------------------------------------##
##--------------------------------------------------------------------------##
function banner_ssh(){
  CHECK_REGLA=$(grep -Ei "^Banner\s+([\w\/]+)" /etc/ssh/sshd_config)
  if [[ $CHECK_REGLA != "" ]]; then
    echo "$1,Banner de acceso remoto SSH,Revisar,$CHECK_REGLA"
  else
    echo "$1,Banner de acceso remoto SSH,No Configurado,No hay banner en /etc/sshd/sshd_config"
  fi
  
}
##--------------------------------------------------------------------------##
function banner_gnome(){
  REGLA1=$(find /etc/dconf/profile/ -type f -exec grep -E "(user-db:[\s\w]+)\s*"$'\n'"(system-db:[\s\w]+)\s*"$'\n'"(file-db:\/usr\/share\/[\s\w]+\/greeter-dconf-defaults)" {} \;)
  if [[ $REGLA1 == "" ]]; then
    echo "$4,Banner de inicio de sesión de gnome $3,No Configurado,Falta Configuració en /etc/dconf/profile/"
  else
    CHECK_REGLA=$(find $1 -type f -exec grep -E $2 {} \;)
    if [[ $CHECK_REGLA != "" ]]; then
        if [[ $4 == 1.8.5 ]]; then
          echo "$4,Banner de inicio de Sesion de gnome $3,Revisar,$CHECK_REGLA"
        else
          echo "$4,Banner de inicio de Sesion de gnome $3,Configurado,$CHECK_REGLA"
        fi
    else
      echo "$4,Banner de inicio de Sesion de gnome $3,No Configurado,NO-OUTPUT"
    fi
  fi
}
##--------------------------------------------------------------------------##
function grep_eis_no_output(){
  CHECK_REGLA=$(grep -Eis $1 $2)
  if [[ $CHECK_REGLA == "" ]]; then
    echo "$4,$3,Configurado,NO-OUTPUT"
  else
    echo "$4,$3,No Configurado,$CHECK_REGLA"
  fi
}
##--------------------------------------------------------------------------##
function grep_i_regex(){
  CHECK_REGLA=$(grep -iE $1 $2)
  if [[ $CHECK_REGLA != "" ]]; then
    echo "$4,$3,Configurado,$CHECK_REGLA"
  else
    echo "$4,$3,No Configurado,NO-OUTPUT"
  fi
}
##--------------------------------------------------------------------------##
function no_automount_en_grub(){
  CHECK_CONFIG=$(find "/etc/dconf/db/" -type f -exec grep -E "\[org\/gnome\/desktop\/media-handling\]\s*"$'\n'"automount=false\s*"$'\n'"automount-open=false\s*"$'\n'"autorun-never=true" {} \;)
  if [[ $CHECK_CONFIG == "" ]]; then
    echo "$1,No permitir automount en la GUI,No Configurado,NO-OUTPUT"
  else
    CHECK_REGLA=$(find "/etc/dconf/db/" -type f -exec grep -E "/org/gnome/desktop/media-handling/automount\s*"$'\n'"/org/gnome/desktop/media-handling/automount-open\s*"$'\n'"/org/gnome/desktop/media-handling/autorun-never" {} \;)
    if [[ $CHECK_REGLA != "" ]]; then
      echo "$1,No permitir automount en la GUI,Configurado,out1:$CHECK_CONFIG || out2:$CHECK_REGLA"
    else
      echo "$1,No permitir automount en la GUI,No Configurado,out1:$CHECK_CONFIG || out2:$CHECK_REGLA"
    fi 
  fi
}

##--------------------------------------------------------------------------##
function actualizaciones_faltantes(){
  CHECK_REGLA=$(yum check-update)
  echo "$1,Revisar Actualizaciones Faltantes,REVISAR,$CHECK_REGLA"
}
##--------------------------------------------------------------------------##
function paquetes_mfa(){
  CHECK_ESC=$(rpm -q esc | grep -E "esc[-0-9.a-Z_]+")
  CHECK_PKCS_11=$(rpm -q pam_pkcs11 | grep -E "pam_pkcs11[-0-9.a-Z_]+")
  if [[ $CHECK_ESC != "" && $CHECK_PKCS_11 != "" ]]; then
     echo "$1,Instalación de paquetes para MFA,Configurado,$CHECK_ESC || $CHECK_PKCS_11"
  else
    echo "$1,Instalación de paquetes para MFA,No Configurado,out1:$CHECK_ESC || out2:$CHECK_PKCS_11"
  fi
}
##--------------------------------------------------------------------------##

##--------------------------------------------------------------------------##

##--------------------------------------------------------------------------##

#1 Ensure mounting of cramfs filesystems is disabled (Automated)
Sistema_Archivos "cramfs" 1

#2 Ensure mounting of squashfs filesystems is disabled (Automated) 
Sistema_Archivos "squashfs" 2

#3 Ensure mounting of udf filesystems is disabled (Automated)
Sistema_Archivos "udf" 3

#4 Ensure /tmp is configured (Automated) 
particiones "tmp" 2

#5 Ensure noexec option set on /tmp partition (Automated)
conf_particiones "tmp" "noexec" 3

#6 Ensure nodev option set on /tmp partition (Automated)
conf_particiones "tmp" "nodev" 4

#7 Ensure nosuid option set on /tmp partition (Automated)
conf_particiones "tmp" "nosuid" 5

#8 Ensure /dev/shm is configured (Automated)
particiones "dev/shm" 6

#9 Ensure noexec option set on /dev/shm partition (Automated)
conf_particiones "dev/shm" "noexec" 7

#10 Ensure nodev option set on /dev/shm partition (Automated)
conf_particiones "dev/shm" "nodev" 8

#11 Ensure nosuid option set on /dev/shm partition (Automated)
conf_particiones "dev/shm" "nosuid" 9

#12 Ensure separate partition exists for /var (Automated)
particiones "var" 10

#13 Ensure separate partition exists for /var/tmp (Automated)
particiones "var/tmp" 11

#14  Ensure /var/tmp partition includes the noexec option (Automated)
conf_particiones "var/tmp" "noexec" 12

#15 Ensure /var/tmp partition includes the nodev option (Automated)
conf_particiones "var/tmp" "nodev" 13

#16 Ensure /var/tmp partition includes the nosuid option (Automated)
conf_particiones "var/tmp" "nosuid" 14

#17 Ensure separate partition exists for /var/log (Automated) 
particiones "var/log" 15

#18 Ensure separate partition exists for /var/log/audit (Automated)
particiones "var/log/audit" 16

#19 Ensure separate partition exists for /home (Automated)
particiones "home" 17

#20 Ensure /home partition includes the nodev option (Automated)
conf_particiones "home" "nodev" 18

#21 Ensure /home partition includes the nosuid option (Automated)
conf_particiones "home" "nosuid" 19

#22 Ensure removable media partitions include noexec option (Automated)
conf_particion_removible "noexec" 20

#23 Ensure removable media partitions include nodev option (Automated)
conf_particion_removible "nodev" 21

#24 Ensure removable media partitions include nosuid option (Automated)
conf_particion_removible "nosuid" 22

#25 Ensure noexec option is configured for NFS. (Automated)
conf_particiones "nfs" "noexec" 23

#26 Ensure nosuid option is configured for NFS. (Automated)
conf_particiones "nfs" "nosuid" 24

#27 Ensure sticky bit is set on all world-writable directories (Automated) 
sticky_bit 25

#28 Ensure all world-writable directories are group-owned. (Automated)
grupos_propietarios "root" 1.1.26

#29 Disable Automounting (Automated)
revisar_servicio_grep "autofs" "unitfilestate=enabled" 1.1.27

#30 Disable USB Storage (Automated)
check_lsmod "usb-storage" 1.1.28

#31 Ensure GPG keys are configured (Manual)
revisar_gpg_keys 1.2.1

#32 Ensure package manager repositories are configured (Manual) 
revisar_repos 1.2.2

#33 Ensure gpgcheck is globally activated (Automated)
revisar_yum_conf "gpgcheck" 1.2.3

#34 Ensure Red Hat Subscription Manager connection is configured (Manual)
revisar_suscripcion 1.2.4

#35 Disable the rhnsd Daemon (Manual)
servicio_deshabilitado "rhnsd" 1.2.5

#36 Ensure software packages have been digitally signed by a Certificate Authority (CA) (Automated)
revisar_yum_conf "localpkg_gpgcheck" 1.2.6

#37 Ensure removal of software components after update (Automated)
revisar_yum_conf "clean_requirements_on_remove" 1.2.7

#38 Ensure the version of the operating system is an active vendor supported release (Manual)
revisar_version 1.2.8

#39 Ensure AIDE is installed (Automated)
revisar_paquete_instalado "aide" 1.3.1

#40 Ensure filesystem integrity is regularly checked (Automated)
revisar_proceso_crontab "/usr/sbin/aide --check" 1.3.2 "aide"

#41 Ensure AIDE is configured to verify ACLs (Manual)
aide_params 1.3.3 "acl"

#42 Ensure AIDE is configured to verify XATTRS (Manual) 
aide_params 1.3.4 "xattrs"

#43 Ensure AIDE is configured to use FIPS 140-2 (Manual)
aide_params 1.3.5 "sha512"

#44 Ensure bootloader password is set (Automated)
pass_bootloader 1.4.1

#45 Ensure permissions on bootloader config are configured (Automated)
revisar_permisos_bootloader 1.4.2

#46 Ensure authentication required for single user mode (Automated)
login_rescue_mode 1.4.3

#47 Ensure boot loader does not allow removable media (Automated)
boot_loader_medios_removibles 1.4.4

#48 Ensure version 7.2 or newer booted with a BIOS have a unique name for the grub superusers account (Manual)
grep_iw_regex 'superusers' '/boot/grub2/grub.cfg' 'set superusers="\w+"' 1.4.5

#49 Ensure version 7.2 or newer booted with UEFI have a unique name for the grub superusers account (Manual)
grep_iw_regex 'superusers' '/boot/efi/EFI/redhat/grub.cfg' 'set superusers="\w+"' 1.4.6

#50 Ensure core dumps are restricted (Automated)
coredumps_restringidos 1.5.1

#51 Ensure XD/NX support is enabled (Automated)
proteccion_xd_nx 1.5.2

#52 Ensure address space layout randomization (ASLR) is enabled (Automated) 
aslr_habilitado 1.5.3

#53 Ensure prelink is not installed (Automated)
revisar_paquete_no_instalado "prelink" 1.5.4

#54 Ensure number of concurrent sessions is limited (Automated)
grep_con_regex "maxlogins" "/etc/security/limits.conf" "Maximas sesiones simultaneas" 1.5.5

#55 Ensure the Ctrl-Alt-Delete key sequence is disabled. (Automated)
systemctl_dead_service "ctrl-alt-del.target" "Secuencia Ctrl+Alt+Del Deshabilitada" 1.5.6

#56 Ensure kernel core dumps are disabled. (Automated)
systemctl_dead_service "kdump.service" "Volcados de Kernel Deshabilitados" 1.5.7

#57 Ensure DNS is servers are configured (Automated)
dns_cliente_configurado 1.5.8

#58 Ensure NIST FIPS-validated cryptography is configured (Automated)
criptografia_nist_fips 1.5.9

#59 Ensure SELinux is installed (Automated)
revisar_paquete_instalado "libselinux" 1.6.1.1

#60 Ensure SELinux is not disabled in bootloader configuration (Automated) 
selinux_no_deshab_en_bootloader 1.6.1.2

#61 Ensure SELinux policy is configured (Automated)
politica_selinux 1.6.1.3

#62 Ensure the SELinux mode is enforcing or permissive (Automated)
modo_selinux 1.6.1.4

#63 Ensure the SELinux mode is enforcing (Automated)
selinux_modo_enforcing 1.6.1.5

#64 Ensure no unconfined services exist (Automated)
procesos_confinados 1.6.1.6

#65 Ensure SETroubleshoot is not installed (Automated)
revisar_paquete_no_instalado "setroubleshoot" "1.6.1.7"

#66 Ensure the MCS Translation Service (mcstrans) is not installed (Automated)
revisar_paquete_no_instalado "mcstrans" "1.6.1.8"

#67 Ensure non-privileged users are prevented from executing privileged functions (Manual)
echo "1.6.1.9,Evitar uso de funciones privilegiadas; usuario SELinux para admins es staff_u o sysadm_u y para no admins es user_u,Revisar,$(semanage login -l | more)"

#68 Ensure system device files are labeled. (Manual)
etiquetado_archivos_dev 1.6.1.10

#69 Ensure message of the day is configured properly (Automated)
info_conf_en_banners "motd" 1.7.1

#70 Ensure local login warning banner is configured properly (Automated)
info_conf_en_banners "issue" 1.7.2

#71 Ensure the Standard Mandatory DoD Notice and Consent Banner are configured (Automated)
echo "1.7.3,Verificar datos sensibles en el Banner de issue,Revisar,$(cat /etc/issue)"

#72 Ensure remote login warning banner is configured properly (Automated)
info_conf_en_banners "issue.net" 1.7.4

#73 Ensure permissions on /etc/motd are configured (Automated)
permisos_644 "/etc/motd" 1.7.5

#74 Ensure permissions on /etc/issue are configured (Automated)
permisos_644 "/etc/issue" 1.7.6

#75 Ensure permissions on /etc/issue.net are configured (Automated)
permisos_644 "/etc/issue.net" 1.7.7

#76 Ensure the Standard Mandatory DoD Notice and Consent Banner are configured (Manual)
banner_ssh 1.7.8

#77 Ensure GNOME Display Manager is removed (Manual)
revisar_paquete_no_instalado "gdm" 1.8.1

#78 Ensure GDM login banner is configured (Manual)
banner_gnome "/etc/dconf/db/local.d/" '^banner-message-' "" 1.8.2

#79 Ensure last logged in user display is disabled (Automated)
banner_gnome "/etc/dconf/db/gdm.d/" '^disable-user-list' "no muestra ultimo login de usuario" 1.8.3

#80 Ensure XDCMP is not enabled (Automated)
grep_eis_no_output '^\s*Enable\s*=\s*true' "/etc/gdm/custom.conf" "XDCMP NO habilitado" 1.8.4

#81 Ensure Standard Mandatory DoD Notice and Consent Banner displayed via a graphical user logon (Manual)
banner_gnome "/etc/dconf/db/local.d/" '^banner-message-text' "" 1.8.5

#82 Ensure GDM session lock is enabled (Automated)
banner_gnome "/etc/dconf/db/gdm.d/" '^lock-enabled=true' "con bloqueo de sesión habilitado" 1.8.6

#83 Ensure the graphical user Ctrl-Alt-Delete key sequence is disabled (Automated)
banner_gnome "/etc/dconf/db/local.d/" "^logout=''" "con bloqueo CTRL+ALT+DEL deshabilitado" 1.8.7

#84 Ensure users must authenticate users using MFA via a graphical user logon (Automated)
banner_gnome "/etc/dconf/db/local.d/" "^enable-smartcard-authentication=true" "con SmartCard habilitado" 1.8.8

#85 Ensure GNOME Screensaver period of inactivity is configured (Automated)
banner_gnome "/etc/dconf/db/local.d/" "^idle-delay=uint32\s+(9[0-9]{2}|[0-9]{4,})" "con periodo de inactividad" 1.8.9

#86 Ensure screensaver lock-enabled is set (Automated)
banner_gnome "/etc/dconf/db/local.d/" "^lock-enabled" "con bloqueo de pantalla" 1.8.10

#87 Ensure overriding the screensaver lock-delay setting is prevented (Automated)
banner_gnome "/etc/dconf/db/local.d/" "/org/gnome/desktop/screensaver/lock-delay" "con tiempo de bloqueo de pantalla forzado" 1.8.11

#88 Ensure session idle-delay settings is enforced (Automated)
banner_gnome "/etc/dconf/db/local.d/" "/org/gnome/desktop/session/idle-delay$" "con periodo de inactividad Forzado" 1.8.12

#89 Ensure GNOME Idle activation is set (Automated)  
banner_gnome "/etc/dconf/db/local.d/" "idle-activation-enabled=true" "con periodo de inactividad Activado" 1.8.13

#90 Ensure the screensaver idle-activation-enabled setting (Automated) 
banner_gnome "/etc/dconf/db/local.d/" "/org/gnome/desktop/screensaver/idle-activation-enabled$" "con periodo de inactividad Activado Forzado" 1.8.14

#91 Ensure GNOME Lock Delay is configured (Automated)
banner_gnome "/etc/dconf/db/local.d/" "lock-delay=uint32\s+([0-9]{1,})" "con tiempo de bloqueo de pantalla" 1.8.15

#92 Ensure automatic logon via GUI is not allowed (Automated)
grep_i_regex "automaticloginenable=false" "/etc/gdm/custom.conf" "Inicio de sesión automático prohibido" 1.8.16

#93 Ensure unrestricted logon is not allowed (Automated)
grep_i_regex "timedloginenable=false" /etc/gdm/custom.conf "Tiempo de espera para login automático" 1.8.17

#94 Ensure graphical user interface automounter is disabled (Automated) 
no_automount_en_grub 1.8.18

#95 Ensure updates, patches, and additional security software are installed (Manual)
actualizaciones_faltantes 1.8.19

#96 Ensure required packages for multifactor authentication are installed (Automated)
paquetes_mfa 1.10

#97 Ensure anti-virus is installed and running (Manual) 
echo "1.11,Tener Antivirus Instalado,Revisar,NO-OUTPUT"

#98 Ensure host-based intrusion detection tool is used (Manual)
echo "1.12,Tener un HOST IDS Instalado,Revisar,NO-OUTPUT"