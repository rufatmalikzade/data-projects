--1. Son 3 ayda ümumilikdə ən çox əməliyyat edən müştəri (Musteri adi) və bu müştərinin əməliyyatlarının ümumi məbləğini göstərən sorğu yazın.   
select c.first_name,
        count(t.transaction_id),
        sum(amount)
    from customers c
inner join accounts a 
on c.customer_id=a.customer_id
inner join transactions t
on t.account_id=a.account_id
where t.transaction_date>=add_months(sysdate,-3)
group by c.first_name
order by count(t.transaction_id) desc
fetch next 1 rows only
--2. Hər müştəri üçün son 1 ildə kart hesabından edilən çıxarışların sayını və bu çıxarışların ümumi məbləğini göstərin.
select  c.first_name,
        count(t.transaction_id),
        sum(t.amount)
    from customers c
    inner join accounts a
    on c.customer_id=a.customer_id
    inner join transactions t
    on a.account_id=t.account_id
    where t.transaction_date>=add_months(sysdate,-12)
    and a.account_type='Card Account'
    group by c.first_name
        
--3. Hər müştəri üçün son 6 ay ərzində edilən əməliyyatların sayına görə, ən çox əməliyyat edən hesab növünü müəyyən edin.
select
    customer_id,
    account_type,
    emeliyyat_sayi
from (
    select 
        c.customer_id,
        a.account_type,
        count(t.transaction_id) as emeliyyat_sayi,
        row_number() over(
            partition by c.customer_id
            order by count(t.transaction_id) desc) as rn
    from customers c
    inner join accounts a on c.customer_id=a.customer_id
    inner join transactions t on a.account_id=t.account_id
    where t.transaction_date>=add_months(sysdate,-6)
    group by
        c.customer_id,
        a.account_type
)
where rn = 1
--4. Müştərilərin son 1 ildə yalnız depozit hesabları ilə bağlı etdikləri əməliyyatların ümumi məbləğini təhlil edin.
select sum(t.amount)
    from transactions t
    inner join accounts a
    on a.account_id=t.account_id
    where transaction_date>add_months(sysdate,-12)
    and a.account_type='Deposit Account'
--5. Hər müştəri üçün son 3 ayda, ən çox kart əməliyyatlarını həyata keçirən tarixləri göstərin.      
select *
from (
    select 
        c.customer_id,
        t.transaction_date,
        count(t.transaction_id),
        row_number() over (
            partition by c.customer_id
            order by count(t.transaction_id) desc) as rn
    from customers c
    inner join accounts a 
        on c.customer_id=a.customer_id
    inner join transactions t 
        on a.account_id=t.account_id
    where t.transaction_date>=add_months(sysdate,-3)
      and a.account_type='Card Account'
    group by c.customer_id, 
             t.transaction_date
)
where rn = 1
--6. Aktiv depoziti olan müştərilərin depozit və kredit məlumatlarının siyahısını çıxarmaq:
select d.*,
        l.*
    from deposits d
    inner join loans l
    on d.customer_id=l.customer_id
    where d.end_date>sysdate
--7. Hər müştəri üçün son 1 il ərzində hər ay üzrə ümumi balans və depozit məbləğini göstərmək üçün sorğu yazın:
select c.customer_id,
       sum(a.balance),
       sum(d.deposit_amount),
       to_char(d.start_date,'yyyy-mm')
    from customers c
    inner join accounts a on c.customer_id=a.customer_id
    inner join deposits d on c.customer_id=d.customer_id
    where d.start_date>=add_months(sysdate,-12)
    group by c.customer_id, to_char(d.start_date,'yyyy-mm')
--8. Son 6 ayda ən yüksək kredit məbləğinə sahib olan müştəri haqqında məlumatlar və kredit məbləğini göstərmək.
select c.*,
        l.loan_amount
    from customers c
    inner join loans l
    on c.customer_id=l.customer_id
    where l.start_date>=add_months(sysdate,-6)
    order by l.loan_amount desc
    fetch next 1 rows only
--9. Hər müştərinin son 6 ay ərzində etdiyi ən yüksək məbləğli əməliyyatla bağlı məlumatları (əməliyyat növü, tarix, balans) göstərin.
select c.customer_id,
        t.transaction_type,
        t.transaction_date,
        a.balance,
        t.amount
    from customers c
    inner join accounts a
    on c.customer_id=a.customer_id
    inner join transactions t
    on a.account_id=t.account_id
    where 
    t.amount=(select max(tr.amount) from transactions tr where tr.account_id=a.account_id and tr.transaction_date>=add_months(sysdate,-6))
    and t.transaction_date>=add_months(sysdate,-6)
--10. Müştəri ən çox hansı növ kreditlərə müraciət edir və bu kreditlərin növü ilə müştəriyə təklif olunan ortalama faiz dərəcəsi nə qədər təşkil edir?  
select loan_type,
        count(*),
        avg(interest_rate)
    from loans
    group by loan_type
    order by count(*) desc
    fetch next 1 rows only
--11. Hər müştərinin son 1 ildə açdığı bütün hesabları və bu hesablara görə edilən əməliyyatların ümumi məbləğini göstərmək:
select a.customer_id,
        a.account_type,
        sum(t.amount)
    from accounts a
    inner join transactions t on a.account_id=t.account_id
    where a.date_opened>=add_months(sysdate,-12)
    group by a.customer_id,
        a.account_type
--12. Hər müştəri üçün son 1 ildə hər ay üzrə ümumi balans və depozit məbləğini göstərən sorğu:
select c.customer_id,
       sum(a.balance),
       sum(d.deposit_amount),
       to_char(d.start_date,'yyyy-mm')
    from customers c
    inner join accounts a on c.customer_id=a.customer_id
    inner join deposits d on c.customer_id=d.customer_id
    where d.start_date>=add_months(sysdate,-12)
    group by c.customer_id, to_char(d.start_date,'yyyy-mm')
--13. Hər bir müştəri üçün son 1 ildə ən yüksək depozit məbləği ilə saxlanılan hesab növünü və bu hesabın açılış tarixini tapın.
select *
from (
    select 
        a.customer_id,
        a.account_type,
        a.date_opened,
        d.deposit_amount,
        row_number() over (
            partition by a.customer_id
            order by d.deposit_amount desc
        ) as rn
    from accounts a
    inner join deposits d 
        on a.customer_id=d.customer_id
    where a.date_opened>=add_months(sysdate,-12) )
where rn = 1
--14. Hər müştərinin son 3 ayda kartlar ilə edilən əməliyyatların sayına görə ən aktiv kart növünü müəyyən edin.
select *
from (
        select 
            c.customer_id,
            ca.card_type,
            count(t.transaction_id),
            row_number() over (
                partition by c.customer_id
                order by count(t.transaction_id) desc) as rn
        from customers c
        inner join accounts a 
            on c.customer_id=a.customer_id
        inner join transactions t 
            on a.account_id=t.account_id
        inner join cards ca 
            on c.customer_id=ca.customer_id 
        where t.transaction_date>=add_months(sysdate, -3)
          and a.account_type='Card Account'
        group by c.customer_id, ca.card_type)
where rn = 1
--15. Müştəri statusu aktiv olanların içərisində Müddət bölgüsü üzrə ümumi kredit məbləğlərini hesablayın.

(Müddət bölgüsü dedikdə kreditin verilmə müddəti nəzərdə tutulur (start_date və end_date). Müddət bölgü aşağıdakı kimi olmalıdır.
0-12 ay
13-24 ay
25-48 ay
48 ay+)

select case    
            when months_between(l.end_date,l.start_date) between 0 and 12 then '1-ci bolgu'
            when months_between(l.end_date,l.start_date) between 13 and 24 then '2-ci bolgu'
            when months_between(l.end_date,l.start_date) between 25 and 48 then '3-cu bolgu'
            when months_between(l.end_date,l.start_date) >48 then '4-cu bolgu'
        end as bolguler,
        sum(l.loan_amount)
    from loans l
    inner join customers c
    on c.customer_id=l.customer_id
    where c.status='Active'
    group by (case    
            when months_between(l.end_date,l.start_date) between 0 and 12 then '1-ci bolgu'
            when months_between(l.end_date,l.start_date) between 13 and 24 then '2-ci bolgu'
            when months_between(l.end_date,l.start_date) between 25 and 48 then '3-cu bolgu'
            when months_between(l.end_date,l.start_date) >48 then '4-cu bolgu'
            end)