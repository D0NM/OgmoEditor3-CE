(function ($global) { "use strict";
function $extend(from, fields) {
	var proto = Object.create(from);
	for (var name in fields) proto[name] = fields[name];
	if( fields.toString !== Object.prototype.toString ) proto.toString = fields.toString;
	return proto;
}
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
		this.templates.push(template);
		if(template.tags.length > 0) {
			this.refreshTagLists();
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
	window.testResult = true;
	process.stdout.write("EntityTemplateList tests passed");
	process.stdout.write("\n");
};
tests_EntityTemplateListTest.assert = function(condition,message) {
	if(!condition) {
		throw haxe_Exception.thrown(message);
	}
};
tests_EntityTemplateListTest.main();
})({});
