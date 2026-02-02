USE imdb;

/* Now that you have imported the data sets, let’s explore some of the tables. 
 To begin with, it is beneficial to know the shape of the tables and whether any column has null values.
 Further in this segment, you will take a look at 'movies' and 'genre' tables.*/

-- Segment 1:

-- Q1. Find the total number of rows in each table of the schema?
-- Type your code below:
SELECT COUNT(m.id) AS rows_in_movies,
       COUNT(n.id) AS rows_in_names, 
       COUNT(rm.movie_id) AS rows_in_role_mapping,
       COUNT(g.movie_id) AS rows_in_genre, 
       COUNT(r.movie_id) AS rows_in_ratings
FROM movie AS m
JOIN genre AS g
     ON m.id = g.movie_id
JOIN ratings AS r
     ON m.id = r.movie_id
JOIN director_mapping AS d
     ON m.id = d.movie_id
JOIN role_mapping AS rm
     ON m.id = rm.movie_id
JOIN names AS n
     ON n.id = rm.name_id;

-- Q2. Which columns in the movie table have null values?
-- Type your code below:
SELECT 
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END) AS null_titles,
    SUM(CASE WHEN YEAR IS NULL THEN 1 ELSE 0 END) AS null_year,
	SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END) AS null_date_published,
	SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END) AS null_duration,
	SUM(CASE WHEN worlwide_gross_income IS NULL THEN 1 ELSE 0 END) AS null_worldwide_gross_income,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END) AS null_language,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END) null_production_comp
FROM movie;

-- Now as you can see four columns of the movie table has null values. Let's look at the at the movies released each year. 
-- Q3. Find the total number of movies released each year? How does the trend look month wise? (Output expected)

/* Output format for the first part:

+---------------+-------------------+
| Year			|	number_of_movies|
+-------------------+----------------
|	2017		|	2134			|
|	2018		|		.			|
|	2019		|		.			|
+---------------+-------------------+


Output format for the second part of the question:
+---------------+-------------------+
|	month_num	|	number_of_movies|
+---------------+----------------
|	1			|	 134			|
|	2			|	 231			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT 
  m.year, 
  count(m.title) AS number_of_movies 
FROM 
  movie m 
GROUP BY 
  m.year 
ORDER BY 
  m.year;
SELECT 
  month(m.date_published) AS month_num, 
  count(m.title) AS number_of_movies 
FROM 
  movie m 
GROUP BY 
  MONTH(m.date_published) 
ORDER BY 
  MONTH(m.date_published);

/*The highest number of movies is produced in the month of March.
So, now that you have understood the month-wise trend of movies, let’s take a look at the other details in the movies table. 
We know USA and India produces huge number of movies each year. Lets find the number of movies produced by USA or India for the last year.*/
  
-- Q4. How many movies were produced in the USA or India in the year 2019??
-- Type your code below:

SELECT COUNT(id) as movies_in_2019
FROM movie
WHERE country = 'USA' OR country = 'India'
      AND year = '2019' ;

/* USA and India produced more than a thousand movies(you know the exact number!) in the year 2019.
Exploring table Genre would be fun!! 
Let’s find out the different genres in the dataset.*/

-- Q5. Find the unique list of the genres present in the data set?
-- Type your code below:
SELECT 
	DISTINCT genre as distinct_genre
FROM genre;

/* So, RSVP Movies plans to make a movie of one of these genres.
Now, wouldn’t you want to know which genre had the highest number of movies produced in the last year?
Combining both the movie and genres table can give more interesting insights. */

-- Q6.Which genre had the highest number of movies produced overall?
-- Type your code below:

SELECT g.genre
FROM genre g
JOIN movie m ON g.movie_id = m.id
GROUP BY g.genre
ORDER BY COUNT(m.id) desc
LIMIT 1;

/* So, based on the insight that you just drew, RSVP Movies should focus on the ‘Drama’ genre. 
But wait, it is too early to decide. A movie can belong to two or more genres. 
So, let’s find out the count of movies that belong to only one genre.*/

-- Q7. How many movies belong to only one genre?
-- Type your code below:
SELECT COUNT(movie_id) as movie_count,
       g.genre
FROM genre AS g
GROUP BY g.genre;

/* There are more than three thousand movies which has only one genre associated with them.
So, this figure appears significant. 
Now, let's find out the possible duration of RSVP Movies’ next project.*/

-- Q8.What is the average duration of movies in each genre? 
-- (Note: The same movie can belong to multiple genres.)


/* Output format:

+---------------+-------------------+
| genre			|	avg_duration	|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT 
	g.genre,
    ROUND(AVG(m.duration),2) AS avg_duration
FROM genre AS g
JOIN movie AS m
	ON g.movie_id = m.id
GROUP BY g.genre;

/* Now you know, movies of genre 'Drama' (produced highest in number in 2019) has the average duration of 106.77 mins.
Lets find where the movies of genre 'thriller' on the basis of number of movies.*/

-- Q9.What is the rank of the ‘thriller’ genre of movies among all the genres in terms of number of movies produced? 
-- (Hint: Use the Rank function)


/* Output format:
+---------------+-------------------+---------------------+
| genre			|		movie_count	|		genre_rank    |	
+---------------+-------------------+---------------------+
|drama			|	2312			|			2		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
WITH GenreCounts AS (
    SELECT g.genre,
           COUNT(m.id) AS movie_count
    FROM genre g
    JOIN movie m ON g.movie_id = m.id
    GROUP BY g.genre
),
RankedGenres AS (
    SELECT genre,
           movie_count,
           RANK() OVER (ORDER BY movie_count DESC) AS genre_rank
    FROM GenreCounts
)
SELECT genre,
       movie_count,
       genre_rank
FROM RankedGenres
WHERE genre = 'thriller';

/*Thriller movies is in top 3 among all genres in terms of number of movies
 In the previous segment, you analysed the movies and genres tables. 
 In this segment, you will analyse the ratings table as well.
To start with lets get the min and max values of different columns in the table*/




-- Segment 2:




-- Q10.  Find the minimum and maximum values in  each column of the ratings table except the movie_id column?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
| min_avg_rating|	max_avg_rating	|	min_total_votes   |	max_total_votes 	 |min_median_rating|min_median_rating|
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
|		0		|			5		|	       177		  |	   2000	    		 |		0	       |	8			 |
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+*/
-- Type your code below:

SELECT MIN(avg_rating) AS min_avg_rating,
       MAX(avg_rating) AS max_avg_rating,
       MIN(total_votes) AS min_total_votes,
       MAX(total_votes) AS max_total_votes,
       MIN(median_rating) AS min_median_rating,
       MAX(median_rating) AS max_median_rating
FROM ratings;

/* So, the minimum and maximum values in each column of the ratings table are in the expected range. 
This implies there are no outliers in the table. 
Now, let’s find out the top 10 movies based on average rating.*/

-- Q11. Which are the top 10 movies based on average rating?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		movie_rank    |
+---------------+-------------------+---------------------+
| Fan			|		9.6			|			5	  	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:
-- It's ok if RANK() or DENSE_RANK() is used too

SELECT 
	m.title,
    avg_rating,
    RANK() OVER(ORDER BY r.avg_rating DESC) AS movie_rank
FROM movie as m
JOIN ratings as r 
on m.id = r.movie_id
LIMIT 10;

/* Do you find you favourite movie FAN in the top 10 movies with an average rating of 9.6? If not, please check your code again!!
So, now that you know the top 10 movies, do you think character actors and filler actors can be from these movies?
Summarising the ratings table based on the movie counts by median rating can give an excellent insight.*/

-- Q12. Summarise the ratings table based on the movie counts by median ratings.
/* Output format:

+---------------+-------------------+
| median_rating	|	movie_count		|
+-------------------+----------------
|	1			|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
-- Order by is good to have

SELECT r.median_rating,
       COUNT(m.title) AS movie_count
FROM movie m
JOIN ratings r ON m.id = r.movie_id
GROUP BY r.median_rating
ORDER BY r.median_rating;

/* Movies with a median rating of 7 is highest in number. 
Now, let's find out the production house with which RSVP Movies can partner for its next project.*/

-- Q13. Which production house has produced the most number of hit movies (average rating > 8)??
/* Output format:
+------------------+-------------------+---------------------+
|production_company|movie_count	       |	prod_company_rank|
+------------------+-------------------+---------------------+
| The Archers	   |		1		   |			1	  	 |
+------------------+-------------------+---------------------+*/
-- Type your code below:
SELECT m.production_company, count(m.id) AS movie_count,
       RANK() OVER(ORDER BY count(m.id) DESC) AS prod_company_rank
FROM movie AS m
JOIN ratings AS r
     ON m.id = r.movie_id
WHERE r.avg_rating > 8 AND m.production_company IS NOT NULL
GROUP BY m.production_company
LIMIT 1;

-- It's ok if RANK() or DENSE_RANK() is used too
-- Answer can be Dream Warrior Pictures or National Theatre Live or both

-- Q14. How many movies released in each genre during March 2017 in the USA had more than 1,000 votes?
/* Output format:

+---------------+-------------------+
| genre			|	movie_count		|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT g.genre,
	COUNT(m.id) as movie_count
	FROM genre AS g
JOIN movie AS m
ON m.id = g.movie_id
JOIN ratings AS r 
ON m.id = r.movie_id
WHERE total_votes > 1000  AND
      m.country = "USA"
GROUP BY genre
ORDER BY movie_count DESC;

-- Lets try to analyse with a unique problem statement.
-- Q15. Find movies of each genre that start with the word ‘The’ and which have an average rating > 8?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		genre	      |
+---------------+-------------------+---------------------+
| Theeran		|		8.3			|		Thriller	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
-- Type your code below:

SELECT m.title, round(AVG(r.avg_rating),2) AS avg_rating, g.genre
FROM movie m
JOIN ratings r ON m.id = r.movie_id
JOIN genre g ON m.id = g.movie_id
WHERE m.title LIKE 'The%' AND r.avg_rating > 8
GROUP BY m.title, g.genre;

-- Trying with the median rating
SELECT m.title, round(AVG(r.median_rating),2) AS median_avg_rating, g.genre
FROM movie m
JOIN ratings r ON m.id = r.movie_id
JOIN genre g ON m.id = g.movie_id
WHERE m.title LIKE 'The%' AND r.median_rating > 8
GROUP BY m.title, g.genre;

-- You should also try your hand at median rating and check whether the ‘median rating’ column gives any significant insights.
-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?
-- Type your code below:

SELECT 
    COUNT(movie_id) AS number_of_movies
FROM
    ratings AS r
        JOIN
    movie AS m ON r.movie_id = m.id
WHERE
    median_rating = 8 AND m.date_published > '2018-04-01'
       AND m.date_published <'2019-04-01';

-- Once again, try to solve the problem given below.
-- Q17. Do German movies get more votes than Italian movies? 
-- Hint: Here you have to find the total number of votes for both German and Italian movies.
-- Type your code below:
SELECT 
    country,
    SUM(total_votes) AS avg_votes
FROM movie AS m
JOIN ratings AS r
ON m.id = r.movie_id
WHERE 
    country IN ('Germany', 'Italy')
GROUP BY country;

-- Answer is Yes

/* Now that you have analysed the movies, genres and ratings tables, let us now analyse another table, the names table. 
Let’s begin by searching for null values in the tables.*/




-- Segment 3:



-- Q18. Which columns in the names table have null values??
/*Hint: You can find null values for individual columns or follow below output format
+---------------+-------------------+---------------------+----------------------+
| name_nulls	|	height_nulls	|date_of_birth_nulls  |known_for_movies_nulls|
+---------------+-------------------+---------------------+----------------------+
|		0		|			123		|	       1234		  |	   12345	    	 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:

WITH nameNulls AS(
  SELECT 
    count(*) AS name_nulls 
  FROM 
    names 
  WHERE 
    name IS NULL
), 
heightNulls AS (
  SELECT 
    count(*) AS height_nulls 
  FROM 
    names 
  WHERE 
    height IS NULL
), 
DOBnulls AS (
  SELECT 
    count(*) AS date_of_birth_nulls 
  FROM 
    names 
  WHERE 
    date_of_birth IS NULL
), 
KFmoviesnulls AS (
  SELECT
    count(*) AS known_for_movies_nulls 
  FROM 
    names 
  WHERE 
    known_for_movies IS NULL
) 
SELECT 
  (
    SELECT 
      name_nulls 
    FROM 
      nameNulls
  ) AS name_nulls, 
  (
    SELECT 
      height_nulls 
    FROM 
      heightNulls
  ) AS height_nulls, 
  (
    SELECT 
      date_of_birth_nulls 
    FROM 
      DOBnulls
  ) AS date_of_birth_nulls, 
  (
    SELECT  
      known_for_movies_nulls 
    FROM 
      KFmoviesnulls
  ) AS known_for_movies_nulls;


/* There are no Null value in the column 'name'.
The director is the most important person in a movie crew. 
Let’s find out the top three directors in the top three genres who can be hired by RSVP Movies.*/

-- Q19. Who are the top three directors in the top three genres whose movies have an average rating > 8?
-- (Hint: The top three genres would have the most number of movies with an average rating > 8.)
/* Output format:

+---------------+-------------------+
| director_name	|	movie_count		|
+---------------+-------------------|
|James Mangold	|		4			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT n.name AS director_name,
       COUNT(dm.name_id) AS movie_count
FROM director_mapping AS dm
JOIN names AS n
     ON dm.name_id = n.id
JOIN ratings 
     USING (movie_id)
WHERE avg_rating > 8
GROUP BY n.name
ORDER BY COUNT(dm.name_id) DESC
LIMIT 3;

/* James Mangold can be hired as the director for RSVP's next project. Do you remeber his movies, 'Logan' and 'The Wolverine'. 
Now, let’s find out the top two actors.*/

-- Q20. Who are the top two actors whose movies have a median rating >= 8?
/* Output format:

+---------------+-------------------+
| actor_name	|	movie_count		|
+-------------------+----------------
|Christain Bale	|		10			|
|	.			|		.			|
+---------------+-------------------+ */
-- Type your code below:
SELECT 
	n.name AS actor_name,
    COUNT(m.id) as movie_count
FROM 
	names as n
JOIN director_mapping AS dm
ON n.id = dm.name_id
JOIN movie AS m
ON m.id = dm.movie_id
JOIN ratings AS r 
ON m.id = r.movie_id
WHERE avg_rating >=8
GROUP BY n.name
ORDER BY movie_count DESC;

/* Have you find your favourite actor 'Mohanlal' in the list. If no, please check your code again. 
RSVP Movies plans to partner with other global production houses. 
Let’s find out the top three production houses in the world.*/

-- Q21. Which are the top three production houses based on the number of votes received by their movies?
/* Output format:
+------------------+--------------------+---------------------+
|production_company|vote_count			|		prod_comp_rank|
+------------------+--------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:

SELECT *, ROW_NUMBER() OVER () AS prod_comp_rank from (SELECT m.production_company AS production_company,
       SUM(r.total_votes) AS vote_count
       FROM  movie m
JOIN ratings r ON m.id = r.movie_id
GROUP BY m.production_company
ORDER BY vote_count desc) as a 
LIMIT 3;

/*Yes Marvel Studios rules the movie world.
So, these are the top three production houses based on the number of votes received by the movies they have produced.

Since RSVP Movies is based out of Mumbai, India also wants to woo its local audience. 
RSVP Movies also wants to hire a few Indian actors for its upcoming project to give a regional feel. 
Let’s find who these actors could be.*/

-- Q22. Rank actors with movies released in India based on their average ratings. Which actor is at the top of the list?
-- Note: The actor should have acted in at least five Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actor_name	|	total_votes		|	movie_count		  |	actor_avg_rating 	 |actor_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Yogi Babu	|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:


SELECT n.name AS actor_name,
       SUM(r.total_votes) AS total_votes, 
       COUNT(m.id) AS movie_count,
       ROUND(SUM(r.avg_rating * r.total_votes) /SUM(r.total_votes),2) AS actress_avg_rating,
       RANK() OVER(ORDER BY AVG(r.avg_rating) DESC, SUM(r.total_votes) DESC) AS actor_rank
FROM names AS n
JOIN role_mapping AS rm ON n.id = rm.name_id
JOIN movie AS m ON rm.movie_id = m.id
JOIN ratings AS r ON r.movie_id = m.id
GROUP BY n.name
HAVING COUNT(m.id) >= 5
ORDER BY actress_avg_rating DESC, total_votes DESC;

-- Top actor is Vijay Sethupathi

-- Q23.Find out the top five actresses in Hindi movies released in India based on their average ratings? 
-- Note: The actresses should have acted in at least three Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	actress_avg_rating 	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Tabu		|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:
        
WITH hm as 
(
SELECT * 
FROM movie AS m
WHERE m.languages LIKE "%Hindi%"
AND country LIKE "%India%"
),
act_stats AS 
(
SELECT
 n.name AS actress_name,
 SUM(r.total_votes) AS total_votes,
 count(*) AS movie_count,
 ROUND(SUM(r.avg_rating * r.total_votes) /SUM(r.total_votes),2) AS actress_avg_rating
FROM hm
 JOIN role_mapping AS rm
 ON hm.id = rm.movie_id
 JOIN names AS n 
 ON rm.name_id = n.id
 JOIN ratings AS r 
 ON hm.id = r.movie_id
WHERE rm.category = "actress"
GROUP BY n.name
HAVING movie_count >=3
)
SELECT *,
 DENSE_RANK() OVER(ORDER BY actress_avg_rating DESC, total_votes DESC) AS actress_rank
  FROM act_stats
LIMIT 5;

/* Taapsee Pannu tops with average rating 7.74. 
Now let us divide all the thriller movies in the following categories and find out their numbers.*/


/* Q24. Select thriller movies as per avg rating and classify them in the following category: 

			Rating > 8: Superhit movies
			Rating between 7 and 8: Hit movies
			Rating between 5 and 7: One-time-watch movies
			Rating < 5: Flop movies
--------------------------------------------------------------------------------------------*/
-- Type your code below:

SELECT
    m.title,
    CASE
        WHEN AVG(r.avg_rating) > 8 THEN 'Superhit movies'
        WHEN AVG(r.avg_rating) BETWEEN 7 AND 8 THEN 'Hit movies'
        WHEN AVG(r.avg_rating) BETWEEN 5 AND 7 THEN 'One-time-watch movies'
        ELSE 'Flop movies'
    END AS classification
FROM movie m
JOIN ratings r ON m.id = r.movie_id
JOIN genre g ON m.id = g.movie_id
WHERE g.genre = 'Thriller'
GROUP BY m.id, m.title
ORDER BY avg_rating DESC;

/* Until now, you have analysed various tables of the data set. 
Now, you will perform some tasks that will give you a broader understanding of the data in this segment.*/

-- Segment 4:

-- Q25. What is the genre-wise running total and moving average of the average movie duration? 
-- (Note: You need to show the output table in the question.) 
/* Output format:
+---------------+-------------------+---------------------+----------------------+
| genre			|	avg_duration	|running_total_duration|moving_avg_duration  |
+---------------+-------------------+---------------------+----------------------+
|	comdy		|			145		|	       106.2	  |	   128.42	    	 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
+---------------+-------------------+---------------------+----------------------+*/
-- Type your code below:
    
WITH genre_avg_duration AS (  
    SELECT 
        g.genre,
        ROUND(AVG(m.duration), 2) AS avg_duration  
    FROM 
        movie AS m
    INNER JOIN 
        genre AS g ON m.id = g.movie_id
    GROUP BY 
        g.genre   
	)
	SELECT 
		genre,
		avg_duration,
		SUM(avg_duration) OVER (ORDER BY genre ROWS UNBOUNDED PRECEDING) AS running_total_duration,  -- Calculating the running total of the average durations for genres, ordered alphabetically.
		AVG(avg_duration) OVER (ORDER BY genre ROWS BETWEEN 10 PRECEDING AND CURRENT ROW) AS moving_avg_duration  -- Computing the moving average of the average durations over a window of the current row and the 10 preceding rows. Adjusted from ROWS 10 PRECEDING to ROWS BETWEEN 10 PRECEDING AND CURRENT ROW to match standard SQL window function syntax.
	FROM 																												
		genre_avg_duration
	ORDER BY 
		genre;


-- Round is good to have and not a must have; Same thing applies to sorting


-- Let us find top 5 movies of each year with top 3 genres.

-- Q26. Which are the five highest-grossing movies of each year that belong to the top three genres? 
-- (Note: The top 3 genres would have the most number of movies.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| genre			|	year			|	movie_name		  |worldwide_gross_income|movie_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	comedy		|			2017	|	       indian	  |	   $103244842	     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

WITH genre_count as (
  SELECT 
    genre, 
    COUNT(*) AS movie_count 
  FROM 
    genre 
  Group by 
    genre 
  order by 
    movie_count desc 
  LIMIT 
    3
), top_gross_movie as(
  SELECT 
    g.genre, 
    m.year, 
    m.title as movie_name, 
    m.worlwide_gross_income, 
    ROW_NUMBER() OVER(
      PARTITION BY g.genre, 
      m.year 
      ORDER BY 
        m.worlwide_gross_income DESC
    ) as movie_rank 
  FROM 
    movie as m 
    JOIN genre as g ON m.id = g.movie_id 
  WHERE 
    g.genre IN (
      SELECT 
        genre 
      from 
        genre_count
    )
) 
SELECT 
  genre, 
  year, 
  movie_name, 
  worlwide_gross_income, 
  movie_rank 
FROM 
  top_gross_movie 
WHERE 
  movie_rank <= 5 
ORDER BY 
  genre, 
  year, 
  movie_rank;


-- Top 3 Genres based on most number of movies

-- Finally, let’s find out the names of the top two production houses that have produced the highest number of hits among multilingual movies.
-- Q27.  Which are the top two production houses that have produced the highest number of hits (median rating >= 8) among multilingual movies?
/* Output format:
+-------------------+-------------------+---------------------+
|production_company |movie_count		|		prod_comp_rank|
+-------------------+-------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
-- Type your code below:
SELECT 
  m.production_company, 
  count(m.title) AS movie_count, 
  RANK() OVER(
    ORDER BY 
      count(m.title) DESC
  ) AS prod_comp_rank 
FROM 
  movie m 
  JOIN ratings r ON m.id = r.movie_id 
WHERE 
  POSITION(',' IN m.languages)> 0 
  AND r.median_rating >= 8 
  AND production_company IS NOT NULL 
GROUP BY 
  m.production_company 
ORDER BY 
  movie_count DESC 
LIMIT 2;

-- Multilingual is the important piece in the above question. It was created using POSITION(',' IN languages)>0 logic
-- If there is a comma, that means the movie is of more than one language


-- Q28. Who are the top 3 actresses based on number of Super Hit movies (average rating >8) in drama genre?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |actress_avg_rating	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Laura Dern	|			1016	|	       1		  |	   9.60			     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
-- Type your code below:

WITH actress_summary AS (  
    SELECT 
        n.NAME AS actress_name,
        SUM(r.total_votes) AS total_votes,  
        COUNT(r.movie_id) AS movie_count,   
        ROUND(SUM(r.avg_rating * r.total_votes) / SUM(r.total_votes), 2) AS actress_avg_rating
    FROM 
        movie AS m
    INNER JOIN 
        ratings AS r ON m.id = r.movie_id
    INNER JOIN 
        role_mapping AS rm ON m.id = rm.movie_id
    INNER JOIN 
        names AS n ON rm.name_id = n.id
    INNER JOIN 
        genre AS g ON m.id = g.movie_id
    WHERE 
        rm.category = 'ACTRESS'
        AND r.avg_rating > 8
        AND g.genre = 'Drama'  
    GROUP BY 
        n.NAME   
)
SELECT 
    actress_name,
    total_votes,
    movie_count,
    actress_avg_rating,
    RANK() OVER (ORDER BY movie_count DESC) AS actress_rank  
FROM 
    actress_summary  
ORDER BY 
    actress_rank   
LIMIT 3;

/* Q29. Get the following details for top 9 directors (based on number of movies)
Director id
Name
Number of movies
Average inter movie duration in days
Average movie ratings
Total votes
Min rating
Max rating
total movie durations

Format:
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
| director_id	|	director_name	|	number_of_movies  |	avg_inter_movie_days |	avg_rating	| total_votes  | min_rating	| max_rating | total_duration |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
|nm1777967		|	A.L. Vijay		|			5		  |	       177			 |	   5.65	    |	1754	   |	3.7		|	6.9		 |		613		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+

--------------------------------------------------------------------------------------------*/
-- Type you code below:

WITH rankings AS  (SELECT dm.name_id,
	n.name,
    m.date_published,
    ROW_NUMBER() OVER (PARTITION BY n.name ORDER BY m.date_published) AS local_ranking,
    ROW_NUMBER() OVER (PARTITION BY n.name ORDER BY m.date_published) -1 AS local_ranking_lag1
FROM director_mapping as dm
JOIN movie as m 
ON dm.movie_id = m.id
JOIN names as n 
on dm.name_id = n.id
JOIN ratings as r 
ON m.id = r.movie_id
),
avg_movie_days as (SELECT 
	ra.name_id as director_id,
	ra.name as director_name,
  ROUND(AVG(datediff(rb.date_published, ra.date_published)),2) as avg_inter_movie_days
    from rankings as ra
    JOIN rankings as rb
    ON ra.name_id = rb.name_id AND
    ra.name = rb.name AND
    ra.local_ranking = rb.local_ranking_lag1
    GROUP BY ra.name_id, ra.name
    )
SELECT
	dm.name_id,
    n.name as director_name,
    AVG(r.avg_rating) as avg_rating,
    SUM(r.total_votes) as total_votes,
    MIN(r.avg_rating) as min_rating,
    MAX(r.avg_rating) as max_rating,
    COUNT(*) as movie_count,
    amd.avg_inter_movie_days,
    SUM(m.duration) as total_duration
FROM director_mapping as dm
JOIN movie as m 
ON dm.movie_id = m.id
JOIN avg_movie_days as amd 
ON dm.name_id = amd.director_id
JOIN names as n 
on dm.name_id = n.id
JOIN ratings as r 
ON m.id = r.movie_id
group by dm.name_id, n.name
ORDER BY movie_count desc
LIMIT 9;