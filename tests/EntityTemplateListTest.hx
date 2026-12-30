package tests;

import modules.entities.EntityTemplateList;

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

		(cast js.Browser.window : Dynamic).testResult = true;
		Sys.println("EntityTemplateList tests passed");
	}

	static function assert(condition:Bool, message:String):Void
	{
		if (!condition) throw message;
	}
}
