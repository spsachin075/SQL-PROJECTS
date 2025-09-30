select * from layoffs;
-- create a duplicate table like layoffs 
create table layoff_cpoy like layoffs;
insert layoff_cpoy select * from layoffs;
select * from layoff_cpoy;
ALTER TABLE layoff_cpoy RENAME TO layoff_copy;

-- Removing duplicates
 select *, 
 row_number() 
 over(partition by company, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions)
 as row_num from layoff_copy;
 
 with duplicate_cte as (
 select *, 
 row_number() 
 over(partition by company, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions)
 as row_num from layoff_copy)
 delete from duplicate_cte where row_num > 1;
 
 
 CREATE TABLE `layoff_copy2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

 select * from layoff_copy2 where row_num > 1;
 Insert into layoff_copy2
 select *, 
 row_number() 
 over(partition by company, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions)
 as row_num from layoff_copy;
 set SQL_SAFE_UPDATES = 0 ;
 Delete from layoff_copy2 where row_num > 1;
 
 
 -- Standardize the Data
 
 set SQL_SAFE_UPDATES = 0 ;
 select company, trim(company) from layoff_copy2;
 update layoff_copy2 set company = trim(company);
 select industry  from layoff_copy2; -- where industry like 'crypto%';
 update layoff_copy2 set industry = 'crypto' where industry like 'crypto%';
 select country from layoff_copy2 order by 1;
 update layoff_copy2 set country = 'United States' where country like 'United States.';
 
 -- Changing  the definition of date 
 
 select `date`-- , str_to_date(`date`, '%m/%d/%Y')
 from layoff_copy2;
 update layoff_copy2 set `date` = str_to_date(`date`, '%m/%d/%Y');
alter table layoff_copy2 modify column `date` date;
 
 select * from layoff_copy2 where total_laid_off is null and percentage_laid_off is null;
 update layoff_copy2 set industry = null where industry = '';
 
 -- removing and rewriting null and blank rows-- 
 
select t1.industry, t2.industry from layoff_copy2 t1
join layoff_copy2 t2 on t1.company = t2.company 
where (t1.industry is null or t1.industry = '') and t2.industry is not null;

update layoff_copy2 t1 join layoff_copy2 t2 on t1.company = t2.company 
set t1.industry = t2.industry where t1.industry is null and t2.industry is not null;

select * from layoff_copy2 where company = 'Airbnb';
 select * from layoff_copy2 where total_laid_off is null and percentage_laid_off is null;
 
 delete  from layoff_copy2 where total_laid_off is null and percentage_laid_off is null;
 
 select * from layoff_copy2;
 alter table layoff_copy2 drop column row_num;
 
 
 