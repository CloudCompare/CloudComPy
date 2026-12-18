# apiCoverage.awk - generate the API test coverage table (apiCoverage.rst)
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3 of the License, or
# any later version.
#
#          Copyright 2020-2025 Paul RASCLE www.openfields.fr
#
# Two modes, selected by the MODE environment variable:
#   MODE=parse  scan the pybind11 sources (API surface) and the test scripts
#               (calls and references), emit normalized records on stdout
#   MODE=gen    read the sorted records, emit the reStructuredText table
#
# Full pipeline (see genApiCoverage.sh):
#   MODE=parse awk -f apiCoverage.awk pybind11/*.cpp pybind11/*/*.cpp tests/test0*.py > records
#   LC_ALL=C sort -t';' -k1,1 -k2,2 -k3,3 -k4,4 -k5,5 records > records.sorted
#   MODE=gen awk -f apiCoverage.awk records.sorted > apiCoverage.rst
#
# Records emitted in parse mode (sorted before the gen pass), semicolon separated:
#   A;module;class;kind;member     API element (kind: method, static, attribute, member, function)
#   C;test;name                    name called as .name(...) in the test
#   M;test;name                    name referenced as .name in the test
#
# Coverage convention (also documented in the generated table):
#   - a method covers a test when the test calls .name(...);
#     an attribute or an enum member covers a test when the test references .name;
#   - for names shared by several classes, the test must also reference the
#     class, otherwise the attribution is by name only and marked '*';
#   - calls inside conditional plugin blocks are counted even when the plugin
#     is not built (the test skips these parts at runtime).
#
# Portability note: the records and this program avoid the pipe character
# entirely and avoid the 'next' statement (rules are restructured with if/else):
# some restricted awk implementations fail on a pipe field separator, on
# 'awk -f', and execute at most one statement of the END block when 'next'
# has run from several rules. genApiCoverage.sh passes the program as an
# argument for the same reason.

BEGIN {
    FS = ";";
    mode = ENVIRON["MODE"];
    if (mode != "parse" && mode != "gen") {
        print "apiCoverage.awk: MODE must be 'parse' or 'gen'" > "/dev/stderr";
        exit 2;
    }
}

############################ parse: pybind11 sources #############################

mode == "parse" && FILENAME ~ /\.cpp$/ {
    if (cfile != FILENAME) {
        cfile = FILENAME;
        nparts = split(FILENAME, cpath, "/");
        # pybind11/<file>.cpp -> main module, pybind11/<plugin>/<file>.cpp -> plugin module
        cmodule = (nparts == 3) ? cpath[2] : "cloudComPy";
        inblock = 0;
        pending = "";
        curClass = "";
        curKind = "";
    }
    line = $0;
    if (line !~ /^[ \t]*\/\//) {
        # class or enum declaration, possibly on several lines
        if (pending == "" && line ~ /py::class_</) pending = "class";
        if (pending == "" && line ~ /py::enum_</) pending = "enum";
        if (match(line, /\(m[0-9]+, *"[A-Za-z_][A-Za-z0-9_]*"/)) {
            if (pending != "") {
                frag = substr(line, RSTART, RLENGTH);
                q = index(frag, "\"");
                curClass = substr(frag, q + 1, RLENGTH - q - 1);
                curKind = pending;
                pending = "";
                inblock = 1;
                nclasses++;
            }
        }

        if (inblock) {
            # members of the current class or enum
            tmp = line;
            while (match(tmp, /\.def[a-z_]*\("[A-Za-z_][A-Za-z0-9_]*/)) {
                frag = substr(tmp, RSTART, RLENGTH);
                q = index(frag, "\"");
                kindraw = substr(frag, 2, q - 3);
                kind = (kindraw == "def") ? "method" : \
                       (kindraw == "def_static") ? "static" : "attribute";
                printf "A;%s;%s;%s;%s\n", cmodule, curClass, kind, substr(frag, q + 1);
                nmembers++;
                tmp = substr(tmp, RSTART + RLENGTH);
            }
            if (curKind == "enum") {
                tmp = line;
                while (match(tmp, /\.value\("[A-Za-z_][A-Za-z0-9_]*/)) {
                    frag = substr(tmp, RSTART, RLENGTH);
                    q = index(frag, "\"");
                    printf "A;%s;%s;member;%s\n", cmodule, curClass, substr(frag, q + 1);
                    nmembers++;
                    tmp = substr(tmp, RSTART + RLENGTH);
                }
            }
            if (line ~ /;[ \t]*$/) {
                inblock = 0;
                curClass = "";
                curKind = "";
            }
        }
        else if (match(line, /m[0-9]+\.def\("[A-Za-z_][A-Za-z0-9_]*/)) {
            # module level functions
            frag = substr(line, RSTART, RLENGTH);
            q = index(frag, "\"");
            printf "A;%s;(module functions);function;%s\n", cmodule, substr(frag, q + 1);
            nfuncs++;
        }
    }
}

############################ parse: test scripts #############################

mode == "parse" && FILENAME ~ /test[0-9]+\.py$/ {
    if (tfile != FILENAME) {
        tfile = FILENAME;
        nparts = split(FILENAME, tpath, "/");
        tname = tpath[nparts];
        sub(/\.py$/, "", tname);
    }
    line = $0;
    if (line !~ /^[ \t]*#/) {
        tmp = line;
        while (match(tmp, /\.([A-Za-z_][A-Za-z0-9_]*)/)) {
            nm = substr(tmp, RSTART + 1, RLENGTH - 1);
            rest = substr(tmp, RSTART + RLENGTH);
            if (!((tname, nm) in seenM)) {
                printf "M;%s;%s\n", tname, nm;
                seenM[tname, nm] = 1;
            }
            if (rest ~ /^[ \t]*\(/) {
                if (!((tname, nm) in seenC)) {
                    printf "C;%s;%s\n", tname, nm;
                    seenC[tname, nm] = 1;
                }
            }
            tmp = rest;
        }
    }
}

############################ gen: emit the table #############################

mode == "gen" && $1 == "A" {
    key = $2 SUBSEP $3 SUBSEP $5;
    if (!(key in seenA)) {
        seenA[key] = 1;
        n++;
        mod[n] = $2; cls[n] = $3; knd[n] = $4; mem[n] = $5;
        nameCnt[$5]++;
    }
}

mode == "gen" && $1 == "C" {
    calls[$2, $3] = 1;
    if (!($2 in testSeen)) { testSeen[$2] = 1; ntests++; testList[ntests] = $2; }
}

mode == "gen" && $1 == "M" {
    mentions[$2, $3] = 1;
    if (!($2 in testSeen)) { testSeen[$2] = 1; ntests++; testList[ntests] = $2; }
}

END {
    if (mode == "parse") {
        printf "apiCoverage.awk: %d classes or enums, %d members, %d module functions\n", \
               nclasses, nmembers, nfuncs > "/dev/stderr";
        exit 0;
    }

    # insertion sort of the test names
    for (i = 2; i <= ntests; i++) {
        v = testList[i];
        for (j = i - 1; j >= 1 && testList[j] > v; j--) testList[j + 1] = testList[j];
        testList[j + 1] = v;
    }

    # per class and per module totals, for the summary lines
    for (i = 1; i <= n; i++) {
        clsTot[mod[i], cls[i]]++;
        modTot[mod[i]]++;
        clsName[mod[i], cls[i]] = 1;
        modName[mod[i]] = 1;
    }

    print "================================";
    print "API test coverage";
    print "================================";
    print "";
    print "This table is generated from the CloudComPy sources: do not edit it.";
    print "Regenerate it from the source root with:";
    print "";
    print ".. code-block:: sh";
    print "";
    print "    sh postInstall/sphinxDoc/genApiCoverage.sh";
    print "";
    print "Convention:";
    print "";
    print "- a method is covered by a test when the test calls the method;";
    print "  an attribute or an enum member is covered when the test references it;";
    print "- for member names shared by several classes, a test is listed when the";
    print "  class is also referenced in the test; otherwise the test is marked";
    print "  with ``*`` (attribution by name only, methods inherited through";
    print "  subclasses are not resolved);";
    print "- a row with ``-`` is not covered by any test;";
    print "- calls inside conditional plugin blocks are counted even when the plugin";
    print "  is not built (the test skips these parts at runtime).";
    print "";

    curmod = "";
    curcls = "";
    for (i = 1; i <= n; i++) {
        if (mod[i] != curmod) {
            if (curmod != "") print "";
            print "--------------------------------";
            print mod[i];
            print "--------------------------------";
            printf "\n%d members\n", modTot[mod[i]];
            curmod = mod[i];
            curcls = "";
        }
        if (cls[i] != curcls) {
            if (curcls != "") print "";
            print cls[i];
            printf "~~~~ %d members\n\n", clsTot[mod[i], cls[i]];
            print ".. csv-table::";
            print "    :header: \"kind\";\"member\";\"covered by tests\"";
            print "    :delim: ;";
            print "";
            curcls = cls[i];
        }
        m = mem[i];
        isRef = (knd[i] == "attribute");
        if (knd[i] == "member") isRef = 1;
        cell = "";
        for (j = 1; j <= ntests; j++) {
            t = testList[j];
            if (isRef) used = mentions[t, m];
            else used = calls[t, m];
            if (used) {
                entry = t;
                if (nameCnt[m] != 1 && !mentions[t, cls[i]]) entry = t "*";
                cell = (cell == "") ? entry : cell ", " entry;
            }
        }
        if (cell == "") cell = "-";
        print "    " knd[i] "; " m "; " cell;
    }
    print "";
}
