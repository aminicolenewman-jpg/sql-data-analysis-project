/* Ami Newman SQL 198214 Project, August 15th 2026 */

Use Chinook

-- Question 1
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

-- Question 2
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

-- Question 3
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

-- Question 4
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

-- Question 5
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

