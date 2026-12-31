// Independent full graph search. No mask reduction or externally supplied graph.
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <vector>
using Orbit = std::array<unsigned, 8>;
constexpr int count = 2172;
struct Set {
    std::array<std::uint64_t, (count + 63)/64> data{};
    void add(int i) { data[i/64] |= std::uint64_t(1) << (i%64); }
    void remove(int i) { data[i/64] &= ~(std::uint64_t(1) << (i%64)); }
    int first() const {
        for (unsigned i=0; i<data.size(); ++i)
            if (data[i]) return 64*i + __builtin_ctzll(data[i]);
        return -1;
    }
    Set intersect(const Set &b, bool invert=false) const {
        Set out;
        for (unsigned i=0; i<data.size(); ++i)
            out.data[i] = data[i] & (invert ? ~b.data[i] : b.data[i]);
        return out;
    }
};
std::array<Set, count> adj;
unsigned long long nodes = 0;
bool possible(Set choices, int goal) {
    ++nodes;
    if (!goal) return true;
    Set left = choices;
    std::vector<Set> colors;
    while (left.first() >= 0) {
        Set pool = left, group;
        for (int i; (i=pool.first()) >= 0;) {
            group.add(i);
            left.remove(i);
            pool.remove(i);
            pool = pool.intersect(adj[i], true);
        }
        colors.push_back(group);
    }
    while (int(colors.size()) >= goal) {
        auto group = colors.back();
        colors.pop_back();
        for (int i; (i=group.first()) >= 0;) {
            group.remove(i);
            choices.remove(i);
            if (possible(choices.intersect(adj[i]), goal-1)) return true;
        }
    }
    return false;
}
Orbit views(unsigned x) {
    Orbit o{};
    for (int i=0; i<16; ++i) if ((x>>i)&1) {
        int r=i/4, c=i%4;
        for (int j=0; j<4; ++j) {
            o[j] |= 1U << (4*r+c);
            o[j+4] |= 1U << (4*r+3-c);
            int tmp=r; r=c; c=3-tmp;
        }
    }
    return o;
}
int main() {
    std::vector<Orbit> v;
    for (unsigned x=0; x<65536; ++x) {
        auto o=views(x);
        bool accept=true;
        for (int i=1; i<8; ++i)
            if (o[i]<=x || __builtin_popcount(o[i]^x)<6) accept=false;
        if (accept) v.push_back(o);
    }
    if (v.size()!=count) throw std::runtime_error("wrong orbit count");
    Set all;
    for (int i=0; i<count; ++i) {
        all.add(i);
        for (int j=0; j<i; ++j) {
            bool ok=true;
            for (auto x:v[i]) for (auto y:v[j])
                if (__builtin_popcount(x^y)<6) ok=false;
            if (ok) { adj[i].add(j); adj[j].add(i); }
        }
    }
    if (possible(all,23)) throw std::runtime_error("23-clique exists");
    std::cout << "FULL MIRROR GRAPH PASS, nodes " << nodes << '\n';
}
