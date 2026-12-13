package controllerremap;

import imgui.ImGui;
import imgui.Structs.ImVec2;

/** Centered title and the actual Profiles chord, using the retained embedded atlas. */
class ProfileHeader {
    static var glyph:ImVec2;static var measure:ImVec2;static var zero:ImVec2;
    public static function init():Void {glyph=ImGui.vec2(22,22);measure=ImGui.vec2(0,0);zero=ImGui.vec2(0,0);}
    public static function draw(width:Float):Void {
        var start=ImGui.getCursorPosX(),top=ImGui.getCursorPosY(),font=ImGui.getFont(),raised=font!=null;
        if(raised)ImGui.pushFont(font,ImGui.getFontSize()*1.25);
        ImGui.calcTextSize("Profiles",false,-1,measure);
        ImGui.setCursorPosX(start+Math.max(0,(width-measure.x-104)*0.5));
        var failure:Dynamic=null;
        try ImGui.textUnformatted("Profiles")catch(e:Dynamic)failure=e;
        if(raised)ImGui.popFont();if(failure!=null)throw failure;
        ImGui.sameLine(0,12);ButtonArt.image(ButtonArt.index("LB"),glyph);
        ImGui.sameLine(0,3);ImGui.textDisabled("+");ImGui.sameLine(0,3);ButtonArt.image(ButtonArt.index("RB"),glyph);
        ImGui.sameLine(0,3);ImGui.textDisabled("+");ImGui.sameLine(0,3);ButtonArt.image(ButtonArt.index("A"),glyph);
        if(ImGui.isItemHovered())ImGui.setTooltip("Hold LB + RB, Then Press A To Focus Profiles");
        ImGui.setCursorPosX(start);ImGui.setCursorPosY(top+26);ImGui.dummy(zero);
    }
}
