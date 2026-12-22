package svgeditor.tools {
	import flash.display.Graphics;
	import flash.events.MouseEvent;
	import flash.geom.Point;

	import svgeditor.BitmapEdit;
	import svgeditor.ImageEdit;

	public class BitmapLassoTool extends SVGTool {

		private var points:Array;

		public function BitmapLassoTool(editor:ImageEdit) {
			super(editor);
			mouseEnabled = false;
			mouseChildren = false;
		}

		override protected function init():void {
			super.init();
			STAGE.addEventListener(MouseEvent.MOUSE_DOWN, mouseDown, false, 0, true);
			STAGE.addEventListener(MouseEvent.MOUSE_MOVE, mouseMove, false, 0, true);
			STAGE.addEventListener(MouseEvent.MOUSE_UP, mouseUp, false, 0, true);
		}

		override protected function shutdown():void {
			STAGE.removeEventListener(MouseEvent.MOUSE_DOWN, mouseDown);
			STAGE.removeEventListener(MouseEvent.MOUSE_MOVE, mouseMove);
			STAGE.removeEventListener(MouseEvent.MOUSE_UP, mouseUp);
			graphics.clear();
			super.shutdown();
		}

		private function mouseDown(event:MouseEvent):void {
			if (!editor.isActive() || !editor.getWorkArea().clickInBitmap(event.stageX, event.stageY)) return;
			points = [editor.getWorkArea().bitmapMousePoint()];
			redraw(event.stageX, event.stageY);
		}

		private function mouseMove(event:MouseEvent):void {
			if (!points || !editor.isActive()) return;
			var point:Point = editor.getWorkArea().bitmapMousePoint();
			var previous:Point = points[points.length - 1] as Point;
			if (Point.distance(point, previous) >= 2) points.push(point);
			redraw(event.stageX, event.stageY);
		}

		private function mouseUp(event:MouseEvent):void {
			if (!points) return;
			var finalPoint:Point = editor.getWorkArea().bitmapMousePoint();
			if (Point.distance(finalPoint, points[points.length - 1] as Point) > 0) points.push(finalPoint);
			var completedPoints:Array = points;
			points = null;
			graphics.clear();
			(editor as BitmapEdit).selectLasso(completedPoints);
		}

		private function redraw(stageX:Number, stageY:Number):void {
			var g:Graphics = graphics;
			g.clear();
			g.lineStyle(1, CSS.textColor, 0.9);
			var first:Point = globalToLocal(new Point(stageX, stageY));
			if (!points || points.length == 0) return;
			var start:Point = editor.getWorkArea().getBitmap().localToGlobal(points[0] as Point);
			start = globalToLocal(start);
			g.moveTo(start.x, start.y);
			for (var i:int = 1; i < points.length; i++) {
				var bitmapPoint:Point = points[i] as Point;
				var screenPoint:Point = editor.getWorkArea().getBitmap().localToGlobal(bitmapPoint);
				screenPoint = globalToLocal(screenPoint);
				g.lineTo(screenPoint.x, screenPoint.y);
			}
			g.lineTo(first.x, first.y);
			g.lineTo(start.x, start.y);
		}
	}
}
