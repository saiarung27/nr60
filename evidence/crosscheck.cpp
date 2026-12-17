// C++17 independent check, invoked in the directory with weights.txt and markers.txt.
// No polynomial, type enumeration or optimizer. Directly sum the features.
#include <algorithm>
#include <array>
#include <bitset>
#include <fstream>
#include <iostream>
#include <limits>
#include <map>
#include <set>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>
#include <tuple>
using namespace std;
using Integer = long long;
struct Row { int u, v, h; array<int,6> w; Integer scale; };
int wt(int x) { return int(bitset<16>(x).count()); }
int bit(int x, int i) { return (x >> i) & 1; }
int turn(int x) { return ((x & 255) << 8) | (x >> 8); }
void check(bool good, string msg) { if (!good) throw runtime_error(msg); }

// The matching sum for h=0,1,2, calculated one edge or edge pair at a time.
array<int,3> match(int s, int r, int used) {
    vector<pair<int,int>> edges;
    array<int,3> result{1,0,0};
    for (int i=0;i<8;i++) for (int j=0;j<i;j++) {
        int endpoints = (1<<i) | (1<<j);
        if (endpoints & used) continue;
        int m = (bit(s,i)-bit(s,j)) * (bit(r,i)-bit(r,j));
        if (m == 0) continue;
        result[1] += m;
        for (auto [other, v] : edges) if (!(endpoints & other)) result[2] += m*v;
        edges.push_back({endpoints,m});
    }
    return result;
}

vector<Row> read_terms() {
    ifstream in("weights.txt");
    vector<Row> rows;
    Row z{};
    while (in >> z.u) {
        in >> z.v >> z.h;
        for (int &w : z.w) in >> w;
        in >> z.scale;
        check(in.good() || (in.eof() && !in.fail()), "short row");
        check(z.u>=0 && z.v>=0 && z.h>=0 && z.h<=2 && !(z.u&1) &&
              z.u+z.v+2*z.h<=8 && z.scale>0 && z.scale<=100000, "invalid term");
        for (int w:z.w) check(-2<=w && w<=2,"coefficient out of range");
        rows.push_back(z);
    }
    check(in.eof() && rows.size()==47, "bad file");
    Row a = rows[0];
    check(a.scale==10000 && a.u+a.v+a.h==0, "wrong constant");
    for (int w:a.w) check(w==1, "wrong constant vector");
    return rows;
}

void upper(bool dump) {
    auto rows = read_terms();
    map<array<int,6>,pair<Integer,int>> summary;
    Integer diagonal=0, off=numeric_limits<Integer>::min(), total=0;
    cout << "Six diagonals:";
    // Permute pairs and complement both bits of any pair in BOTH words.
    // This sends the first word to x=(0,s) with k leading unequal pairs.
    // Each feature product is unchanged up to relabelling.
    for (int k=3;k<=8;k++) {
        int s=(1<<k)-1, x=s<<8;
        for (int r=0;r<256;r++) {
            const int l=wt(r);
            if (l<3) continue;
            int common=s&r, zero=(~(s|r))&255;
            array<Integer,256> coeff{};
            // Enumerate all actual index subsets, including the empty ones.
            for (int U=common;;U=(U-1)&common) {
                for (int V=zero;;V=(V-1)&zero) {
                    auto H=match(s,r,U|V);
                    for (const Row &q:rows) if (wt(U)==q.u && wt(V)==q.v)
                        coeff[U|V] += q.scale*q.w[k-3]*q.w[l-3]*H[q.h];
                    if (!V) break;
                }
                if (!U) break;
            }
            for (int t=0;t<256;t++) {
                int y=t | ((r^t)<<8);
                check(wt(y^turn(y))>=6, "bad self-distance");
                bool same=(y==x || y==turn(x));
                if (!same && (wt(y^x)<6 || wt(y^turn(x))<6)) continue;
                Integer score=0;
                for (int mask=0;mask<256;mask++)
                    score += (wt(mask&t)%2 ? -coeff[mask] : coeff[mask]);
                if (same) {
                    if (y==x) cout << " " << score;
                    diagonal=max(diagonal,score);
                } else {
                    ++total;
                    // For a consistency check only. These labels do not enter the score.
                    if (dump) {
                        array<int,6> key{wt(common),wt(s&~r),wt(r&~s),wt(zero),
                                         wt(t&common),wt(t&zero)};
                        auto &p=summary[key];
                        if (p.second) check(score==p.first,"inconsistent type");
                        p.first=score;
                        ++p.second;
                    }
                    off=max(off,score);
                }
            }
        }
    }
    cout << "\nCompatible comparisons: " << total << "\nLargest off-diagonal: " << off
         << "\nLargest diagonal: " << diagonal << "\n";
    check(off<=0 && diagonal<122*rows[0].scale && total>0, "invalid upper certificate");
    if (dump) {
        for (const auto &item:summary) {
            cout << "CASE";
            for (int i:item.first) cout << " " << i;
            cout << " " << item.second.first << " " << item.second.second << "\n";
        }
    }
}

// Independent lower check. Reading bits in printing order reverses the grid
// relative to the Python file, which is a 180-degree rotation of each marker.
void lower() {
    ifstream file("markers.txt");
    vector<string> words;
    unsigned int x;
    while (file >> hex >> x) {
        check(x<65536, "not a 16-bit word");
        string g=bitset<16>(x).to_string();
        for (int r=0;r<4;r++) {
            words.push_back(g);
            string next;
            for (int c=0;c<4;c++) for (int i=3;i>=0;i--) next += g.at(4*i+c);
            g=next;
        }
    }
    check(file.eof() && words.size()==240, "not 60 markers");
    map<int,int> counts;
    for (size_t i=0;i<words.size();i++) for (size_t j=0;j<i;j++) {
        int d=0;
        for (int p=0;p<16;p++) d+=words[i][p]!=words[j][p];
        ++counts[d];
    }
    check(counts.begin()->first==6, "bad lower witness");
    for (auto [d,n]:counts) cout << "Distance " << d << " pairs: " << n << "\n";
}
int main(int argc, char **argv) {
    try { upper(argc==2 && string(argv[1])=="--dump"); lower(); cout << "PASS\n"; }
    catch (const exception &e) { cerr << e.what() << "\n"; return 1; }
}
