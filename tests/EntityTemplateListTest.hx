package tests;

import modules.entities.EntityTemplateList;
import util.RenameDuplicate;

class EntityTemplateListTest
{
	static function main():Void
	{
		var list = new EntityTemplateList();
		var first:Dynamic = { tags: ["tag-a"] };
		var second:Dynamic = { tags: ["tag-b"] };

		list.add(first);
		list.add(second);
		list.refreshTagLists();
		assert(list.tags.join(",") == "tag-a,tag-b", "tags should be refreshed in use order");
		assert(list.tagLists["tag-a"].length == 1, "tag-a should contain its entity");

		first.tags = [];
		list.refreshTagLists();
		assert(list.tags.join(",") == "tag-b", "removed tags should be discarded");
		assert(!list.tagLists.exists("tag-a"), "removed tag lists should be discarded");

		var duplicate:Dynamic = { tags: ["tag-b"] };
		list.add(duplicate);
		list.add(duplicate);
		assert(list.templates.length == 3, "duplicate template instances should not be added");

		var moved:Dynamic = { tags: [] };
		list.add(moved);
		list.move(moved, first);
		assert(list.templates[1] == moved, "move should insert immediately below the target");

		assert(RenameDuplicate.normalizeName("  Player  ", "Untitled") == "Player", "rename should trim names");
		assert(RenameDuplicate.normalizeName("", "Untitled") == "Untitled", "rename should fall back for blank names");
		assert(RenameDuplicate.copyName("Player") == "Player Copy", "duplicate names should be explicit");

		(cast js.Browser.window : Dynamic).testResult = true;
		Sys.println("EntityTemplateList tests passed");
	}

	static function assert(condition:Bool, message:String):Void
	{
		if (!condition) throw message;
	}
}
