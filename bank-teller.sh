#!/bin/bash

echo "===== Bank Teller Scheduling Simulation ====="

read -p "Enter number of customers: " n

declare -a id arrival burst priority remaining waiting turnaround completed

for ((i=0; i<n; i++)); do
    id[$i]=$((i+1))
    completed[$i]=0

    echo ""
    echo "Customer ${id[$i]}"
    read -p "Arrival Time: " arrival[$i]
    read -p "Transaction Time: " burst[$i]
    read -p "Priority (0=VIP, 1=Regular): " priority[$i]

    remaining[$i]=${burst[$i]}
done

################################################
# FCFS
################################################
echo ""
echo "========== FCFS Scheduling =========="

time=0

for ((i=0; i<n; i++)); do
    if [ $time -lt ${arrival[$i]} ]; then
        time=${arrival[$i]}
    fi

    waiting[$i]=$(( time - arrival[$i] ))
    time=$(( time + burst[$i] ))
    turnaround[$i]=$(( time - arrival[$i] ))

    echo "Customer ${id[$i]} | WT: ${waiting[$i]} | TAT: ${turnaround[$i]}"
done

################################################
# Priority Scheduling (Non-Preemptive)
################################################
echo ""
echo "===== Priority Scheduling (Non-Preemptive) ====="

time=0
done_count=0
completed=($(for ((i=0;i<n;i++)); do echo 0; done))

while [ $done_count -lt $n ]; do
    idx=-1
    bestPriority=2

    for ((i=0; i<n; i++)); do
        if [ ${completed[$i]} -eq 0 ] && [ ${arrival[$i]} -le $time ]; then
            if [ ${priority[$i]} -lt $bestPriority ]; then
                bestPriority=${priority[$i]}
                idx=$i
            fi
        fi
    done

    if [ $idx -eq -1 ]; then
        time=$((time+1))
        continue
    fi

    waiting[$idx]=$(( time - arrival[$idx] ))
    time=$(( time + burst[$idx] ))
    turnaround[$idx]=$(( time - arrival[$idx] ))
    completed[$idx]=1
    done_count=$((done_count+1))

    echo "Customer ${id[$idx]} | WT: ${waiting[$idx]} | TAT: ${turnaround[$idx]}"
done

################################################
# Round Robin
################################################
echo ""
echo "========== Round Robin Scheduling =========="

read -p "Enter Time Quantum: " tq

time=0
completed_count=0
queue=()
remaining=("${burst[@]}")

while [ $completed_count -lt $n ]; do

    for ((i=0; i<n; i++)); do
        if [ ${arrival[$i]} -le $time ] && [ ${remaining[$i]} -gt 0 ]; then
            queue+=($i)
        fi
    done

    if [ ${#queue[@]} -eq 0 ]; then
        time=$((time+1))
        continue
    fi

    idx=${queue[0]}
    queue=("${queue[@]:1}")

    exec=$tq
    if [ ${remaining[$idx]} -lt $tq ]; then
        exec=${remaining[$idx]}
    fi

    remaining[$idx]=$(( remaining[$idx] - exec ))
    time=$(( time + exec ))

    if [ ${remaining[$idx]} -eq 0 ]; then
        completed_count=$((completed_count+1))
        turnaround[$idx]=$(( time - arrival[$idx] ))
        waiting[$idx]=$(( turnaround[$idx] - burst[$idx] ))

        echo "Customer ${id[$idx]} | WT: ${waiting[$idx]} | TAT: ${turnaround[$idx]}"
    fi
done

echo ""
echo "===== Scheduling Simulation Completed ====="

