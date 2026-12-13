package controllerremap;

import imgui.ImGui;
import imgui.Structs.ImVec2;
import controllerremap.ui.ThemePalette;

private typedef PromptPart={text:String,icon:Int};
private typedef PromptGroup={text:String,parts:Array<PromptPart>,stacked:Bool,description:String};

/** Each controller/function pair stays together, separated by a visible vertical rule. */
class ControllerPrompts {
    static var lines:Map<String,Array<PromptGroup>>;
    static var iconSize:ImVec2;static var available:ImVec2;static var measure:ImVec2;
    static var ruleStart:ImVec2;static var ruleEnd:ImVec2;static var rowOrigin:ImVec2;
    static var groupOrigin:ImVec2;static var zero:ImVec2;
    public static function init():Void {
        lines=new Map();iconSize=ImGui.vec2(18,18);available=ImGui.vec2(0,0);measure=ImGui.vec2(0,0);
        ruleStart=ImGui.vec2(0,0);ruleEnd=ImGui.vec2(0,0);rowOrigin=ImGui.vec2(0,0);
        groupOrigin=ImGui.vec2(0,0);zero=ImGui.vec2(0,0);
        for(section in 0...7)prepare(ControllerLegend.text(section,false,false,false));
        prepare(ControllerLegend.text(0,true,false,false));prepare(ControllerLegend.text(0,false,true,false));prepare(ControllerLegend.text(0,false,false,true));
        for(section in 0...7)for(listening in [false,true])for(popup in [false,true])prepare(ControllerLegend.footer(listening,popup,section));
        for(line in ControllerLegend.allRows())prepare(line);
    }
    static function prepare(text:String):Void {
        if(lines.exists(text))return;
        var groups:Array<PromptGroup>=[];
        for(label in text.split(" | ")){
            var parts:Array<PromptPart>=[],pattern=~/\b(D-pad|LT|RT|LB|RB|RS|L|R|X|Y|A|B)\b/,offset=0;
            while(pattern.matchSub(label,offset)){
                var match=pattern.matchedPos();
                if(match.pos>offset)parts.push({text:label.substring(offset,match.pos),icon:-1});
                var key=pattern.matched(1);parts.push({text:key,icon:ButtonArt.index(key)});
                offset=match.pos+match.len;
            }
            if(offset<label.length)parts.push({text:label.substr(offset),icon:-1});
            var stacked=StringTools.startsWith(label,"LB / RB Or Y / X:");
            groups.push({text:label,parts:parts,stacked:stacked,description:stacked?label.substr(label.indexOf(":")+2):""});
        }
        lines.set(text,groups);
    }
    public static function draw(text:String):Void {
        var groups=lines.get(text);
        if(groups==null){note(text);return;}
        render(groups,null);
    }
    public static function drawLegend(first:String,second:String):Void {
        var groups=lines.get(first),more=lines.get(second);
        if(groups==null||more==null){note(first);note(second);return;}
        render(groups,more);
    }
    static function render(first:Array<PromptGroup>,second:Array<PromptGroup>):Void {
        ImGui.getContentRegionAvail(available);var width=available.x;
        var startX=ImGui.getCursorPosX(),startY=ImGui.getCursorPosY(),rowY=startY,used:Float=0,rowHeight:Float=20;
        ImGui.getCursorScreenPos(rowOrigin);var screenY=rowOrigin.y;
        var artwork=ButtonArt.texture!=(0:hl.I64);
        for(pass in 0...2){
          var groups=pass==0?first:second;if(groups==null)continue;
          for(group in groups){
            var groupWidth:Float=0;
            if(group.stacked){ImGui.calcTextSize(group.description,false,-1,measure);groupWidth=54+measure.x;}
            else if(artwork)for(part in group.parts){ImGui.calcTextSize(part.text,false,-1,measure);groupWidth+=part.icon>=0?iconSize.x:measure.x;}
            else {ImGui.calcTextSize(group.text,false,-1,measure);groupWidth=measure.x;}
            if(used>0&&used+17+groupWidth>width){rowY+=rowHeight+4;used=0;rowHeight=20;}
            if(used>0){
                ruleStart.x=rowOrigin.x+used+8;ruleStart.y=screenY+(rowY-startY)+1;
                ruleEnd.x=ruleStart.x;ruleEnd.y=ruleStart.y+18;
                ImGui.ImDrawList_AddLine(ImGui.getWindowDrawList(),ruleStart,ruleEnd,ImGui.getColorU32_Vec4(ThemePalette.current().accent),1);
                used+=17;
            }
            ImGui.setCursorPosX(startX+used);ImGui.setCursorPosY(rowY);
            ImGui.beginGroup();var failure:Dynamic=null;
            try {
                if(group.stacked){
                    ImGui.getCursorPos(groupOrigin);ImGui.beginGroup();
                    var pairFailure:Dynamic=null;
                    try {pair("LB","RB",artwork);pair("Y","X",artwork);}catch(e:Dynamic)pairFailure=e;
                    ImGui.endGroup();if(pairFailure!=null)throw pairFailure;
                    ImGui.sameLine(0,6);ImGui.setCursorPosY(groupOrigin.y+11);ImGui.textDisabled(group.description);
                }else if(artwork){
                    var start=true;
                    for(part in group.parts){
                        if(!start)ImGui.sameLine(0,0);
                        if(part.icon>=0)ButtonArt.image(part.icon,iconSize);else ImGui.textDisabled(part.text);
                        start=false;
                    }
                }else ImGui.textDisabled(group.text);
            }catch(e:Dynamic)failure=e;
            ImGui.endGroup();if(failure!=null)throw failure;
            used+=groupWidth;rowHeight=Math.max(rowHeight,group.stacked?40:20);
          }
        }
        ImGui.setCursorPosX(startX);ImGui.setCursorPosY(rowY+rowHeight);ImGui.dummy(zero);
    }
    static function pair(left:String,right:String,artwork:Bool):Void {
        if(artwork)ButtonArt.image(ButtonArt.index(left),iconSize);else ImGui.textDisabled(left);
        ImGui.sameLine(0,2);ImGui.textDisabled("/");ImGui.sameLine(0,2);
        if(artwork)ButtonArt.image(ButtonArt.index(right),iconSize);else ImGui.textDisabled(right);
    }
    static function note(text:String):Void {
        ImGui.pushTextWrapPos(0);var failure:Dynamic=null;
        try ImGui.textDisabled(text)catch(e:Dynamic)failure=e;
        ImGui.popTextWrapPos();if(failure!=null)throw failure;
    }
}
