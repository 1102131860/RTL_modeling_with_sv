class Days;
    typedef enum bit [3:0] {SUN, MON, TUE, WED, THU, FRI, SAT} days_e;
    days_e choices[$];
    rand days_e choice;
    constraint cday {choice inside {choices};}
endclass //Days
