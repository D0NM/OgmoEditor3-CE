package modules.entities.tools;

class EntityCreateTool extends EntityTool
{

	public var canPreview:Bool;
	public var previewAt:Vector = new Vector();
	public var created:Entity = null;

	override public function drawOverlay()
	{
		if (layerEditor.brushTemplate != null && created == null && canPreview)
			layerEditor.brushTemplate.drawPreview(previewAt);
	}

	override public function activated() canPreview = false;
	override public function onMouseLeave() canPreview = false;

	override public function onMouseDown(pos:Vector)
	{
		if (layer.locked || layerEditor.brushTemplate == null) return;
		snap(pos);

		EDITOR.level.store("create entity");
		EDITOR.locked = true;
		EDITOR.dirty();

		created = Entity.create(layer.nextID(), layerEditor.brushTemplate, pos);
		layer.entities.add(created);

		if (OGMO.keyCheckMap[Keys.Shift]) layerEditor.selection.add([ created ]);
		else layerEditor.selection.set([ created ]);
	}

	override public function onMouseUp(pos:Vector)
	{
		if (created == null) return;
		created = null;
		EDITOR.locked = false;
		if (!OGMO.shift) EDITOR.toolBelt.setTool(0);
	}

	override public function onMouseMove(pos:Vector)
	{
		if (created != null)
		{
			snap(pos);

			if (pos.equals(created.position)) return;
			pos.clone(created.position);
			created.updateMatrix();
			EDITOR.dirty();
		}
		else if (!layer.locked && layerEditor.brushTemplate != null && !pos.equals(previewAt))
		{
			snap(pos);

			canPreview = true;
			previewAt = pos;
			EDITOR.overlayDirty();
		}
	}

	function snap(pos:Vector) {
		if (OGMO.ctrl) {
			pos.x = Math.round(pos.x);
			pos.y = Math.round(pos.y);
			return;
		}

		layer.snapToGrid(pos, pos);
	}

	override public function getIcon():String return "entity-create";
	override public function getName():String return "Create";

}