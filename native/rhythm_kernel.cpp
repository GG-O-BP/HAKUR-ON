// SPDX-License-Identifier: MPL-2.0
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/godot.hpp>
#include <array>
#include <cmath>
#include <string>
#include <vector>
#include <algorithm>

using namespace godot;
namespace {
constexpr int N=19;
using Position = std::array<int,N*N>;
enum Gesture { TAP, BOTH, HOLD, DRAG, FLICK };
struct Note {
    int sq, color;
    Gesture type;
    double begin, beat;
    PackedInt32Array removed; // indices of stones, not squares: ko can reuse a point
    int state=0, finger=-1, grade=3;
    double error=0, trace=0, angle=0, speed=0;
};
std::vector<int> neighbors(int p) {
    std::vector<int> ns;
    if (p%N) ns.push_back(p-1);
    if (p%N<N-1) ns.push_back(p+1);
    if (p>=N) ns.push_back(p-N);
    if (p<N*N-N) ns.push_back(p+N);
    return ns;
}
// Empty result means the chain has at least one liberty.
std::vector<int> dead(const Position &b,int p) {
    std::array<bool,N*N> visited{};
    std::vector<int> q{p};
    visited[p]=true;
    for (size_t k=0;k<q.size();k++)
        for (int v: neighbors(q[k])) {
            if (!b[v]) return {};
            if (!visited[v] && b[v]==b[p]) {
                q.push_back(v);
                visited[v]=true;
            }
        }
    return q;
}
}
class RhythmKernel: public RefCounted {
    GDCLASS(RhythmKernel,RefCounted)
    std::vector<Note> notes;
    int head=0;
    bool replay=false;
    double window=.160;
    int judge(double e) const {
        e=std::abs(e)/window;
        return e<=.34 ? 0 : e<=.67 ? 1 : e<=1.000001 ? 2 : 3;
    }
    void finish(Note &m,double t) {
        if (m.type==DRAG && m.trace<.80) return;
        m.state=2;
        if (m.type==DRAG && std::abs(t-m.beat)>std::abs(m.error)) m.error=t-m.beat;
        m.grade=judge(m.error);
    }
protected:
    static void _bind_methods() {
        ClassDB::bind_method(D_METHOD("load_record","sgf","chart"),&RhythmKernel::load_record);
        ClassDB::bind_method(D_METHOD("restart","first","automatic","strict"),&RhythmKernel::restart);
        ClassDB::bind_method(D_METHOD("press","index","pointer","time"),&RhythmKernel::press);
        ClassDB::bind_method(D_METHOD("drag","pointer","progress","deviation","time"),&RhythmKernel::drag);
        ClassDB::bind_method(D_METHOD("flick","pointer","forward","lateral","time"),&RhythmKernel::flick);
        ClassDB::bind_method(D_METHOD("release","pointer","time"),&RhythmKernel::release);
        ClassDB::bind_method(D_METHOD("advance","time"),&RhythmKernel::advance);
        ClassDB::bind_method(D_METHOD("status","index"),&RhythmKernel::status);
        ClassDB::bind_method(D_METHOD("captures","index"),&RhythmKernel::captures);
        ClassDB::bind_method(D_METHOD("next"),&RhythmKernel::next);
    }
public:
    // Stage loader for a linear 19x19 record. Reject branches, passes and setup edits.
    String load_record(String sgf,Array chart) {
        notes.clear();
        Position board{},owner{},previous{};
        std::string src=sgf.utf8().get_data();
        bool prop=false;
        int trees=0;
        for(size_t k=0;k<src.size();k++){
            if(prop){if(src[k]=='\\') k++; else if(src[k]==']') prop=false; continue;}
            if(src[k]=='['){prop=true;continue;}
            if(src[k]=='(' && ++trees>1) return "Unexpected SGF variation";
            if(src.compare(k,3,"AB[")==0||src.compare(k,3,"AW[")==0||src.compare(k,3,"AE[")==0) return "Setup edits unsupported";
            if(src[k]!=';' || k+2>=src.size() || (src[k+1]!='B'&&src[k+1]!='W')) continue;
            int i=int(notes.size()), c=(src[k+1]=='B')?1:-1;
            if(k+5>=src.size()||src[k+2]!='['||src[k+5]!=']'||i>=chart.size()) return "Invalid SGF move";
            int x=src[k+3]-'a',y=src[k+4]-'a',sq=y*N+x;
            Dictionary row=chart[i];
            if(x<0||x>=N||y<0||y>=N||board[sq]!=0||c!=(i%2?-1:1)||
               x!=int(row["x"])||y!=int(row["y"])||int(row["n"])!=i+1||
               String(row["side"])!=(c==1?"B":"W")) return "Record mismatch "+String::num_int64(i+1);
            String kind=row["kind"];
            if(kind!="flick"&&kind!="slide"&&kind!="tap"&&kind!="chord"&&kind!="hold")return "Unknown note";
            Gesture type=kind=="flick"?FLICK:kind=="slide"?DRAG:kind=="hold"?HOLD:kind=="chord"?BOTH:TAP;
            Note m{sq,c,type,double(row["start"]),double(row["time"]),{}};
            if(!std::isfinite(m.begin)||!std::isfinite(m.beat)||m.begin<0||m.begin>m.beat||
               (i && m.begin<notes.back().beat)||((type>=HOLD)!=(m.begin<m.beat)))return "Invalid timing";
            Position before=board;
            board[sq]=c;owner[sq]=i;
            for(int nb:neighbors(sq)) if(board[nb]==-c)
                for(int p:dead(board,nb)){m.removed.push_back(owner[p]);board[p]=0;}
            if(!dead(board,sq).empty() || board==previous || m.removed.size()!=int(row["captures"]))
                return "Invalid liberties, ko or captures at "+String::num_int64(i+1);
            previous=before;
            notes.push_back(m);
        }
        if(notes.empty() || int(notes.size())!=chart.size() || prop || trees!=1)return "Incomplete SGF";
        for(int i=0;i<chart.size();i++) {
            int peers=(i>0&&notes[i-1].beat==notes[i].beat)+(i+1<chart.size()&&notes[i+1].beat==notes[i].beat);
            if(peers!=(notes[i].type==BOTH))return "Unpaired chord";
        }
        restart(0,false,false);
        return "";
    }
    void restart(int first,bool automatic,bool strict) {
        head=std::clamp(first,0,(int)notes.size());
        replay=automatic;window=strict?.105:.160;
        for(auto &m:notes){m.state=0;m.finger=-1;m.trace=0;m.error=0;m.angle=0;m.speed=0;m.grade=3;}
    }
    // Accept input out of order within a chord, commit strictly in SGF order.
    bool press(int index,int pointer,double time){
        if(replay||index<head||index>=int(notes.size())||pointer<0)return false;
        auto &m=notes[index];
        if(m.state || judge(time-m.begin)==3)return false;
        for(int j=head;j<std::min(head+5,(int)notes.size());j++)
            if(notes[j].state==1&&notes[j].finger==pointer)return false;
        m.finger=pointer;m.error=time-m.begin;m.state=1;
        if(m.type<=BOTH)finish(m,time);
        return true;
    }
    void drag(int pointer,double progress,double deviation,double time){
        for(int j=head;j<std::min(head+5,(int)notes.size());j++){
            auto &m=notes[j];
            if(m.state!=1||m.finger!=pointer||m.type!=DRAG)continue;
            if(std::abs(deviation)>.55 || progress>1.45){m.trace=0;continue;}
            m.trace=std::clamp(progress,0.,1.);
            // Entering the target before its beat arms it. Only release or the
            // beat itself should determine timing, not the edge of the target.
            if(progress>=.80 && time>=m.beat)finish(m,time);
        }
    }
    // Axes are frozen at touch-down so a camera bank cannot change the angle.
    int flick(int pointer,double forward,double lateral,double time) {
        for(int j=head;j<std::min(head+5,(int)notes.size());j++){
            auto &m=notes[j];
            if(m.state!=1||m.finger!=pointer||m.type!=FLICK)continue;
            const double dt=time-(m.begin+m.error);
            const double distance=std::hypot(forward,lateral);
            m.angle=std::atan2(lateral,forward)*57.29577951308232;
            m.speed=distance/std::max(dt,1./120.);
            m.state=2;
            m.grade=3;
            if(!std::isfinite(distance)||!std::isfinite(dt)||dt<0||dt>.180001||
               time>m.beat-.025||distance<38.0||distance>144.0||m.speed<385.) return 3;
            double angle=std::abs(m.angle)*(window<.12?1.5:1.);
            int aim=angle<=6.00001?0:angle<=12.00001?1:angle<=22.00001?2:3;
            m.grade=std::max(judge(m.error),aim);
            return m.grade;
        }
        return -1;
    }
    void release(int pointer,double time){
        for(int j=head;j<std::min(head+5,(int)notes.size());j++){
            auto &m=notes[j];
            if(m.state!=1||m.finger!=pointer)continue;
            if(m.type!=FLICK && time>=m.beat-.075 && time<=m.beat+window)finish(m,time);
            if(m.state==1){m.state=2;m.grade=3;}
        }
    }
    Array advance(double time){
        Array out;
        while(head<int(notes.size())){
            auto &m=notes[head];
            if(replay && time>=m.begin)m.state=1;
            if(time<m.beat)break;
            if(replay){m.state=2;m.grade=0;}
            if(m.state==1 && (m.type==HOLD || m.type==DRAG))finish(m,m.beat);
            if(m.state!=2 && time<=((m.state==0)?m.begin:m.beat)+window)break;
            Dictionary ev;ev["index"]=head++;ev["grade"]=m.grade;
            ev["ms"]=int(std::round(1000*m.error));ev["removed"]=m.removed;
            if(m.type==FLICK){ev["angle"]=m.angle;ev["speed"]=m.speed;}
            out.push_back(ev);m.state=3;
        }
        return out;
    }
    int status(int i)const{return i>=0&&i<int(notes.size())?notes[i].state:-1;}
    int next()const{return head;}
    PackedInt32Array captures(int i)const{
        return i>=0&&i<int(notes.size())?notes[i].removed:PackedInt32Array();
    }
};
void start_kernel(ModuleInitializationLevel level){
    if(level==MODULE_INITIALIZATION_LEVEL_SCENE){GDREGISTER_CLASS(RhythmKernel);}
}
void end_kernel(ModuleInitializationLevel){}
extern "C" GDExtensionBool GDE_EXPORT rhythm_init(GDExtensionInterfaceGetProcAddress proc,
    GDExtensionClassLibraryPtr library,GDExtensionInitialization *init){
    GDExtensionBinding::InitObject obj(proc,library,init);
    obj.register_initializer(start_kernel);obj.register_terminator(end_kernel);
    obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
    return obj.init();
}
