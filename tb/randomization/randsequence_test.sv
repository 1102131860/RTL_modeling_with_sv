// Scenario Generation

program automatic randsequence_test;
    int unsigned cfg_read_cnt, mem_read_cnt, io_read_cnt;
    
    // Command Generator Using Randsequence
    initial begin
        for (int i = 0; i < 15; i++) begin
            $display("==================Iteration: %0d=================", i);
            randsequence (stream)
                stream   :  cfg_read := 1 |
                            io_read  := 2 |
                            mem_read := 5;
                cfg_read :  {cfg_read_task(); } |
                            {cfg_read_task(); } cfg_read;
                mem_read :  {mem_read_task(); } |
                            {mem_read_task(); } mem_read;
                io_read  :  {io_read_task(); }  |
                            {io_read_task(); }  io_read;
            endsequence
            $display("");
        end
        $display("cfg_read_cnt: %0d, mem_read_cnt: %0d, io_read_cnt: %0d", cfg_read_cnt, mem_read_cnt, io_read_cnt);
    end

    task automatic cfg_read_task();
        $write("cfg_read_task()\t");
        cfg_read_cnt++;
    endtask

    task automatic mem_read_task();
        $write("mem_read_task()\t");
        mem_read_cnt++;
    endtask

    task automatic io_read_task();
        $write("io_read_task()\t");
        io_read_cnt++;
    endtask

endprogram
