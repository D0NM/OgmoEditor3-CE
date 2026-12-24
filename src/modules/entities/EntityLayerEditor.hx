package modules.entities;

import features.LayerEditorKeyboardOperations;
import level.editor.GLayerEditor;
import level.editor.ui.PropertyDisplay.PropertyDisplayMode;
import level.editor.ui.SidePanel;
import rendering.FloatingHTML.FloatingHTMLPropertyDisplay;
import rendering.FloatingHTML.PositionAlignV;
import rendering.FloatingHTML.PositionAlignH;
import util.RightClickMenu;

class EntityNodeID
{
	public static inline var ENTITY_NONE_ID:Int = -1;
	public static inline var ROOT_NODE_ID:Int = -1;

	public var entityID:Int;
	public var nodeIdx:Int;

	public function getNodePosition(entity:Entity):Vector
	{
		if (entityID == ENTITY_NONE_ID)
			return null;
		else if (nodeIdx == ROOT_NODE_ID)
			return entity.position;
		else if (nodeIdx >= entity.nodes.length)
			return null;
		else
			return entity.nodes[nodeIdx];
	}

	public function new()
	{
		entityID = ENTITY_NONE_ID;
		nodeIdx = ROOT_NODE_ID;
	}

	public function set(entityID:Int, nodeIdx:Int = ROOT_NODE_ID):Bool
	{
		var changed = this.entityID != entityID || this.nodeIdx != nodeIdx;
		this.entityID = entityID;
		this.nodeIdx = nodeIdx;

		return changed;
	}

	public function isSet():Bool
	{
		return entityID != ENTITY_NONE_ID;
	}
}

class EntityLayerEditor extends GLayerEditor<EntityLayer, EntityLayerTemplate>
{
	static final _clipboard = new Array<Entity>();

	public var selection:EntityGroup = new EntityGroup();
	public var hovered:EntityGroup = new EntityGroup();
	public var hoveredNode:EntityNodeID = new EntityNodeID();
	public var brush:Int = -1;
	public var entities(get, never):EntityList;

	private var entityTexts = new Map<Int, FloatingHTMLPropertyDisplay>();

	public final keyboardOperations: LayerEditorKeyboardOperations<Entity>;

	public function new(id:Int)
	{
		super(id);
		brush = 0;
		this.keyboardOperations = new LayerEditorKeyboardOperations<Entity>({
			itemTypeName: 'enitity',
			onChangeAffectingLayerItemIndices: () -> {
				EDITOR.dirty();
				this.selection.changed = true;
			},
			onChange: () -> {
				EDITOR.dirty();
				this.selection.changed = true;
			},
			deleteSelection: () -> entities.removeAndClearGroup(selection),
			tryAddToLayer: (entity) -> {
				if (this.layer.locked) {
					return 'Layer ${this.template.name} is locked';
				}
				if (!entity.template.allowedOnLayer(this.template)) {
					return 'Entity ${entity.template.name} is not allowed on layer ${this.template.name}';
				}
				entities.add(entity);
				return null;
			},
			getSelection: () -> entities.getEditableGroup(selection),
			setSelection: (items) -> selection.set(items),
			getClipboard: () -> _clipboard,
			getCanFlip: () -> entities.getEditableGroup(selection).length > 0,
			getCanRotate: () -> entities.getEditableGroup(selection).length > 0,
			clone: (entity, gridCellOffsetX, gridCellOffsetY) -> entity.duplicate(
				layer.nextID(),
				this.template.gridSize.x * gridCellOffsetX,
				this.template.gridSize.y * gridCellOffsetY),
		});
	}

	override function draw()
	{
		// Draw Hover
		if (active && hovered.amount > 0)
		{
			for (ent in entities.getGroup(hovered)) ent.drawHoveredBox();
		}
		if (active && hoveredNode.isSet())
		{
			var ent = entities.getByID(hoveredNode.entityID);
			if (ent != null)
			{
				var nodePos = hoveredNode.getNodePosition(ent);
				if (nodePos != null)
					ent.drawHoveredNodeBox(nodePos);
			}
		}

		// Draw Entities
		var hasNodes:Array<Entity> = [];
		for (ent in entities.list)
		{
			ent.draw();
			if (!active && ent.canDrawNodes) hasNodes.push(ent);
		}

		// Draw node lines
		if (hasNodes.length > 0) for (ent in hasNodes) ent.drawNodeLines();

		// Draw entity property display texts
		{
			FloatingHTMLPropertyDisplay.visibleFade = EDITOR.level.zoom >= OGMO.settings.propertyDisplay.minimumZoom;
			FloatingHTMLPropertyDisplay.visible = OGMO.settings.propertyDisplay.visible;

			for (ent in entities.list)
			{
				if (!entityTexts.exists(ent.id))
					entityTexts.set(ent.id, new FloatingHTMLPropertyDisplay());
			}

			var toRemove = new Array<Int>();
			for (id => text in entityTexts)
			{
				if (OGMO.settings.propertyDisplay.mode == PropertyDisplayMode.ActiveLayer && !active)
				{
					text.setOpacity(0);
					continue;
				}

				var entity = entities.getByID(id);
				if (entity != null)
				{
					var corners = entity.getCorners(entity.position, 8 / EDITOR.level.zoom);
					var avgX = (corners[0].x + corners[1].x + corners[2].x + corners[3].x) / 4.0;
					var minY = Math.min(Math.min(corners[0].y, corners[1].y), Math.min(corners[2].y, corners[3].y));

					text.setEntity(entity);
					text.setCanvasPosition(new Vector(avgX, minY), PositionAlignH.Left, PositionAlignV.Bottom);
					text.setOpacity(EDITOR.draw.getAlpha());
					text.setFontSize(0.75 * OGMO.settings.propertyDisplay.fontSize);
				}
				else
				{
					text.destroy();
					toRemove.push(id);
				}
			}

			for (id in toRemove)
				entityTexts.remove(id);
		}
	}

	override function drawAbove()
	{
		// Draw Nodes
		for (ent in entities.list) if (ent.canDrawNodes) ent.drawNodeLines();
	}

	override function drawOverlay()
	{
		if (selection.amount <= 0) return;
		for (entity in entities.getGroup(selection)) entity.drawSelectionBox();
	}

	override function drawHighlight() {
		for (entity in this.entities.list)
			entity.drawSelectionBox();
	}

	override function loop()
	{
		if (!selection.changed) return;
		selection.changed = false;
		selectionPanel.refresh();
		EDITOR.dirty();
	}

	override function refresh() {
		selection.clear();
		for (text in entityTexts)
			text.destroy();
		entityTexts.clear();
	}

	override public function onRightClick(pos:Vector):Bool
	{
		for (entity in entities.list)
		{
			if (!entity.locked && entity.template.hasNodes && entity.getNodeAt(pos) != null)
				return false;
		}

		var entity = entities.getSmallestAt(pos);
		if (entity == null) return true;

		selection.set([entity]);
		selection.changed = true;
		EDITOR.dirty();

		var menu = new RightClickMenu(OGMO.mouse);
		menu.addOption("Cut", null, keyboardOperations.cut);
		menu.addOption("Copy", null, keyboardOperations.copy);
		menu.addOption("Paste", null, keyboardOperations.paste);
		menu.addOption("Duplicate", null, keyboardOperations.duplicate);
		menu.addOption(entity.locked ? "Unlock" : "Lock", null, function()
		{
			EDITOR.level.store(entity.locked ? "unlock entity" : "lock entity");
			entity.locked = !entity.locked;
			selection.changed = true;
			EDITOR.dirty();
		});
		menu.addOption("Set Minimal Unique ID", null, setSelectedEntitiesToMinimalUniqueIDs);
		menu.addOption("Unlock All Entities on Current Layer", null, function()
		{
			var lockedEntities = [for (entity in entities.list) if (entity.locked) entity];
			if (lockedEntities.length == 0) return;

			EDITOR.level.store("unlock all entities");
			for (entity in lockedEntities) entity.locked = false;
			selection.changed = true;
			EDITOR.dirty();
		});
		menu.addOption("Cancel");
		menu.open();
		return true;
	}

	public function setSelectedEntitiesLocked(locked:Bool):Void
	{
		var selected = entities.getGroup(selection);
		if (selected.length == 0) return;
		EDITOR.level.store(locked ? "lock entity(s)" : "unlock entity(s)");
		for (entity in selected) entity.locked = locked;
		selection.changed = true;
		EDITOR.dirty();
	}

	public function unlockAllEntities():Void
	{
		var lockedEntities = [for (entity in entities.list) if (entity.locked) entity];
		if (lockedEntities.length == 0) return;

		EDITOR.level.store("unlock all entities");
		for (entity in lockedEntities) entity.locked = false;
		selection.changed = true;
		EDITOR.dirty();
	}

	public function setSelectedEntitiesToMinimalUniqueIDs():Void
	{
		var selected = entities.getGroup(selection);
		if (selected.length == 0) return;

		EDITOR.level.store("set minimal unique entity IDs");
		var assigned = new Map<String, Map<Int, Bool>>();
		for (templateEntity in selected)
		{
			var templateKey = templateEntity.template.exportID;
			var used = new Map<Int, Bool>();
			for (levelLayer in EDITOR.level.layers)
			{
				if (Std.is(levelLayer, EntityLayer))
				{
					var entityLayer = cast(levelLayer, EntityLayer);
					for (entity in entityLayer.entities.list)
					{
						if (entity.template == templateEntity.template && selected.indexOf(entity) == -1)
							used.set(entity.id, true);
					}
				}
			}
			if (assigned.exists(templateKey))
				for (id in assigned.get(templateKey).keys()) used.set(id, true);

			var id = 0;
			while (used.exists(id)) id++;
			templateEntity.id = id;
			used.set(id, true);
			if (!assigned.exists(templateKey)) assigned.set(templateKey, new Map<Int, Bool>());
			assigned.get(templateKey).set(id, true);
		}
		entities.resort();
		selection.set(selected);
		selection.changed = true;
		EDITOR.dirty();
	}

	override function createPalettePanel():SidePanel return new EntityPalettePanel(this);
	
	override function createSelectionPanel():SidePanel return new EntitySelectionPanel(this);

	override function afterUndoRedo() selection.trim(entities);

	public var brushTemplate(get, never):EntityTemplate;
	function get_brushTemplate():EntityTemplate return OGMO.project.getEntityTemplate(brush);

	// region KEYBOARD

	override function keyPress(key:Int)
	{
		if (EDITOR.locked || layer.locked) return;

		this.keyboardOperations.onKeyPress(key);

		switch (key)
		{
			case Keys.A:
				if (!OGMO.ctrl) return;
				selection.set(entities.list);
				EDITOR.dirty();
			case Keys.F:
				// Swap selected entities' positions with their first nodes
				if (!OGMO.ctrl || !OGMO.shift || selection.amount <= 0) return;
				var swapped = false;
				for (e in entities.getEditableGroup(selection))
				{
					if (!swapped)
					{
						swapped = true;
						EDITOR.level.store('swap entity and first node positions');
						EDITOR.dirty();
					}
					var temp = e.position;
					e.position = e.nodes[0];
					e.nodes[0] = temp;
				}
		}
	}

	// endregion
	inline function get_entities():EntityList {
		return this.layer.entities;
	}

	override  function set_visible(newVisible:Bool):Bool {
		if (!newVisible)
			for (text in entityTexts)
				text.setOpacity(0);
		return super.set_visible(newVisible);
	}
}