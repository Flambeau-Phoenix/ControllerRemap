package controllerremap;

/** Persistent, contextual hints; strings are retained rather than built during draw. */
class ControllerLegend {
    public static var common(default,null)="LB / RB: Previous / Next Category | R: Scrollbar Control | X / Y: Next / Previous Section";
    static var panelShortcuts="LB / RB Or Y / X: Previous / Next Section | R: Scrollbar Control";
    static var ordinary="L: Navigate Items | A: Choose / Listen | B: Back";
    static var rows:Map<String,Array<String>>;
    static var conflictRows:Map<String,String>;
    static var prepared:Array<String>;
    static var focused="@choose";
    public static var profilesPanel=false;
    public static function init():Void {
        if(rows!=null)return;
        rows=new Map();conflictRows=new Map();prepared=[];
        hint("@choose","Choose");hint("@category","Choose Category");hint("@binding","Edit Binding");
        hint("@button","Choose Button");hint("@hold","Choose Hold");hint("@profile","Choose Profile");
        hint("@search","Edit Search");hint("@swapTarget","Choose Swap Target");hint("@inspect","Inspect Button");
        hint("@manage","Open Profile Menu");hint("@share","Open Import / Export");hint("@copy","Copy Profile");hint("@delete","Delete Profile");
        hint("More##profileMenu","Open Profile Menu");hint("Import / Export##profileShare","Open Import / Export");
        hint("Delete##confirmDelete","Confirm Delete");
        hint("@toggleSwap","Toggle A / B Swap");hint("@toggleNative","Toggle Native Overrides");
        hint("Profiles##headerProfiles","Open Profiles");hint("Listen##capture","Listen");
        hint("Load###quickLoad","Load Profile");hint("Confirm Load###quickLoad","Confirm Load");
        hint("Save###quickSave","Save Profile");hint("Confirm Save###quickSave","Confirm Save");
        hint("New##quickNew","New Profile");hint("Rename##quickRename","Rename Profile");
        hint("Erase###quickErase","Erase Profile");hint("Confirm Erase###quickErase","Confirm Erase");
        hint("Import##quickImport","Import Profile");hint("Export##quickExport","Export Profile");
        hint("Apply Name##nameApply","Apply Name");hint("Create##nameApply","Create Profile");
        hint("Cancel##nameCancel","Cancel");hint("Cancel##profileConfirm","Cancel");
        hint("Reset All###restore","Reset All");hint("Confirm Reset?###restore","Confirm Reset");hint("Cancel##restore","Cancel Reset");
        hint("Swap Bindings##exchange","Swap Bindings");hint("x##remove","Remove Button");hint("+ Add Button","Add Button");
        hint("Reset Binding###reset","Reset Binding");hint("Confirm Reset?###reset","Confirm Reset");
        hint("Retry Apply","Retry Apply");hint("Remove Mode Hold##direct","Remove Mode Hold");
        hint("Clear##filter","Clear Search");hint("Cancel Listening##cancelCapture","Cancel Listening");
        hint("Cancel##conflict","Cancel");hint("Swap##conflict","Swap Bindings");hint("Confirm Move##conflict","Confirm Move");
    }
    static function hint(key:String,verb:String):Void {
        var lines=["L: Navigate Items | A: "+verb+" | B: Back To Categories","L: Navigate Items | A: "+verb+" | B: Back To Keymap","L: Navigate Items | A: "+verb+" | B: Close Profiles","L: Navigate Items | A: "+verb+" | B: Back"];
        rows.set(key,lines);for(line in lines)prepared.push(line);
        var conflict="L: Navigate Items | A: "+verb+" | B: Cancel";conflictRows.set(key,conflict);prepared.push(conflict);
    }
    public static function allRows():Array<String> {init();return prepared;}
    public static function beginFrame(section:Int,panel:Bool=false):Void {
        profilesPanel=panel;if(panel)return;
        focused=section==EditorFocus.FILTERS?"@category":(section==EditorFocus.ACTIONS?"@binding":(section==EditorFocus.CONTROLLER?"@inspect":"@choose"));
    }
    public static function focus(label:String):Void {if(rows!=null&&rows.exists(label))focused=label;}
    public static function text(section:Int,listening:Bool,conflict:Bool,popup:Bool):String {
        if(listening)return "Listening | Press One Button To Bind | B Is Bindable";
        if(conflict)return conflictRows!=null&&conflictRows.exists(focused)?conflictRows.get(focused):"L: Navigate Items | A: Choose | B: Cancel";
        if(popup)return rows!=null?rows.get(focused)[3]:"L: Navigate Items | A: Choose | B: Back";
        if(rows==null)return ordinary;
        var back=profilesPanel?2:(section==EditorFocus.ACTIONS||section==EditorFocus.OPTIONS||section==EditorFocus.WINDOW?0:1);
        return rows.get(focused)[back];
    }
    public static function footer(listening:Bool,popup:Bool,section:Int=EditorFocus.ACTIONS):String {
        if(listening)return "Esc: Cancel Listening | F10: Close";
        if(popup)return "R: Scrollbar Control | F10: Close | Alt: Mouse";
        return section==EditorFocus.ACTIONS||section==EditorFocus.FILTERS?common:panelShortcuts;
    }
}
