#Create Simulator
set ns [new Simulator]

#Open NAM trace file
set nf [open out.nam w]
$ns namtrace-all $nf

#Finish Procedure
proc finish {} {
    global ns nf
    $ns flush-trace
    close $nf
    exec nam out.nam &
    exit 0
}

#Creating Nodes
for {set i 0} {$i < 7} {incr i} {
    set n($i) [$ns node]
}

#Creating Ring Links
for {set i 0} {$i < 7} {incr i} {
    $ns duplex-link $n($i) $n([expr ($i+1)%7]) 512Kb 5ms DropTail
}

#Queue positions for visualization
$ns duplex-link-op $n(0) $n(1) queuePos 0.5
$ns duplex-link-op $n(0) $n(6) queuePos 0.5

#Creating UDP agent at node 0
set udp0 [new Agent/UDP]
$ns attach-agent $n(0) $udp0

#Creating Null agent at node 3
set null0 [new Agent/Null]
$ns attach-agent $n(3) $null0

#Connect agents
$ns connect $udp0 $null0

#Create CBR traffic
set cbr0 [new Application/Traffic/CBR]
$cbr0 set packetSize_ 1024
$cbr0 set interval_ 0.01
$cbr0 attach-agent $udp0

#Link failure and recovery
$ns rtmodel-at 0.4 down $n(2) $n(3)
$ns rtmodel-at 1.0 up $n(2) $n(3)

#Start and stop traffic
$ns at 0.5 "$cbr0 start"
$ns at 3.0 "$cbr0 stop"

#Finish simulation
$ns at 4.0 "finish"

#Run simulation
$ns run
