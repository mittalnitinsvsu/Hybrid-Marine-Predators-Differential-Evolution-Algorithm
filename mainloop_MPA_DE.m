clc;
clear all;
close all;
%% Parameters setting
SearchAgents_no =30;
Max_iteration=500;
for iji=7%1:1:10
    if iji==1;F=('cec01');elseif iji==2;F=('cec02');elseif iji==3;F=('cec03');elseif iji==4;F=('cec04');elseif iji==5;F=('cec05'); ...
     elseif iji==6;F=('cec06');elseif iji==7; F=('cec07'); elseif iji==8; F=('cec08');elseif iji==9; F=('cec09'); ... 
     elseif iji==10; F=('cec10');
     end
function_name=F;% Name of the test function that can be from cec01 t0 cec10
disp(function_name);
no_of_runs=30;

%% MPA_DE_CHCS
cg_curve_MPA_DE=zeros(no_of_runs,Max_iteration);
Best_pos_MPA_DE=[];
Best_score_MPA_DE=zeros(1,no_of_runs);
std_MPA_DE=[];
for j=1:1:no_of_runs
[Best_pos_MPA_DE,Best_scor_MPA_DE,cg_curv_MPA_DE]=MPA_DE_CHCS(function_name,SearchAgents_no,Max_iteration);

cg_curve_MPA_DE(j,:)=cg_curv_MPA_DE;
Best_position_MPA_DE(j,:)=Best_pos_MPA_DE;
Best_score_MPA_DE(1,j)=Best_scor_MPA_DE;
end
a_MPA_DE=sum(cg_curve_MPA_DE);
b_MPA_DE=(a_MPA_DE/no_of_runs);
sorted_MPA_DE=sort(Best_score_MPA_DE);
Best_MPA_DE=sorted_MPA_DE(1);
Worst_MPA_DE=sorted_MPA_DE(:,end);
avg_MPA_DE=mean(Best_score_MPA_DE)
median_MPA_DE=median(Best_score_MPA_DE);
std_MPA_DE=std(Best_score_MPA_DE);
Output_MPA_DE=[Best_MPA_DE Worst_MPA_DE avg_MPA_DE median_MPA_DE std_MPA_DE]


figure(iji)
x=1:1:Max_iteration;
%y=1:1:Max_iteration;
plot(x,b_MPA_DE(1:Max_iteration),'-r','LineWidth',2)


% Set zoom-inlimits based on your image
%xlim([0 50]);  % Early iterations
%ylim([0 2000]);  % Based on your fMin values  


title('Convergence Curve')
xlabel('iteration');
ylabel('Best')
legend('MPA-DE')

saveas(gcf,strcat('Conver_curve_CEC',num2str(iji),'.fig'))


end



if iji==1;
save cec01-result
end

if iji==2;
save cec02-result
end

if iji==3;
save cec03-result
end

if iji==4;
save cec04-result
end

if iji==5;
save cec05-result
end

if iji==6;
save cec06-result
end

if iji==7;
save cec07-result
end

if iji==8;
save cec08-result
end

if iji==9;
save cec09-result
end

if iji==10;
save cec10-result
end
% %end
% %close all;