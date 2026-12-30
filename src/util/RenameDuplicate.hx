package util;

import StringTools;

class RenameDuplicate
{
	public static function normalizeName(value:String, fallback:String):String
	{
		value = value == null ? "" : StringTools.trim(value);
		return value.length > 0 ? value : fallback;
	}

	public static function copyName(name:String):String
	{
		name = normalizeName(name, "Untitled");
		return name + " Copy";
	}
}
