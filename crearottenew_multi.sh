#!/bin/bash
##########################################################################
#questo script crea num rotte di selezione passante con il numero radice #
#Serve nel caso in cui il modulo DirectDID non può essere usato          #
#Versione senza limite di 9 rotte: il suffisso viene riempito con zeri   #
##########################################################################

usage() {
	echo "Uso: $0 RADICE ULTIMO_NUMERO CIFRE_INTERNE [NUM_CIFRE_SUFFISSO]"
	echo ""
	echo "  RADICE              radice della numerazione pubblica (es. 0612345)"
	echo "  ULTIMO_NUMERO       ultimo suffisso da creare: si parte da 0 (es. 99 -> 00..99)"
	echo "  CIFRE_INTERNE       cifre interne da anteporre al suffisso (es. 2 -> 200..299)"
	echo "  NUM_CIFRE_SUFFISSO  facoltativo: numero di cifre del suffisso"
	echo "                      (predefinito: quelle di ULTIMO_NUMERO)"
	echo ""
	echo "Esempio: $0 0612345 99 2"
	echo "  crea 100 rotte: 061234500 -> interno 200 ... 061234599 -> interno 299"
}

if [[ $# -lt 3 ]]; then
	echo "###################ERRORE#########################"
	echo "Parametri insufficienti."
	echo ""
	usage
	exit 1
fi

rad=$1 #numero radice
num=$2 #numero finale (es. 9 -> 0..9, 99 -> 00..99, 999 -> 000..999)
int=$3 #cifre interne da anteporre al suffisso

for p in "$rad" "$num" "$int"; do
	[[ $p =~ ^[0-9]+$ ]] || { echo "Parametro non numerico: $p"; exit 1; }
done

width=${4:-${#num}} # cifre del suffisso, ricavate dall'ultimo numero se non indicate
[[ $width =~ ^[0-9]+$ ]] && (( width > 0 )) || { echo "Numero di cifre del suffisso non valido: $width"; exit 1; }

if (( ${#num} > width )); then
	echo "L'ultimo numero ($num) ha più cifre del suffisso indicato ($width)"
	exit 1
fi

for (( n=0; n<=10#$num; n++ )); do
	i=$(printf "%0${width}d" "$n")

	mysql -D asterisk -e "insert into incoming (extension,destination,privacyman,alertinfo,ringing,fanswer,mohclass,description,delay_answer,rvolume,indication_zone) values('${rad}${i}','from-did-direct,${int}${i},1','0','<http://www.notused >\;info=ring2','CHECKED','CHECKED','default','selezione passante${i}','0','0','default')"
done
