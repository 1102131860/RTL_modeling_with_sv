class Statistics;
    time startT, how_long;
    static int ntrans = 0;
    static time total_elpased_time = 0;

    function void start();
        startT = $time;
    endfunction

    function void stop();
        how_long = $time - startT;
        ntrans++;
        total_elpased_time += how_long;
    endfunction

    function Statistics copy();
        Statistics new_sta;
        new_sta = new();
        new_sta.startT = startT;
        new_sta.how_long = how_long;
        return new_sta;
    endfunction

endclass //Statistics
