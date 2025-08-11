#include<bits/stdc++.h>
using namespace std;

// Global variables
int LOCCTR = 0, programLength = 0, startAdd = 0;
map<string, int> SYMTAB;   // Symbol table
map<string, string> OPTAB; // Opcode table

// Operation codes and corresponding hex values
vector<string> op{"ADD","AND","COMP","DIV","J","JEQ","JGT","JLT","JSUB","LDA","LDCH","LDL","LDX","MUL","OR","RD","RSUB","STA","STCH","STL","STSW","STX","SUB","TD","TIX","WD"};
vector<string> opc{"18","40","28","24","3C","30","34","38","48","00","50","08","04","20","44","D8","4C","0C","54","14","E8","10","1C","E0","2C","DC"};

// All functions implemented after main for improved readability

// Adds leading characters to maintain a fixed size string
void addBeginning(string& s, int size, char waste);

// Converts hex string to integer
int hexInteger(string operand);

// Converts decimal string to integer
int stringInteger(string& s);

// Converts integer to hex string
string integerHex(int n);

// Splits input line into label, opcode, and operand
vector<string> lineBreak(int index, string& info);

// Generates object code for BYTE or WORD directives
string objcalc(string operand);

// Calculates length of BYTE operand
int lengthcalc(string& s);

int main() {

    string pth = "";
    for(int i = 0; i < 5; i++) pth = pth + " ";
    string pth2 = pth + "  ";

    // Initialize OPTAB
    for(int i=0; i<op.size(); i++) OPTAB[op[i]]=opc[i];
    ofstream optab("optab.txt");
    for(auto i=OPTAB.begin(); i!=OPTAB.end(); i++){
        string tmp = i->first;
        char kk = ' ';
        while(tmp.size() < 5) tmp.push_back(kk);
        if(i == OPTAB.begin()) optab << tmp << pth << i->second;
        else optab << "\n" << tmp << pth << i->second;
    }
    optab.close();

    // PASS 1
    cout << "Pass 1 ongoing..." << endl;
    ifstream input("input.txt");
    ofstream intermediate("intermediate.txt");
    ofstream symtab("symtab.txt");
    string info;
    while(getline(input, info)) {
        string label;
        string opcode;
        string operand;
        vector<string> ans = lineBreak(0, info);
        label = ans[0], opcode = ans[1], operand = ans[2];
        string qq = ".";
        if(label == qq) {
            intermediate << info << endl;
            continue;
        }
        vector<string> opche = {"START","END", "WORD","RESW","RESB","BYTE"};
        if(opcode == opche[0]) {
            LOCCTR = hexInteger(operand);
            programLength = LOCCTR, startAdd = LOCCTR;
            char lh = ' ';
            while(operand.size() < 7) operand.push_back(lh);
            operand += info;
            intermediate << operand << endl;
            string emp = "";
            if(label != emp) SYMTAB[label] = LOCCTR;
            continue;
        }
        if(opcode == opche[1]) {
            intermediate << pth2 << info << endl;
            break;
        }
        if(label != "") {
            if(SYMTAB.find(label) != SYMTAB.end()) {
                cout << "Duplicate Label!!!\n" << label << endl;
                break;
            } 
            else SYMTAB[label] = LOCCTR;
        }
        string finale = integerHex(LOCCTR);
        char yh = ' ';
        while(finale.size() < 7) finale.push_back(yh);
        finale += info;
        intermediate << finale << endl;
        if(OPTAB.find(opcode) != OPTAB.end()) LOCCTR += 3; 
        else if(opcode == opche[2]) LOCCTR += 3; 
        else if(opcode == opche[3]) LOCCTR += (3 * stringInteger(operand)); 
        else if(opcode == opche[4]) LOCCTR += stringInteger(operand); 
        else if(opcode == opche[5]) LOCCTR += lengthcalc(operand);
        else {
            cout << "Wrong Value of OPCODE!!!" << endl;
            break;
        }
    }
    programLength = LOCCTR - programLength;
    for(auto i=SYMTAB.begin(); i!=SYMTAB.end(); i++){
        string tmp = i->first;
        char fh = ' ';
        while(tmp.size() < 10) tmp.push_back(fh);
        if(i == SYMTAB.begin()) symtab << tmp << pth << integerHex(i->second);
        else symtab << "\n" << tmp << pth << integerHex(i->second);
    }
    input.close();
    intermediate.close();
    symtab.close();
    cout << "Pass 1 Done." << endl;

    // PASS 2
    cout << "Pass 2 ongoing..." << endl;
    ifstream intermediate2("intermediate.txt");
    ofstream final("result.txt");
    ofstream outputObj("output.o");
    ofstream readableFile("final_output.txt");
    string lk = "";
    string textRecord = lk;
    string startLoc = textRecord;
    string headread = startLoc; 
    string lineread = headread;
    while(getline(intermediate2, info)) { 
    	char hh = '.';
        if(info[0] == hh) {
            final << info << endl;
            continue;
        }
        string objectCode = lk;
        string label, opcode, operand, locCounter;
        locCounter = info.substr(0, 4);
        vector<string> ans = lineBreak(7, info);
        label = ans[0], opcode = ans[1], operand = ans[2]; 
        vector<string> opche2 = {"START","END","WORD","BYTE"};
        if(opcode == opche2[0]) {
            final << info << endl;
            char md  = ' ';
            while(label.size() < 6) label.push_back(md);
            char dm = '0';
            addBeginning(operand, 6, dm);
            string length = integerHex(programLength);
            addBeginning(length, 6, dm);
            outputObj << "H" << label << operand << length << endl;
            readableFile << "H" << label << operand << length << endl;
            startLoc = operand;
            continue;
        }
        if(opcode == opche2[0]) {
            final << info << endl;
            if(textRecord.size()) {
            	char pp = '0';
                addBeginning(startLoc, 6, pp);
                string hexSize = integerHex(textRecord.size() / 2);
                addBeginning(hexSize, 2, pp);
                textRecord = "T" + startLoc + hexSize + textRecord;
                outputObj << textRecord << endl;
                readableFile << textRecord << endl << lineread << endl;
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
            else if(operand[operand.size()-1] == 'X') {
            	if(operand[operand.size()-2] == ','){
		            for(int ii = 0; ii < 2; ii++) operand.pop_back();
		            objectCode = OPTAB[opcode] + integerHex(SYMTAB[operand] + hexInteger("8000"));            	
            	}
            }
            else{
            	char ks = '0';
                objectCode = OPTAB[opcode];
                while(objectCode.size() < 6) objectCode.push_back(ks);
            }
        }
        else if(opcode == opche2[0]) objectCode = objcalc(operand);
        else if(opcode == opche2[0]) objectCode = objcalc(operand);
        char ds = ' ';
        while(info.size() < 35) info.push_back(ds);
        info += objectCode;
        final << info << endl;
        if(startLoc == lk){
        	if(objectCode != lk) startLoc = locCounter;
        } 
        if(objectCode.size() == 0) {
            if(textRecord.size() == 0) continue;
            char ms = '0';
            addBeginning(startLoc, 6, ms);
			reverse(startLoc.begin(), startLoc.end());
			while(startLoc.size() < 6) startLoc.push_back(ms);
			reverse(startLoc.begin(), startLoc.end());
            string hexSize = integerHex(textRecord.size() / 2);
            char ty = '0';
            addBeginning(hexSize, 2, ty);
            textRecord = "T" + startLoc + hexSize + textRecord;
            outputObj << textRecord << endl;
            readableFile << textRecord << endl << lineread << endl;
            textRecord = objectCode;
            lineread = headread;
            startLoc = lk;
            if(objectCode.size() != 0) {
                startLoc = locCounter;
                lineread = headread;
                int x = lineread.size() + objectCode.size() - 1;
                char ry = ' ';
                while(lineread.size() < x) lineread.push_back(ry);
            }
        }
        if(textRecord.size() + objectCode.size() > 60) {
            if(textRecord.size() == 0) continue;
            char ms = '0';
            addBeginning(startLoc, 6, ms);
            string hexSize = integerHex(textRecord.size() / 2);
            addBeginning(hexSize, 2, ms);
            textRecord = "T" + startLoc + hexSize + textRecord;
            outputObj << textRecord << endl;
            readableFile << textRecord << endl << lineread << endl;
            textRecord = objectCode;
            lineread = headread;
            startLoc = lk;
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
    intermediate2.close();
    final.close();
    outputObj.close();
    readableFile.close();
    cout << "Pass 2 Done." << endl;

    return 0;
}


void addBeginning(string& s, int size, char waste) {
    int n = s.length();
	for (int i = 0; i < n / 2; i++) {
        swap(s[i], s[n - i - 1]);
    }
    while(s.size() < size) s.push_back(waste);
	for (int i = 0; i < n / 2; i++) {
        swap(s[i], s[n - i - 1]);
    }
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
    while(n > 0) {
        int rem = n % 16;
        if(rem > 9) finale = finale + (char(rem + 'A' - 10));
        else finale += (rem + '0');
        n = n / 16;
    }
    reverse(finale.begin(), finale.end());
    return finale;
}

vector<string> lineBreak(int index, string& info) {
    int counter = 0;
    string yy = "";
    vector<string> finale(3, yy);
    if(info[0] == '.') {
    	string kh = ".";
        finale[0] = kh;
        return finale;
    }
    char lh = ' ';
    for(int i = index; i < info.size(); i++) {
        if(info[i] != lh) finale[counter]+=(info[i]);
        else {
            while(info[i] == lh){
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
    if(operand[0] == 'C') {
    	if(operand[1] == '\''){
        	for(int i = 1; i < operand.size() - 1; i++) {
            	if(operand[i + 1] == '\'') break;
            	finale += integerHex(int(operand[i + 1]));
        	}
        return finale;    	
    	}
    }
    else if(operand[0] == 'c') {
    	if(operand[1] == '\''){
        	for(int i = 1; i < operand.size() - 1; i++) {
            	if(operand[i + 1] == '\'') break;
            	finale += integerHex(int(operand[i + 1]));
        	}
        return finale;    	
    	}
    }
    else if(operand[0] == 'X') {
    	if(operand[1] == '\''){
        	for(int i = 1; i < operand.size() - 1; i++) {
            	if(operand[i + 1] == '\'') break;
            	finale += operand[i + 1];
        	}
        return finale;    	
    	}
    }
    else if(operand[0] == 'x') {
    	if(operand[1] == '\''){
        	for(int i = 1; i < operand.size() - 1; i++) {
            	if(operand[i + 1] == '\'') break;
            	finale += operand[i + 1];
        	}
        return finale;    	
    	}
    }
    finale = integerHex(stringInteger(operand));
    addBeginning(finale, 6, '0');
    return finale;
}

int lengthcalc(string& s) {
    int ans = 0;
    if(s[0] == 'x') {
    	if(s[1] == '\''){
		    for(int i = 1; i < s.size() - 1; i+=2) {
		        if(s[i + 1] == '\'') break;
		        else ans+=1;
		    }    	
    	}
    }
    else if(s[0] == 'X') {
    	if(s[1] == '\''){
		    for(int i = 1; i < s.size() - 1; i+=2) {
		        if(s[i + 1] == '\'') break;
		        else ans+=1;
		    }    	
    	}
    }
    else if(s[0] == 'c') {
    	if(s[1] == '\''){
		    for(int i = 1; i < s.size() - 1; i++) {
		        if(s[i + 1] == '\'') break;
		        else ans+=1;
		    }    	
    	}
    }
    else if(s[0] == 'C') {
    	if(s[1] == '\''){
		    for(int i = 1; i < s.size() - 1; i++) {
		        if(s[i + 1] == '\'') break;
		        else ans+=1;
		    }    	
    	}
    }
    return ans;
}
