// A singleton class
// class Print;
//     // all the members (attributes and methods) are static
//     local static bit [31:0] error_count = '0, error_limit = '1;                // or you can set as -1, which is 32-bit 1 or '1 as well
//     static function void error(input string ID, input string message);
//         $display("@%0t %m [%s:%s]", $realtime, ID, message);
//         if (++error_count >= error_limit) begin
//             $display("Maximum error limit reached");
//             $finish;
//         end
//     endfunction
// endclass //Print


// A singleton instance (singleton pattern)
class Print;
    // only attributes that used to record the error are static
    local static bit [31:0] error_count = '0, error_limit = '1;
    // A protected static handle to prevent changed outside
    protected static Print p = null;

    // make the constructor protected to avoid instantiated
    // but an extended class might need to access the constructor
    protected function new();
        // nothing needs to do
    endfunction

    // A static method that creates a new instance of the class if one doesn't exist
    static function Print getInstance();
        if (p == null)
            p = new();
        return p;
    endfunction

    // now other methods (functions) no long needs to be static (default is public)
    function void error(input string ID, input string message);
        $display("@%0t %m [%s:%s]", $realtime, ID, message);
        if (++error_count >= error_limit) begin
            $display("Maximum error limit reached");
            $finish;
        end
    endfunction
endclass //Print


class Xactor;
    int i;

    task run();
        // Print::error("NYI", "This Xactor is not yet implemented");
        Print p;
        p = Print::getInstance();
        p.error("NYI", "This Xactor is not yet implemented");
    endtask
endclass //Xactor


// Sharing Parameterized Classes
virtual class GenDB;
    // @Override
    pure virtual function void print();
endclass //GenDB


// Use singleton pattern to make a configured database
// Or you can use singleton class (i.e., static parameterized class)
class config_db #(type T=int) extends GenDB;
    local static T db[string];
    protected static config_db #(T) db_h = null;

    protected function new();
        // do nothing
    endfunction //new()

    static function config_db #(T) getInstance();
        if (db_h == null)
            db_h = new();
        return db_h;
    endfunction

    function void set(input string name, input T value);
        db[name] = value;
    endfunction

    function void get(input string name, ref T value);
        value = db[name];
    endfunction

    function void print();
        $display("\nConfiguration database %s", $typename(T));
        foreach(db[i])
            $display("db[%s] = %0p", i, db[i]);                         // use %p to print default
    endfunction
endclass //config_db


// A singleton class (not singleton pattern) to make a configured database
// This is the way UVM to instanitate object
class config_db_s #(type T=int);
    static T db[string];
    static function void set(input string name, input T value);
        db[name] = value;
    endfunction

    static function void get(input string name, ref T value);
        value = db[name];
    endfunction

    static function void print();
        $display("\nConfiguration database %s", $typename(T));
        foreach(db[i])
            $display("db[%s] = %0p", i, db[i]);
    endfunction
endclass


program automatic test;
    int i = 42, j = 43, k;                                              // Integers for database
    real pi = 22.0/7.9, r;                                              // Reals for database
    Xactor x;                                                           // Handle for database
    config_db #(int) int_db;
    config_db #(real) real_db;
    config_db #(Xactor) xactor_db;
    GenDB db_ass_arr[string];

    // initial begin
    //     x = new();
    //     x.i = 8;

    //     int_db = config_db #(int)::getInstance();
    //     int_db.set("i", i);
    //     int_db.set("j", j);
        
    //     real_db = config_db #(real)::getInstance();
    //     real_db.set("pi", pi);
        
    //     xactor_db = config_db #(Xactor)::getInstance();
    //     xactor_db.set("x", x);                                          // Save a handle in db
    //     xactor_db.set("null", null);                                    // Test null handle

    //     int_db.get("i", k);
    //     $display("Fetched value (%0d) of i (%0d) ", k, i);
    //     real_db.get("pi", r);
    //     $display("Fetched value (%.4f) of pi (%.4f) ", r, pi);

    //     // store to a general database
    //     db_ass_arr["int_db"] = int_db;
    //     db_ass_arr["real_db"] = real_db;
    //     db_ass_arr["xactor_db"] = xactor_db;

    //     foreach(db_ass_arr[str]) begin
    //         $write("================%s================", str);
    //         db_ass_arr[str].print();
    //     end
    // end


    // This is way how UVM works 
    initial begin
        config_db_s#(int)::set("i", i);                             // save an int in db
        config_db_s#(int)::set("j", j);                             // save another
        config_db_s#(real)::set("pi",pi);                           // save a real in db

        x = new();
        x.i = 8;
        config_db_s#(Xactor)::set("x", x);                          // save a handle in db
        config_db_s#(Xactor)::set("null", null);                    // Test null handles

        config_db_s#(int)::get("i", k);                             // Fetch an int
        config_db_s#(real)::get("pi", r);                           // Fetch a real
        $display("Feteched value (%0d) of i (%0d)", k, i);
        $display("Feteched value (%0.4f) of i (%0.4f)", pi, r);

        config_db_s#(int)::print();
        config_db_s#(real)::print();
        config_db_s#(Xactor)::print();
    end
endprogram
