/* Ami Newman SQL Project, August 15th 2026 */

Use Chinook

-- 1. Identify the top 10 artists by total sales revenue between July 2011 and June 2012, excluding video tracks.
SELECT TOP 10 WITH TIES
	A.Name AS ArtistName
	,SUM(IL.UnitPrice * IL.Quantity) AS [Total]
FROM Artist A
JOIN Album AL
	ON AL.ArtistId = A.ArtistId
JOIN Track T
	ON T.AlbumId = AL.AlbumId
	AND T.MediaTypeId <> 3
JOIN InvoiceLine IL
	ON IL.TrackId = T.TrackId
JOIN Invoice I
	ON I.InvoiceId = IL.InvoiceId
WHERE I.InvoiceDate BETWEEN '7/1/2011' AND '6/30/2012'
GROUP BY A.Name
ORDER BY Total DESC

-- 2. Analyze sales support agent performance by calendar year and quarter from January 2010 through June 2012. Report highest sales
-- number of sales, and total revenue.
SELECT
	E.FirstName+' '+E.LastName AS [Employee Name]
	,YEAR(InvoiceDate) AS [Calendar Year]
	,CASE DATEPART(QUARTER,I.InvoiceDate)
		WHEN 1 THEN 'First'
		WHEN 2 THEN 'Second'
		WHEN 3 THEN 'Third'
		WHEN 4 THEN 'Fourth'
		END AS [Sales Quarter]
	,MAX(I.Total) AS [Highest Sale]
	,COUNT(I.Total) AS [Number of Sales]
	,SUM(I.Total) AS [Total Sales]
FROM
Employee E
JOIN Customer C
	ON C.SupportRepId = E.EmployeeId
JOIN Invoice I
	ON I.CustomerId = C.CustomerId
WHERE I.InvoiceDate BETWEEN '1/1/2010' AND '6/30/2012'
GROUP BY
	E.FirstName
	,E.LastName
	,YEAR(InvoiceDate)
	,DATEPART(QUARTER,I.InvoiceDate)
ORDER BY [Employee Name],[Calendar Year],DATEPART(QUARTER,I.InvoiceDate)

-- 3. Identify duplicate playlists based on playlist name and higher Playlist IDs, including any assoicated Track IDs.
SELECT
	P.Name AS [Playlist Name]
	,P.PlaylistId AS [Playlist ID]
	,PT.TrackId AS [Track ID]
FROM Playlist P
LEFT JOIN PlaylistTrack PT
	ON PT.PlaylistId = P.PlaylistId
WHERE EXISTS(
SELECT *
FROM Playlist P2
GROUP BY P2.Name
HAVING COUNT(*)>1
AND MAX(P2.PlaylistId) = P.PlaylistId
)

-- 4. Evaluate artist popularity across customer countries from July 2009 through June 2013. Compare total and unique tracks sold, 
-- calculate revenue, and distinguish between audio and video tracks. 
SELECT 
	Country
	,A.Name AS [Artist Name]
	,COUNT(*) AS [Track Count]
	,COUNT(DISTINCT T.Name) AS [Unique Track Count]
	,COUNT(*) - COUNT(DISTINCT T.Name) AS [Count Difference]
	,SUM(IL.UnitPrice * IL.Quantity) AS [Total Revenue]
	,CASE WHEN M.MediaTypeId = 3 THEN 'Video' ELSE 'Audio' END AS [Media Type]
FROM Customer C
JOIN Invoice I
	ON I.CustomerId = C.CustomerId
JOIN InvoiceLine IL
	ON IL.InvoiceId = I.InvoiceId
JOIN Track T
	ON T.TrackId = IL.TrackId
JOIN Album AL
	ON AL.AlbumId = T.AlbumId
JOIN Artist A
	ON A.ArtistId = AL.ArtistId
JOIN MediaType M
	ON M.MediaTypeId = T.MediaTypeId
WHERE I.InvoiceDate BETWEEN '7/1/2009' AND '6/30/2013'
GROUP BY
	Country
	,A.Name
	,CASE WHEN M.MediaTypeId = 3 THEN 'Video' ELSE 'Audio' END

ORDER BY
	Country
	,[Track Count] DESC
	,A.Name

-- 5. Generate employee birthday reports for 2016. Calculate the weekday of each birthday and adjust weekend celebrations to the
-- the following Monday. 
SELECT
	FirstName +' '+ LastName AS [FullName]
	,CONVERT(varchar, BirthDate,101) AS [Birth Date]
	,CONVERT(varchar, DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate)),101) AS [Birth Day 2016]
	,DATENAME(weekday,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))) AS [Birth Day of Week]
	,CONVERT(varchar,(CASE
		WHEN DATEPART(weekday,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))) = 1
		THEN DATEADD(DAY,1,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate)))
		WHEN DATEPART(weekday,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))) = 7
		THEN DATEADD(DAY,2,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate)))
		ELSE DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))
		END), 101) AS [Celebration Date]
	,DATENAME(weekday,(CASE
		WHEN DATEPART(weekday,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))) = 1
		THEN DATEADD(DAY,1,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate)))
		WHEN DATEPART(weekday,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))) = 7
		THEN DATEADD(DAY,2,DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate)))
		ELSE DATEFROMPARTS(2016,MONTH(BirthDate),DAY(BirthDate))
		END     )) AS [Celebration Day of Week]

FROM Employee

