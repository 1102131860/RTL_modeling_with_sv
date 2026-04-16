`ifndef ABSTRACT_CLASS_PURE_VIRTUAL_METHOD_SV
`define ABSTRACT_CLASS_PURE_VIRTUAL_METHOD_SV

// abstract class
virtual class BaseTr;
    static int count;
    int id;

    function new();
        id = count++;
    endfunction

    // pure virtual functions
    pure virtual function bit compare(input BaseTr to);
    pure virtual function BaseTr copy(input BaseTr to=null);
    pure virtual function void display(input string prefix="");

endclass

`endif