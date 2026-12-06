#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

const int NUM = 16;
const int N = 31;

vector<int> gold(int xv, int yv, int len) {
    int x[5], y[5];
    for (int i = 0; i < 5; i++) {
        x[i] = (xv >> (4 - i)) & 1;
        y[i] = (yv >> (4 - i)) & 1;
    }

    vector<int> out;
    
    for (int n = 0; n < len; n++) {
        out.push_back(x[4] ^ y[4]);
        int fx = x[3] ^ x[4];
        int fy = y[1] ^ y[4];
        for (int i = 4; i > 0; i--) { x[i] = x[i - 1]; y[i] = y[i - 1]; }
        x[0] = fx;
        y[0] = fy;
    }
    return out;
}

int corrSum(const vector<int>& a, const vector<int>& b) {
    int s = 0;
    for (size_t i = 0; i < a.size(); i++) s += (a[i] == b[i]) ? 1 : -1;
    return s;
}

vector<int> shiftRight(const vector<int>& a, int k) {
    int n = a.size();
    vector<int> b(n);
    for (int i = 0; i < n; i++) b[i] = a[(i - k + n) % n];
    return b;
}

void printSeq(const char* name, const vector<int>& s) {
    cout << name;
    for (int v : s) cout << v;
    cout << endl;
}

void checkBalance(const vector<int>& s) {
    int ones = 0;
    for (int v : s) ones += v;
    int zeros = (int)s.size() - ones;
    cout << "\n1) сбалансированность\n";
    cout << "единиц: " << ones << ", нулей: " << zeros << ", разница: " << abs(ones - zeros) << endl;
    cout << (abs(ones - zeros) <= 1 ? "свойство выполняется" : "свойство не выполняется") << endl;
}

void checkRuns(const vector<int>& s) {
    int n = s.size();
    vector<int> cnt(n + 1, 0);
    int len = 1, total = 0;
    for (int i = 1; i <= n; i++) {
        if (i < n && s[i] == s[i - 1]) len++;
        else { cnt[len]++; total++; len = 1; }
    }
    cout << "\n2) цикличность\n";
    cout << "всего серий: " << total << endl;
    cout << "длина   | кол-во |    доля   | идеальная доля\n";
    for (int l = 1; l <= n; l++) {
        if (cnt[l] == 0) continue;
        cout << l << "\t| " << cnt[l] << "\t | "
             << (double)cnt[l] / total << " | 1/" << (1 << l) << endl;
    }
}

void checkCorr(const vector<int>& s) {
    int n = s.size();
    int peak = corrSum(s, s);
    int mx = -n, mn = n;
    for (int k = 1; k < n; k++) {
        int v = corrSum(s, shiftRight(s, k));
        mx = max(mx, v);
        mn = min(mn, v);
    }
    cout << "\n3) корреляция\n";
    cout << "R(0) = " << peak << "/" << n << " = " << (double)peak / n << endl;
    cout << "остальные сдвиги: от " << mn << "/" << n << " до " << mx << "/" << n << endl;
    cout << "максимальный боковой выброс = " << (double)max(abs(mn), abs(mx)) / n << endl;
}

int main() {
    int x = NUM & 31;
    int y = (NUM + 7) & 31;
    vector<int> g1 = gold(x, y, N);
    printSeq("последовательность Голда: ", g1);
    checkBalance(g1);
    checkRuns(g1);
    checkCorr(g1);

    cout << "\nсдвиг   | первые| сумма | aвтокорреляция\n";
    cout << string(8, ' ') << "| 3 бита|" << string(7, ' ') << "|" << endl;
    for (int k = 0; k < N; k++) {
        vector<int> sh = shiftRight(g1, k);
        int s = corrSum(g1, sh);
        cout << k << "\t| " << sh[0] << " " << sh[1] << " " << sh[2] << "\t| " << s << "\t| " << s << "/" << N << " = " << (double)s / N << endl;
    }

    int x2 = (x + 1) & 31;
    int y2 = (y - 5) & 31;
    vector<int> g2 = gold(x2, y2, N);
    printSeq("\nвторая последовательность:  ", g2);

    int c = corrSum(g1, g2);
    cout << "взаимная корреляция = " << c << "/" << N << " = " << (double)c / N << endl;
    return 0;
}