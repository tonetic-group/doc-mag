#!/bin/bash

PATH="/bin:/sbin:/usr/bin:/usr/sbin"

if [ $# -eq 1 ]; then
	DBENGINE="$1"
else
	DBENGINE="pgsql"
fi

if [ ! -f "lms.${DBENGINE}" ]; then
	echo "File lms.${DBENGINE} does not exist!"
	exit 1
fi

{
	grep "^DROP" lms.${DBENGINE} |tac

	echo "DELETE FROM dbinfo WHERE keytype = 'dbversion_LMSWarehousePlugin';"
	echo "DELETE FROM uiconfig WHERE section = 'warehouse';"
	echo "DELETE FROM docrights WHERE doctype in (100,101,102,103,104,105,106,107,108,109,110);"
	echo "DELETE FROM documents WHERE type in (100,101,102,103,104,105,106,107,108,109,110);"

	# remove warehouse roles for users

	echo "UPDATE users SET rights = REPLACE(
		rights,
		',warehouse_operation',
		''
	) WHERE rights LIKE '%warehouse_operation%';"

	echo "UPDATE users SET rights = REPLACE(
		rights,
		',warehouse_administration',
		''
	) WHERE rights LIKE '%warehouse_administration%';"
}
