(function ($global) { "use strict";
function $extend(from, fields) {
	var proto = Object.create(from);
	for (var name in fields) proto[name] = fields[name];
	if( fields.toString !== Object.prototype.toString ) proto.toString = fields.toString;
	return proto;
}
var HxOverrides = function() { };
HxOverrides.cca = function(s,index) {
	var x = s.charCodeAt(index);
	if(x != x) {
		return undefined;
	}
	return x;
};
HxOverrides.substr = function(s,pos,len) {
	if(len == null) {
		len = s.length;
	} else if(len < 0) {
		if(pos == 0) {
			len = s.length + len;
		} else {
			return "";
		}
	}
	return s.substr(pos,len);
};
HxOverrides.now = function() {
	return Date.now();
};
var StringTools = function() { };
StringTools.isSpace = function(s,pos) {
	var c = HxOverrides.cca(s,pos);
	if(!(c > 8 && c < 14)) {
		return c == 32;
	} else {
		return true;
	}
};
StringTools.ltrim = function(s) {
	var l = s.length;
	var r = 0;
	while(r < l && StringTools.isSpace(s,r)) ++r;
	if(r > 0) {
		return HxOverrides.substr(s,r,l - r);
	} else {
		return s;
	}
};
StringTools.rtrim = function(s) {
	var l = s.length;
	var r = 0;
	while(r < l && StringTools.isSpace(s,l - r - 1)) ++r;
	if(r > 0) {
		return HxOverrides.substr(s,0,l - r);
	} else {
		return s;
	}
};
StringTools.trim = function(s) {
	return StringTools.ltrim(StringTools.rtrim(s));
};
var haxe_Exception = function(message,previous,native) {
	Error.call(this,message);
	this.message = message;
	this.__previousException = previous;
	this.__nativeException = native != null ? native : this;
};
haxe_Exception.thrown = function(value) {
	if(((value) instanceof haxe_Exception)) {
		return value.get_native();
	} else if(((value) instanceof Error)) {
		return value;
	} else {
		var e = new haxe_ValueException(value);
		return e;
	}
};
haxe_Exception.__super__ = Error;
haxe_Exception.prototype = $extend(Error.prototype,{
	get_native: function() {
		return this.__nativeException;
	}
});
var haxe_ValueException = function(value,previous,native) {
	haxe_Exception.call(this,String(value),previous,native);
	this.value = value;
};
haxe_ValueException.__super__ = haxe_Exception;
haxe_ValueException.prototype = $extend(haxe_Exception.prototype,{
});
var haxe_ds_StringMap = function() {
	this.h = Object.create(null);
};
var haxe_iterators_ArrayIterator = function(array) {
	this.current = 0;
	this.array = array;
};
haxe_iterators_ArrayIterator.prototype = {
	hasNext: function() {
		return this.current < this.array.length;
	}
	,next: function() {
		return this.array[this.current++];
	}
};
var modules_entities_EntityTemplate = function() {
	this.tags = [];
};
var modules_entities_EntityTemplateList = function() {
	this.templates = [];
	this.tags = [];
	this.tagLists = new haxe_ds_StringMap();
};
modules_entities_EntityTemplateList.prototype = {
	add: function(template) {
		if(this.templates.indexOf(template) != -1) {
			return;
		}
		this.templates.push(template);
		if(template.tags.length > 0) {
			this.refreshTagLists();
		}
	}
	,move: function(template,toBelow) {
		var n = this.templates.indexOf(template);
		if(n != -1) {
			this.templates.splice(n,1);
		}
		var n = this.templates.indexOf(toBelow);
		if(n != -1) {
			this.templates.splice(n + 1,0,template);
		} else {
			this.templates.splice(0,0,template);
		}
	}
	,refreshTagLists: function() {
		this.tagLists = new haxe_ds_StringMap();
		var activeTags_h = Object.create(null);
		var _g = 0;
		var _g1 = this.templates;
		while(_g < _g1.length) {
			var template = _g1[_g];
			++_g;
			var _g2 = 0;
			var _g3 = template.tags;
			while(_g2 < _g3.length) {
				var tag = _g3[_g2];
				++_g2;
				tag = StringTools.trim(tag);
				if(tag.length == 0) {
					continue;
				}
				if(!Object.prototype.hasOwnProperty.call(this.tagLists.h,tag)) {
					this.tagLists.h[tag] = [];
					activeTags_h[tag] = true;
				}
				this.tagLists.h[tag].push(template);
			}
		}
		var nextTags = [];
		var _g = 0;
		var _g1 = this.tags;
		while(_g < _g1.length) {
			var tag = _g1[_g];
			++_g;
			if(Object.prototype.hasOwnProperty.call(activeTags_h,tag)) {
				nextTags.push(tag);
			}
		}
		var h = activeTags_h;
		var tag_h = h;
		var tag_keys = Object.keys(h);
		var tag_length = tag_keys.length;
		var tag_current = 0;
		while(tag_current < tag_length) {
			var tag = tag_keys[tag_current++];
			if(nextTags.indexOf(tag) == -1) {
				nextTags.push(tag);
			}
		}
		this.tags = nextTags;
	}
};
var tests_EntityTemplateListTest = function() { };
tests_EntityTemplateListTest.main = function() {
	var list = new modules_entities_EntityTemplateList();
	var first = { tags : ["tag-a"]};
	var second = { tags : ["tag-b"]};
	list.add(first);
	list.add(second);
	list.refreshTagLists();
	tests_EntityTemplateListTest.assert(list.tags.join(",") == "tag-a,tag-b","tags should be refreshed in use order");
	tests_EntityTemplateListTest.assert(list.tagLists.h["tag-a"].length == 1,"tag-a should contain its entity");
	first.tags = [];
	list.refreshTagLists();
	tests_EntityTemplateListTest.assert(list.tags.join(",") == "tag-b","removed tags should be discarded");
	tests_EntityTemplateListTest.assert(!Object.prototype.hasOwnProperty.call(list.tagLists.h,"tag-a"),"removed tag lists should be discarded");
	var duplicate = { tags : ["tag-b"]};
	list.add(duplicate);
	list.add(duplicate);
	tests_EntityTemplateListTest.assert(list.templates.length == 3,"duplicate template instances should not be added");
	var moved = { tags : []};
	list.add(moved);
	list.move(moved,first);
	tests_EntityTemplateListTest.assert(list.templates[1] == moved,"move should insert immediately below the target");
	tests_EntityTemplateListTest.assert(util_RenameDuplicate.normalizeName("  Player  ","Untitled") == "Player","rename should trim names");
	tests_EntityTemplateListTest.assert(util_RenameDuplicate.normalizeName("","Untitled") == "Untitled","rename should fall back for blank names");
	tests_EntityTemplateListTest.assert(util_RenameDuplicate.copyName("Player") == "Player Copy","duplicate names should be explicit");
	window.testResult = true;
	process.stdout.write("EntityTemplateList tests passed");
	process.stdout.write("\n");
};
tests_EntityTemplateListTest.assert = function(condition,message) {
	if(!condition) {
		throw haxe_Exception.thrown(message);
	}
};
var util_RenameDuplicate = function() { };
util_RenameDuplicate.normalizeName = function(value,fallback) {
	value = value == null ? "" : StringTools.trim(value);
	if(value.length > 0) {
		return value;
	} else {
		return fallback;
	}
};
util_RenameDuplicate.copyName = function(name) {
	name = util_RenameDuplicate.normalizeName(name,"Untitled");
	return name + " Copy";
};
if(typeof(performance) != "undefined" ? typeof(performance.now) == "function" : false) {
	HxOverrides.now = performance.now.bind(performance);
}
tests_EntityTemplateListTest.main();
})({});
