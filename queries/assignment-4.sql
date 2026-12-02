-- Task 1
SELECT 
	c.Title AS [Course Title],
	c.Code AS [Course Code],
	c.Price,
	c.CreditHours,
	d.Name AS Department
FROM [academic].[Courses] AS c
INNER JOIN [academic].[Departments] AS d
	ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
ORDER BY c.Price DESC, c.Code ASC



-- Task 2
SELECT 
	d.Code AS [Dept Code],
	d.Name AS Department,
	c.Code AS [Course Code],
	ISNULL(c.Title, 'No Courses Available') AS Course
FROM [academic].[Departments] AS d
LEFT JOIN [academic].[Courses] AS c
	ON c.DepartmentId = d.Id
ORDER BY d.Name ASC, c.Title ASC


-- Task 3
SELECT 
	s.StudentNumber AS [Student No],
	CONCAT(u.FirstName, ' ', u.LastName) AS [Full Name],
	u.Email,
	ISNULL(u.PhoneNumber, 'Not Provided') AS Phone,
	s.AdmissionDate AS Admitted,
	DATEDIFF(DAY, s.AdmissionDate, GETDATE()) AS [Days Since Admission],
	s.CurrentGpa AS GPA
FROM [identity].[StudentProfiles] AS s
INNER JOIN [identity].[Users] AS u
	ON s.UserId = u.Id
ORDER BY s.AdmissionDate DESC, s.StudentNumber ASC