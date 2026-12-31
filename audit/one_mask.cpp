#include <array>
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <vector>
#include <stdexcept>
using namespace std;
using Word = unsigned;
array<Word,2> H;
int rot(int x) {
    int y=0;
    for(int j=0;j<16;j++) if((x>>j)&1) y |= 1<<(4*(j%4)+3-j/4);
    return y;
}
using Orbit=vector<Word>;
vector<Orbit> parts;
vector<int> chosen;
constexpr int sizeLimit=16384;
struct Set {
    uint64_t a[sizeLimit/64]{};
    int first() const {
        for(int i=0;i<sizeLimit/64;i++) if(a[i]) return 64*i+__builtin_ctzll(a[i]);
        return -1;
    }
    void add(int i) { a[i/64]|=uint64_t(1)<<(i%64); }
    void remove(int i) { a[i/64]&=~(uint64_t(1)<<(i%64)); }
    void restrictTo(const Set& b,bool complement=false) {
        for(int i=0;i<sizeLimit/64;i++) a[i]&=complement ? ~b.a[i] : b.a[i];
    }
};
Set adj[sizeLimit];
void search(Set choices,int remaining) {
    if(!remaining) {
        for(auto i:chosen) for(auto x:parts[i]) for(auto h:H) cout<<(x^h)<<' ';
        cout<<'\n';
        return;
    }
    Set todo=choices;
    int score=0;
    vector<pair<int,int>> order;
    while(todo.first()>=0) {
        Set avail=todo;
        int weight=0;
        for(int i; (i=avail.first())>=0;) {
            weight=max(weight,int(parts[i].size()));
            order.emplace_back(i,score+weight);
            todo.remove(i);
            avail.remove(i);
            avail.restrictTo(adj[i],true);
        }
        score+=weight;
    }
    while(!order.empty() && order.back().second>=remaining) {
        int i=order.back().first;
        order.pop_back();
        choices.remove(i);
        if(int(parts[i].size())>remaining) continue;
        Set child=choices;
        child.restrictTo(adj[i]);
        chosen.push_back(i);
        search(child,remaining-int(parts[i].size()));
        chosen.pop_back();
    }
}
int main(){
    while(cin>>H[0]>>H[1]){
        bool seen[65536]{}, near[65536]{};
        for(Word x=0;x<65536;x++) for(auto h:H)
            if(__builtin_popcount(x^h)<6) near[x]=true;
        parts.clear();
        for(Word x=0;x<65536;x++) if(!seen[x]){
            Orbit part;
            bool ok=true;
            for(Word y=x;!seen[y];y=rot(y)){
                for(auto h:H){
                    int z=y^h;
                    seen[z]=true;
                    if(rot(rot(z))==z) ok=false;
                }
                for(auto z:part) if(near[z^y]) ok=false;
                part.push_back(y);
            }
            if(ok) parts.push_back(part);
        }
        int n=parts.size();
        if(n>sizeLimit) throw runtime_error("capacity exceeded");
        Set all;
        for(int i=0;i<n;i++){
            adj[i]=Set{};
            all.add(i);
            for(int j=0;j<i;j++){
                bool ok=true;
                for(auto y:parts[j]) if(near[parts[i][0]^y]) ok=false;
                if(ok){adj[i].add(j);adj[j].add(i);}
            }
        }
        cerr<<H[1]<<" "<<n<<endl;
        // Order vertex orbits by their four cycle types, sorted separately inside and outside H.
        vector<pair<int,int>> keyed;
        for(int i=0;i<n;i++){
            int x=parts[i][0],a[4]={},b[4]={},k=0,l=0;
            for(int j:{0,1,2,5}){
                int w=0,y=1<<j;
                for(int s=0;s<4;s++){ w+=bool(y&x);y=rot(y); }
                int t=w==2?(bool((1<<j)&x)==bool(rot(rot(1<<j))&x)?3:2):min(w,4-w);
                if((1<<j)&H[1])a[k++]=t;else b[l++]=t;
            }
            sort(a,a+k);sort(b,b+l);
            int key=0;
            for(int j=0;j<k;j++)key=key*4+a[j];
            for(int j=0;j<l;j++)key=key*4+b[j];
            keyed.push_back({key,i});
        }
        sort(keyed.begin(),keyed.end());
        for(int p=0;p<n;p++){
            int i=keyed[p].second;
            if(p==0||keyed[p].first!=keyed[p-1].first){
                cerr<<"start "<<p<<" "<<keyed[p].first<<endl;
                Set next=all;
                next.restrictTo(adj[i]);
                chosen.push_back(i);
                search(next,120-int(parts[i].size()));
                chosen.pop_back();
            }
            if(p+1==n||keyed[p].first!=keyed[p+1].first){
                for(int j=p;j>=0&&keyed[j].first==keyed[p].first;j--)all.remove(keyed[j].second);
            }
        }
    }
}
