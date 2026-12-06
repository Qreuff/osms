#include <iostream>
#include <vector>
#include <cstdlib>
using namespace std;

const int NUM = 16;

const int G[] = {1, 0, 0, 0, 0, 1, 1, 1};
const int GLEN = 8;
const int CRCLEN = GLEN - 1;

vector<int> crcDivide(vector<int> bits) {
    for (size_t i = 0; i + GLEN <= bits.size(); i++) {
        if (bits[i] == 1) {
            for (int j = 0; j < GLEN; j++) bits[i + j] ^= G[j];
        }
    }
    return vector<int>(bits.end() - CRCLEN, bits.end());
}

vector<int> calcCRC(const vector<int>& data) {
    vector<int> padded = data;
    for (int i = 0; i < CRCLEN; i++) padded.push_back(0);
    return crcDivide(padded);
}

bool hasError(const vector<int>& packet) {
    vector<int> r = crcDivide(packet);
    for (int v : r) if (v == 1) return true;
    return false;
}

void printBits(const char* name, const vector<int>& v) {
    cout << name;
    for (int b : v) cout << b;
    cout << endl;
}

vector<int> runTest(int N) {
    vector<int> data;
    for (int i = 0; i < N; i++) data.push_back(rand() % 2);

    vector<int> crc = calcCRC(data);
    vector<int> packet = data;
    packet.insert(packet.end(), crc.begin(), crc.end());

    cout << "длина пакета данных N = " << N << " бит" << endl;
    printBits("данные: ", data);
    printBits("CRC: ", crc);
    printBits("данные + crc: ", packet);

    cout << "прием без искажений: "
         << (hasError(packet) ? "ОШИБКА" : "ошибок нет") << endl;

    vector<int> bad = packet;
    bad[5] ^= 1;
    cout << "прием с искаженным: "
         << (hasError(bad) ? "ОШИБКА" : "ошибок нет") << endl;

    return packet;
}

int main() {
    srand(NUM);

    cout << "***G = x**7 + x**2 + x + 1" << endl;

    cout << "\n***1-3 N = 20 + " << NUM << endl;
    runTest(20 + NUM);

    cout << "\n***4 N = 250" << endl;
    vector<int> packet = runTest(250);

    cout << "\n***5" << endl;
    int detected = 0, notDetected = 0;
    for (size_t i = 0; i < packet.size(); i++) {
        vector<int> bad = packet;
        bad[i] ^= 1;
        if (hasError(bad)) detected++;
        else notDetected++;
    }
    cout << "кол-во проверок: " << packet.size() << endl;
    cout << "ошибка найдена: " << detected << " раз" << endl;
    cout << "ошибка не найдена: " << notDetected << " раз" << endl;
    return 0;
}