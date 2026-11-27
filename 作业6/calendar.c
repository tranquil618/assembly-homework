#include<stdio.h>


// 判断是闰年还是平年
int is_leap_year(int year)
{
    return (year%400==0)||((year%4==0)&&(year%100!=0));
}

// 计算月份天数
int get_month_days(int year,int month)
{
    int days[]={31,28,31,30,31,30,31,31,30,31,30,31};

    if(is_leap_year(year)&&month==2){
        return 29;
    }
    else{
        return days[month-1];
    }
}

// 月初星期函数
int get_first_weekday(int year,int month)
{
    int y=year-1;
    int weekday=(y+y/4-y/100+y/400+1)%7;
    int m=1;

    while(m<month){
        weekday+=get_month_days(year,m);
        m++;
    }

    return weekday%7;
}

// 打印日历
void print_calendar(int year,int month)
{
    int days=get_month_days(year,month);
    int first=get_first_weekday(year,month);
    int i;
    int day=1;

    printf("\n%d-%02d\n",year,month);
    printf("Su Mo Tu We Th Fr Sa \n");

    for(i=0;i<first;i++){
        printf("   ");
    }



    while(day<=days){
        printf("%2d ",day);
        if((first+day)%7==0){
            printf("\n");
        }
        day++;
    }

    if((first+days)%7!=0)
        printf("\n");
}

int main()
{
    int year;
    int month;

    printf("Please input year (1900-2099): ");
    if (scanf("%d",&year)!=1||year<1900||year>2099){
        printf("Invalid input.\n");
        return 1;
    }

    printf("Please input month (1-12): ");
    if (scanf("%d",&month)!=1||month<1||month>12){
        printf("Invalid input.\n");
        return 1;
    }

    print_calendar(year,month);

    return 0;
}


