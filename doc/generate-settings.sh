#!/bin/sh -e
# vim: ai ts=4 sts=4 et sw=4

# This script generates an HTML file which contains an overview of all
# configuration settings supported by DOCSIS, as defined in
# ../src/docsis_symtable.h.


if test $# -ne 2; then
echo "Usage: $0 <output_file> <package_version>"
exit 1;
fi


cat > $1 << EOF
<?xml version="1.0" encoding="utf-8"?>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Strict//EN"
    "http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<title>DOCSIS Configuration Settings</title>
</head>
<body>
<h1>DOCSIS Configuration Settings</h1>
<p>In the table below you can find a list of all configuration settings understood by this program. The name should be self-descriptive; if not you can refer to the Appendix C of the DOCSIS RFI Specification for detailed explanations of what each of these mean.</p>
<p>For String and Hexadecimal Strings, the "Range" is the minimum and maximum length of the string. For "List" types, it represents the number of elements in the list.</p>
<p>This list was generated for docsis version $2.</p>
<table cellpadding="5">
<tr><td><b>Configuration Setting</b></td><td><b>Type</b></td><td><b>Range of values allowed</b></td></tr>
EOF

grep -e "^{" ../src/docsis_symtable.h \
	| grep -v "\"/\*" \
	| grep -v "decode_md5" \
	| awk '
		BEGIN {
			# Map the internal decoder names to human-readable types.
			type["uchar"]           = "Unsigned Integer"
			type["uint"]            = "Unsigned Integer"
			type["uint24"]          = "Unsigned Integer"
			type["ushort"]          = "Unsigned Integer"
			type["ushort_list"]     = "Unsigned Integer List - comma separated"
			type["char_list"]       = "Unsigned Integer List - comma separated"
			type["ip"]              = "IP address"
			type["ip_list"]         = "IP address List - comma separated"
			type["ip6"]             = "IPv6 address"
			type["ip6_list"]        = "IPv6 address List - comma separated"
			type["ip6_prefix_list"] = "IPv6 prefix List - comma separated"
			type["ip_ip6"]          = "IP address (IPv4 or IPv6)"
			type["char_ip_ip6"]     = "IP address (IPv4 or IPv6)"
			type["ip_ip6_port"]     = "IP address (IPv4 or IPv6) and port"
			type["ether"]           = "Ethernet MAC address"
			type["ethermask"]       = "Ethernet MAC address mask"
			type["hexstr"]          = "Hexadecimal characters"
			type["string"]          = "String - double quote delimited"
			type["strzero"]         = "String - double quote delimited"
			type["aggregate"]       = "Aggregate"
			type["vspecific"]       = "Aggregate"
			type["oid"]             = "SNMP Object Identifier - numeric"
			type["snmp_wd"]         = "SNMP Write Control - OID, value"
			type["snmp_object"]     = "SNMP MIB Object- OID, Type, Value"
			type["lenzero"]         = "No value"
			type["dual_qtag"]       = "Two 802.1Q VLAN tags"
			type["special"]         = "Generic TLV"
		}
		{
			# Drop the trailing C comment and split the initializer on
			# commas: id, "identifier", code, parent, encode, decode,
			# low limit, high limit.
			line = $0
			sub(/\/\*.*/, "", line)
			split(line, f, ",")

			ident = f[2]
			gsub(/^[ \t]+|[ \t]+$/, "", ident)
			gsub(/"/, "", ident)

			parent = f[4]
			gsub(/[ \t]/, "", parent)

			decode = f[6]
			gsub(/[ \t()]/, "", decode)
			sub(/^decode_/, "", decode)

			low = f[7]
			gsub(/[ \t]/, "", low)

			high = f[8]
			sub(/}.*/, "", high)
			gsub(/[ \t]/, "", high)

			range = low "-" high
			gsub(/0xFFFFFFFF/, "4294967296", range)
			if (range == "0-0")
				range = "Not Applicable"

			label = (decode in type) ? type[decode] : decode

			prefix = (parent == "0") ? "" : "&nbsp;&nbsp;&nbsp;&nbsp;"
			printf "<tr><td><b>%s%s</b></td><td>%s</td><td>%s</td></tr>\n", \
				prefix, ident, label, range
		}
	' >> $1

echo "</table></body></html>" >> $1
