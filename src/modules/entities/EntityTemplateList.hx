package modules.entities;

class EntityTemplateList
{
	public var templates: Array<EntityTemplate>;
	public var tags:Array<String>;
	public var tagLists:Map<String, Array<EntityTemplate>>;

	public function new() {
		templates = [];
		tags = [];
		tagLists = new Map();
	}

	public function add(template:EntityTemplate)
	{
		templates.push(template);
		if (template.tags.length > 0) refreshTagLists();
	}

	public function move(template:EntityTemplate, toBelow:EntityTemplate)
	{
		// remove current
		{
			var n = templates.indexOf(template);
			if (n != -1) templates.splice(n, 1);
		}

		// add to moved pos
		{
			var n = templates.indexOf(toBelow);
			if (n != -1) templates.insert(n + 1, template);
			else templates.insert(0, template);
		}
	}

	public function remove(template:EntityTemplate)
	{
		var n = templates.indexOf(template);
		if (n == -1) return;
		templates.splice(n, 1);
		if (template.tags.length > 0) refreshTagLists();
	}

	public function untagged():Array<EntityTemplate>
	{
		return [for (template in OGMO.project.entities.templates) if (template.tags.length <= 0) template];
	}

	public function refreshTagLists()
	{
		tagLists = new Map();
		var activeTags:Map<String, Bool> = new Map();

		for (template in templates) for (tag in template.tags)
		{
			if (!tagLists.exists(tag))
			{
				tagLists.set(tag, []);
				activeTags.set(tag, true);
			}
			tagLists[tag].push(template);
		}

		var nextTags:Array<String> = [];
		for (tag in tags) if (activeTags.exists(tag)) nextTags.push(tag);
		for (tag in activeTags.keys()) if (nextTags.indexOf(tag) == -1) nextTags.push(tag);
		tags = nextTags;
	}

}
