// - svm_object
//      - svm_component
//          - TestBase
//          - Environment
//          - macro
// - svm_object_wrapper
//      - svm_component_registry
// - svm_factory


/************************Object Base Interface**********************/
// Common SVM base class
virtual class svm_object;
    // Empty Class
    // Any classes you created must extend this abstract class
    // i.e., all objects belong to svm_object
endclass

/************************Component Class****************************/
// In the UVM, a component is a time-consuming object that forms
// the testbench hierarchy, similar to a VMM transactor
virtual class svm_component extends svm_object;
    protected svm_component m_children[string];
    string name;

    function new(string name);
        this.name = name;
        $display("%m name = '%s'", name);
    endfunction

    pure virtual task run_test();
endclass

/*************************Proxy Interface***************************/
// pure virtual methods to return the name of the class type
// and create an object of this type
virtual class svm_object_wrapper;
    pure virtual function string get_type_name();
    pure virtual function svm_object create_object(string name);
endclass

/*****************Factory with register array*******************/
// singleton pattern
// holding an associative array go from test case name to the proxy class
// that creates an instance of the test class
class svm_factory;
    // Assoc array from string to svm_object_wrapper handle
    // local: don't allow access (modify) outside the class (This is different from the one in the book)
    // singleton object
    local static svm_object_wrapper m_type_names[string];
    
    // Handle to singleton
    // use local to prevent changing me outside clas
    local static svm_factory m_inst;

    // **Singleton Pattern**
    local function new();
        // prevent being constructed outside class
    endfunction

    // static get instance
    static function svm_factory get_instance();
        if (m_inst == null)
            m_inst = new();
        return m_inst;
    endfunction

    // regist wrapper, which contains component into assoc array 
    function void register(svm_object_wrapper c);
        m_type_names[c.get_type_name()] = c;
    endfunction

    // get the svm_object_wrapper corresponding to the string name request
    function void get(input string name, ref svm_object_wrapper sow);
        sow = m_type_names[name];
    endfunction

    // reads the test name from the simulation run command line
    // and constructs an instance of the test class
    // assume m_type_names[name] has been registered (svm_component_registry)
    // so that get() can get corresponding svm_object_wrapper
    static function svm_component get_test();
        string name;
        svm_object_wrapper test_wrapper;
        svm_component test_comp;
        svm_factory f;

        if (!$value$plusargs("SVM_TESTNAME=%s", name)) begin
            $display("FATAL + SVM_TESTNAME not found");
            $finish;
        end

        $display("%m found +SVM_TESTNAME=%s", name);
        f = get_instance();                                         // Build factory
        f.get(name, test_wrapper);                                  // get test_wrapper as type svm_object_wrapper
        $cast(test_comp, test_wrapper.create_object(name));         // cast test_wrapper to its corresponding svm_component test_comp
        return test_comp;
    endfunction
endclass //svm_factory

/***************************Proxy class*****************************/
// **Parameterized** proxy class
class svm_component_registry #(type T = svm_component, string Tname = "<unknown>") extends svm_object_wrapper;
    typedef svm_component_registry #(T, Tname) this_type;

    // Handle to singleton
    // use local to prevent changing me outside clas
    local static this_type me = get_instance();

    // **Singleton Pattern**
    local function new();
        // prevent being constructed outside class
    endfunction

    // static get instance
    static function this_type get_instance();
        svm_factory f;
        if (me == null) begin                                           // Is there an interface?
            me = new();                                                 // Build the singleton
            f = svm_factory::get_instance();                            // Build factory
            f.register(me);                                             // Register class
        end
        return me;
    endfunction

    // @Override
    virtual function string get_type_name();
        return Tname;
    endfunction

    // @Override
    // return the root class, i.e., object base
    // class T is the child class and object base is the parent class (root class)
    virtual function svm_object create_object(string name = "");
        T obj;
        obj = new(name);
        return obj;
    endfunction

    // This is a copy/clone method like create_object()
    // but return class T not the root class, object base
    // this method is static, but still dynamically create a new object
    static function T create(string name);
        create = new(name);
    endfunction
endclass

/************************Macro********************************/
// define a new data type, type_id, that points to the proxy class
// stringifies the token T that holds the class name
// and turns it into a string containing the value of T with syntax: `"T`"
`define svm_component_utils(T) \
    typedef svm_component_registry #(T, `"T`") type_id; \
    virtual function string get_type_name(); \
        return `"T`"; \
    endfunction

/***********************Actual Component*********************/
// This is what you can add or modified test cases in UVM
class TestBase extends svm_component;
    class Environment;
        function new();
            $display("%m Construct Dummy Environment");
        endfunction //new()
    endclass //Environment

    Environment env;
    `svm_component_utils(TestBase)                                  // register at here

    function new(string name);
        super.new(name);                                            // inheritance the new() from svm_component
        $display("%m");
        env = new();
    endfunction

    // @Override
    virtual task run_test();
        // nothing to do here, at this time
        $display("Run dummy test");
    endtask
endclass //TestBase

/***********************Test*******************************/
// the main function
program automatic test;
    initial begin
        svm_component test_obj;
        test_obj = svm_factory::get_test();
        test_obj.run_test();
    end
endprogram

// Here are the steps that happen when you start a simulation with the command line switch
// +SVM_TESTNAME=TestBase

// With the macro svm_component_utils, the class TestBase defines the type type_id based on
// the class svm_component_registry , with the parameters TestBase and "TestBase".
// Because this is a new type, the simulator initializes the static variable 
// svm_component_registry::me by calling the get method that instantiates the class. 
// This instance is registered in the factory. What does all this mean? 
// There is now an object that can construct the TestBase class, and you can get to it 
// through the factory.

// Simulation now starts and the factory's get_test method reads the test name from the com-
// mand line. This string is used an index into the registry to get a handle to the proxy
// object. This object's create_object method constructs an instance of the TestBase object.

// The program calls the test object's run_test method, which calls the steps for the specific
// class. Now the TestBase class does not do anything interesting, but add a cell to
// svm_component_utils macro to the test classes and you can run tests

// Now you can see the basic UVM flow to start tests. The registry contains a list of proxy classes
// that can construct test objects

// UVM factory build example
// driver drv;
// drv = driver::type_id::create("drv", this);
