select * from airbnbnyc;
select avg(price) from airbnbnyc;
select avg(number_of_reviews) from airbnbnyc;


/*average cost per borough*/
select neighbourhood_group,round(avg(price),2) as avgs 
from airbnbnyc 
group by neighbourhood_group 
order by avgs;
/*neighbourhood demands based on review activity*/
with cte as 
(select neighbourhood, sum(number_of_reviews) as demand_strength 
from airbnbnyc 
group by neighbourhood
having demand_strength>1000
)

select neighbourhood,
(
(demand_strength-min(demand_strength)over())/(max(demand_strength)over()-min(demand_strength)over())
)*100 as scaled 
from cte 
group by neighbourhood 
order by scaled desc;
/*Influence of room type on pricing*/
select room_type,avg(price) as avg_price 
from airbnbnyc 
group by room_type 
order by avg_price desc;
/*Neighbourhoods with good balance of price and review*/
with cte_price as
(select 
	avg(price) as average1 
    from airbnbnyc
),
 cte_review as
(select 
	avg(number_of_reviews) as average2
    from airbnbnyc
)
select distinct neighbourhood,count(*) as total_counts 
from airbnbnyc 
where price<=(select average1 from cte_price) and number_of_reviews>=(select average2 from cte_review);
/*Listing Price Vs. number of reviews*/
with cte_price as
(select 
	avg(price) as average1 
    from airbnbnyc
),
 cte_review as
(select 
	avg(number_of_reviews) as average2
    from airbnbnyc
)
select neighbourhood_group,neighbourhood,room_type,price,number_of_reviews,
case when 
	price>(select average1 from cte_price) and number_of_reviews<(select average2 from cte_review) then 'YES' else 'NO' end as receiving_few_reviews
 from airbnbnyc;

/*Airbnb listing count per host*/
select host_name,host_id,count(*) as counts,round(avg(price),2) as avg_price, avg(number_of_reviews) as avg_reviews,avg(availability_365) as avg_availability
from airbnbnyc 
group by host_name,host_id 
having count(*) >20 
order by counts desc;
/*pricing and demand based on availability*/
with cte1 as
(select avg(availability_365) as avg_availability 
	from airbnbnyc
),
cte2 as
(select price ,number_of_reviews,
	case when availability_365>(select avg_availability from cte1) 
	then  'HIGH' 
	else 'LOW' end as availability
from airbnbnyc )
select avg(price) as avg_price,avg(number_of_reviews) as avg_reviews,availability 
from cte2 
group by availability;
/*borough highest listing concentration with premium price*/
with cte1 as 
(select avg(price) as avg_price
	from airbnbnyc
)
select neighbourhood_group,count(*) as listing_concentration 
from airbnbnyc 
where price>(select avg_price from cte1) 
group by neighbourhood_group 
order by listing_concentration desc 
limit 1;
/*Oversaturated Neighbourhood*/
with cte as 
(select avg(number_of_reviews) as avg_reviews from airbnbnyc),
cte2 as 
(select 
*,case when number_of_reviews> (select avg_reviews from cte) 
then 'High Demand' 
else 'Low Demand'end as demand 
from airbnbnyc) 
select neighbourhood,demand,count(*) as saturation,row_number() over(partition by demand  
order by count(*) desc) from cte2 
where demand='Low Demand' 
group by demand,neighbourhood 
having saturation>1000 
order by demand desc,saturation desc;