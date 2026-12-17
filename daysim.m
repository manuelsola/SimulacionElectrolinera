clear
%time used
WorkingHours = 12;
StartTime = 8;
monthsdays = [31 28 31 30 31 30 31 31 30 31 30 31];
daysoffchance = 5/365;
% battery data
StartEnergy = 400;
MaxEnergy = 836;
BatteryPower = 210;
BatteryReturn = 0.95;
% demand data
Type1Power = 22;
Type2Power = 80;
Type1num = 8;
Type2num = 12;
Demandspread = [0.1 0.05 0.05 0.05 0.05 0.1 0.1 0.05 0.05 0.1 0.2 0.1];
Perdidasregarga = 0.96;
Type1demand = 22;
Type2demand = 71.17/Perdidasregarga;
% production data
SolarProductiontotal = [516.2 616.71 748.35 844.29 881.47 876.34 836.31 842.37 784.89 659.38 533.59 492.21];
SolarProductionspread = [0.02 0.03 0.05 .15 .25 .25 .15 0.05 0.03 0.01 0.01 0];

% variable initialization
StoredEnergy=StartEnergy;
CurrentEnergy = 0;
GridEnergy = 0;
BatteryLosses(1:12)  = 0;
DD1 = 0;
DD2 = 0;
MonthlyDemand(1:12) = 0;
daysoff = 0;
currentdayoff = 0;
randomfactor = 1;
ProducedEnergy = 0;
TotalProducedEnergy(1:12) = 0;
TotalgirdEnergy(1:12) = 0;
escessdays = 0;
Energyescess = 0;
daysimed = [6 1];
lookedatday= 0;
HProducedEnergy(1:12) = 0;
HDemand(1:12) = 0;
HDD1(1:12) = 0;
HDD2(1:12) = 0;
HStoredEnergy(1:12) = 0;
StoredEnergyin = 0;
for y = 1:12
    for z = 1:monthsdays(y)
        % simulate five days of no production
        
        if rand < daysoffchance
            daysoff = daysoff +1;
            currentdayoff = 1;
        end
        if daysimed(1) == y && daysimed(2) == z
            lookedatday = 1;
        end
        for i = 1:WorkingHours
            % calculate solar production for the hour
            randomfactor = rand*0.1+0.95;
            ProducedEnergy = randomfactor*SolarProductiontotal(y)*SolarProductionspread(i);
            CurrentEnergy = ProducedEnergy;
            TotalProducedEnergy(y) = TotalProducedEnergy(y)+ProducedEnergy;
            if lookedatday == 1
                HProducedEnergy(i) = ProducedEnergy;
                StoredEnergyin=HStoredEnergy(i);
            end
            % calculate demand
            Demand1 = 0;
            Demand2 = 0;
            if currentdayoff == 0
                for j=1:Type1num
                    if rand < Demandspread(i)
                        Demand1=Demand1+1;
                    end
                    
                end
                for j=1:Type2num
                    if rand < Demandspread(i)
                        Demand2=Demand2+1;
                    end
                    
                end
                if Demand1 > 8
                    Demand1 = 8;
                end
                if Demand2 > 4
                    Demand2 = 4;
                end
                DD1 = DD1+Demand1;
                DD2 = DD2+Demand2;
                
                TotalDemand = Demand1*Type1demand+Demand2*Type2demand;
                MonthlyDemand(y) = MonthlyDemand(y)+TotalDemand;
                if lookedatday == 1
                    HDemand(i) = TotalDemand;
                    HDD1(i) = Demand1; 
                    HDD2(i) = Demand2; 
                end
            end
            % calculate hourly energy balance
            CurrentEnergy = CurrentEnergy-TotalDemand;
            if CurrentEnergy > 0
                StoredEnergy = StoredEnergy+CurrentEnergy;
            elseif StoredEnergy*BatteryReturn > -CurrentEnergy
                StoredEnergy = StoredEnergy + CurrentEnergy / BatteryReturn;
                BatteryLosses(y) = BatteryLosses(y)-CurrentEnergy*(1/BatteryReturn-1);
            else
               CurrentEnergy = CurrentEnergy+StoredEnergy*BatteryReturn;
               GridEnergy=GridEnergy+CurrentEnergy;
               BatteryLosses(y) = BatteryLosses(y)+StoredEnergy*(1-BatteryReturn);
               StoredEnergy = 0;
               
            end
            if lookedatday == 1
                HStoredEnergy(i) = StoredEnergy;
            end
            if MaxEnergy <= StoredEnergy
                Energyescess = Energyescess+(StoredEnergy-MaxEnergy);
                StoredEnergy = MaxEnergy;
                escessdays = escessdays+1;
            end
        end
        lookedatday = 0;
        currentdayoff = 0;
    end
    TotalgirdEnergy(y)=GridEnergy;
    GridEnergy = 0;
end
%final stats
Yearlydemand = sum(MonthlyDemand);
Yearlylosses = sum(BatteryLosses);
avgdemand = Yearlydemand/(365-daysoff);
avglosses = Yearlylosses/(365-daysoff);
avgproduction = sum(TotalProducedEnergy)/365;