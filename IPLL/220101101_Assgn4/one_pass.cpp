#include<bits/stdc++.h>
using namespace std;
#ifndef assembler
#define assembler
int LOCCTR = 0, programLength = 0, startAdd = 0, lengthcalc(string& s);
map<string, int> SYMTAB; 
map<string, string> OPTAB; 
vector<string> op{"ADD","AND","COMP","DIV","J","JEQ","JGT","JLT","JSUB","LDA","LDCH","LDL","LDX","MUL","OR","RD","RSUB","STA","STCH","STL","STSW","STX","SUB","TD","TIX","WD"}, opc{"18","40","28","24","3C","30","34","38","48","00","50","08","04","20","44","D8","4C","0C","54","14","E8","10","1C","E0","2C","DC"}, splitLine(int index, string& info);
string objcalc(string operand);
#endif

void addBeginning(string& s, int size, char waste) {
    reverse(s.begin(), s.end());
    while(s.size() < size) s.push_back(waste);
    reverse(s.begin(), s.end());
    return;
}

int hexInteger(string operand) {
    int finale = 0, expo = 1;
    for(int i = operand.size() - 1; i >= 0; i--) {
        if(operand[i] >= 'A' && operand[i] <= 'F') finale += (expo * (operand[i] - 'A' + 10));
        else finale += (expo * (operand[i] - '0'));
        expo = expo * 16;
    }
    return finale;
}

int stringInteger(string& s) {
    int finale = 0, expo = 1;
    for(int i = s.size() - 1; i >= 0; --i) {
        finale = finale + (expo * (s[i] - '0'));
        expo = expo * 10;
    }
    return finale;
}

string integerHex(int n) {
    string finale = "";
    while(n) {
        int rem = n % 16;
        if(rem > 9) finale = finale + (char(rem + 'A' - 10));
        else finale += (rem + '0');
        n = n / 16;
    }
    reverse(finale.begin(), finale.end());
    return finale;
}

void checker(){
    ifstream input("input.txt");
    ofstream intermediate("intermediate.txt");
    ofstream symtab("symtab.txt");
    string info;
    while(getline(input, info)) {
        string label, opcode, operand;
        vector<string> ans = splitLine(0, info);
        label = ans[0];
        opcode = ans[1];
        operand = ans[2];
        if(label == ".") {
            intermediate << info << endl;
            continue;
        }
        if(opcode == "START") {
            LOCCTR = hexInteger(operand);
            programLength = LOCCTR;
            startAdd = LOCCTR;
            while(operand.size() < 7) operand.push_back(' ');
            operand += info;
            intermediate << operand << endl;
            if(label != "") SYMTAB[label] = LOCCTR;
            continue;
        }
        if(opcode == "END") {
            intermediate << "       " << info << endl;
            break;
        }
        if(label != "") {
            if(SYMTAB.find(label) != SYMTAB.end()) {
                cout << "Dupicate Label!!!" << endl;
                cout << label << endl;
                break;
            } 
            else SYMTAB[label] = LOCCTR;
        }
        string finale = integerHex(LOCCTR);
        while(finale.size() < 7) finale.push_back(' ');
        finale += info;
        intermediate << finale << endl;
        if(OPTAB.find(opcode) != OPTAB.end()) LOCCTR += 3; 
        else if(opcode == "WORD") LOCCTR += 3; 
        else if(opcode == "RESW") LOCCTR += (3 * stringInteger(operand)); 
        else if(opcode == "RESB") LOCCTR += stringInteger(operand); 
        else if(opcode == "BYTE") LOCCTR += lengthcalc(operand);
        else {
            cout << "Wrong Value of OPCODE!!!" << endl;
            break;
        }
    }
    programLength = LOCCTR - programLength;
    for(auto i=SYMTAB.begin(); i!=SYMTAB.end(); i++){
        string tmp = i->first;
        while(tmp.size() < 10) tmp.push_back(' ');
        if(i == SYMTAB.begin()) symtab << tmp << "     " << integerHex(i->second);
        else symtab << "\n" << tmp << "     " << integerHex(i->second);
    }
    input.close();
    intermediate.close();
    symtab.close();
    //cout << "Done." << endl;
}

void finalmain() {
    ifstream intermediate("intermediate.txt");
    ofstream final("result.txt");
    ofstream outputObj("output.o");
    ofstream readableFile("final_output.txt");
    string info, textRecord = "", startLoc = "", headread = "", lineread = headread;
    while(getline(intermediate, info)) {  
        if(info[0] == '.') {
            final << info << endl;
            continue;
        }
        string objectCode = "";
        string label, opcode, operand, locCounter;
        locCounter = info.substr(0, 4);
        vector<string> ans = splitLine(7, info);
        label = ans[0];
        opcode = ans[1];
        operand = ans[2]; 
        if(opcode == "START") {
            final << info << endl;
            while(label.size() < 6) label.push_back(' ');
            addBeginning(operand, 6, '0');
            string length = integerHex(programLength);
            addBeginning(length, 6, '0');
            outputObj << "H" << label << operand << length << endl;
            readableFile << "H" << label << operand << length << endl;
            startLoc = operand;
            continue;
        }
        if(opcode == "END") {
            final << info << endl;
            if(textRecord.size()) {
                addBeginning(startLoc, 6, '0');
                string hexSize = integerHex(textRecord.size() / 2);
                addBeginning(hexSize, 2, '0');
                textRecord = "T" + startLoc + hexSize + textRecord;
                outputObj << textRecord << endl;
                readableFile << textRecord << endl;
                readableFile << lineread << endl;
            }
            string end = integerHex(startAdd);
            addBeginning(end, 6, '0');
            textRecord = "E" + end;
            outputObj << textRecord << endl;
            readableFile << textRecord << endl;
            break;
        }
        if(OPTAB.find(opcode) != OPTAB.end()) {
            if(SYMTAB.find(operand) != SYMTAB.end()) objectCode = OPTAB[opcode] + integerHex(SYMTAB[operand]);
            else if((operand[operand.size()-1] == 'X') && (operand[operand.size()-2] == ',')) {
                operand.pop_back();
                operand.pop_back();
                objectCode = OPTAB[opcode] + integerHex(SYMTAB[operand] + hexInteger("8000"));
            }
            else{
                objectCode = OPTAB[opcode];
                while(objectCode.size() < 6) objectCode.push_back('0');
            }
        }
        else if(opcode == "BYTE" || opcode == "WORD") objectCode = objcalc(operand);
        while(info.size() < 35) info.push_back(' ');
        info += objectCode;
        final << info << endl;
        if(startLoc == "" && objectCode != "") startLoc = locCounter;
        if((objectCode.size() == 0) || (textRecord.size() + objectCode.size() > 60)) {
            if(textRecord.size() == 0) continue;
            addBeginning(startLoc, 6, '0');
            string hexSize = integerHex(textRecord.size() / 2);
            addBeginning(hexSize, 2, '0');
            textRecord = "T" + startLoc + hexSize + textRecord;
            outputObj << textRecord << endl;
            readableFile << textRecord << endl;
            readableFile << lineread << endl;
            textRecord = objectCode;
            lineread = headread;
            startLoc = "";
            if(objectCode.size() != 0) {
                startLoc = locCounter;
                lineread = headread;
                int x = lineread.size() + objectCode.size() - 1;
                while(lineread.size() < x) lineread.push_back(' ');
            }
        }
        else if(objectCode.size()) {
            textRecord += objectCode;
            int x = lineread.size() + objectCode.size() - 1;
            while(lineread.size() < x) lineread.push_back(' ');
        }
    }
    intermediate.close();
    final.close();
    outputObj.close();
    readableFile.close();
    cout << "Done." << endl;
}

void one_pass(){
    checker();
    finalmain();
}

vector<string> splitLine(int index, string& info) {
    int counter = 0;
    vector<string> finale(3, "");
    if(info[0] == '.') {
        finale[0] = ".";
        return finale;
    }
    for(int i = index; i < info.size(); i++) {
        if(info[i] != ' ') finale[counter]+=(info[i]);
        else {
            while(info[i] == ' '){
                i++;
                if(i == info.size()) break;
            }
            counter++;
            i--;
        }
    }
    return finale;
}

string objcalc(string operand) {
    string finale = "";
    if((operand[0] == 'C' || operand[0] == 'c') && operand[1] == '\'') {
        for(int i = 2; i < operand.size(); i++) {
            if(operand[i] == '\'') break;
            finale += integerHex(int(operand[i]));
        }
        return finale;
    }
    if((operand[0] == 'X' || operand[0] == 'x') && operand[1] == '\'') {
        for(int i = 2; i < operand.size(); i++) {
            if(operand[i] == '\'') break;
            finale += operand[i];
        }
        return finale;
    }
    finale = integerHex(stringInteger(operand));
    addBeginning(finale, 6, '0');
    return finale;
}

int lengthcalc(string& s) {
    int ans = 0;
    if((s[0] == 'x' || s[0] == 'X') && s[1] == '\'') {
        for(int i = 2; i < s.size(); i+=2) {
            if(s[i] == '\'') break;
            else ans+=1;
        }
    }
    else if((s[0] == 'c' || s[0] == 'C') && s[1] == '\'') {
        for(int i = 2; i < s.size(); i++) {
            if(s[i] == '\'') break;
            else ans+=1;
        }
    }
    return ans;
}

int main() {
    for(int i=0; i<op.size(); i++) OPTAB[op[i]]=opc[i];
    ofstream optab("optab.txt");
    for(auto i=OPTAB.begin(); i!=OPTAB.end(); i++){
        string tmp = i->first;
        while(tmp.size() < 5) tmp.push_back(' ');
        if(i == OPTAB.begin()) optab << tmp << "     " << i->second;
        else optab << "\n" << tmp << "     " << i->second;
    }
    optab.close();

    one_pass();
}
