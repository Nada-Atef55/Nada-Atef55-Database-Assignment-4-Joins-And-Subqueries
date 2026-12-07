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



-- Task 4
SELECT 
	c.Code,
	c.Title AS [Course],
	c.CreditHours AS [Credit Hourse],
	c.Price
FROM [academic].[Courses] AS c
WHERE c.IsActive = 1 AND NOT EXISTS
(
	SELECT 1 
	FROM [content].[CourseModules] AS cm
	WHERE cm.CourseId = c.Id
)
ORDER BY [Credit Hourse] DESC, Course ASC


-- Task 5
SELECT 
	s.StudentNumber AS [Student No],
	i.InvoiceNumber AS Invoice,
	i.TotalAmount AS Total,
	i.PaidAmount AS Paid,
	(i.TotalAmount - i.PaidAmount) AS Remaining,
	i.DueAtUtc AS [Due (UTC)],
	DATEDIFF(DAY, SYSDATETIME(), i.DueAtUtc) AS [Days Until Due]
FROM [identity].[StudentProfiles] AS s
INNER JOIN [finance].[Invoices] AS i
	ON s.Id = i.StudentId AND i.PaidAmount < i.TotalAmount
ORDER BY Remaining DESC, Invoice ASC



-- Task 6
SELECT 
	i.InvoiceNumber AS Invoice,
	i.TotalAmount AS [Invoice Total],
	ISNULL(p.Amount, 0) AS Payment,
	p.PaidAtUtc AS [Paid At (UTC)],
	CASE
		WHEN p.Amount IS NULL THEN 'No Qualifying Payment'
		ELSE 'Payment Recorded'
	END AS [Status]
FROM [finance].[Invoices] AS i
LEFT JOIN [finance].[Payments] AS p
	ON i.Id = p.InvoiceId AND p.Amount >= 500
ORDER BY Invoice ASC, [Paid At (UTC)] DESC



-- Task 7
SELECT 
	c.Title AS Course,
	CONCAT(c.Code, '-', s.SectionCode) AS Section,
	t.Name AS Term,
	s.Capacity AS Seats,
	DATEDIFF(DAY, t.StartDate, t.EndDate) AS [Term Length (days)]
FROM [delivery].[Sections] AS s
INNER JOIN [academic].[Courses] AS c
	ON s.CourseId = c.Id AND c.IsActive = 1
INNER JOIN [delivery].[AcademicTerms] AS t
	ON s.TermId = t.Id
ORDER BY t.StartDate DESC, Section ASC



-- Task 8
SELECT 
	st.StudentNumber AS [Student No],
	CONCAT(u.FirstName, ' ', u.LastName) AS [Full Name],
	s.SectionCode AS Section,
	e.EnrolledAtUtc AS [Enrolled At (UTC)],
	e.FinalScore AS [Final Score],
	ISNULL(e.FinalGrade, 'Pending') AS Grade
FROM [delivery].[Enrollments] AS e
INNER JOIN [delivery].[Sections] AS s
	ON e.SectionId = s.Id
INNER JOIN [identity].[StudentProfiles] AS st
	ON e.StudentId = st.Id
INNER JOIN [identity].[Users] AS u
	ON st.UserId = u.Id
ORDER BY [Final Score] DESC, [Student No] ASC



-- Task 9
SELECT 
	c.Title AS Course,
	m.Title AS Module,
	l.Title AS Lesson,
	ISNULL(l.EstimatedMinutes, 0) AS Minutes,
	CASE
		WHEN m.Title IS NULL THEN 'Module Missing'
		WHEN l.Title IS NULL THEN 'Lesson Missing'
		WHEN l.IsPublished = 0 THEN 'Draft'
		ELSE 'Ready'
	END AS Status
FROM [academic].[Courses] AS c
LEFT JOIN [content].[CourseModules] AS m
	ON c.Id = m.CourseId
LEFT JOIN [content].[Lessons] AS l
	ON l.ModuleId = m.Id
ORDER BY Course ASC, m.SortOrder ASC, l.SortOrder ASC



-- Task 10
SELECT 
	i.EmployeeNumber AS [Employee No],
	CONCAT(u.FirstName, ' ', u.LastName) AS Instructor,
	i.AcademicTitle AS Title,
	c.Title AS Course,
	s.SectionCode AS Section,
	DATEDIFF(MONTH, si.AssignedAtUtc, SYSDATETIME()) AS [Months Of Service],
	CASE
		WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
		ELSE 'Supporting Instructor'
	END AS Responsibility
FROM [delivery].[SectionInstructors] AS si
INNER JOIN [identity].[InstructorProfiles] AS i
	ON si.InstructorId = i.Id
INNER JOIN [identity].[Users] AS u
	On u.Id = i.UserId
INNER JOIN [delivery].[Sections] AS s
	ON si.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
	ON s.CourseId = c.Id
ORDER BY i.HireDate ASC, Instructor ASC



-- Task 11
SELECT 
	st.StudentNumber AS [Student No],
	CONCAT(u.FirstName, ' ', u.LastName) AS Name,
	c.Code,
	c.Title AS Course,
	s.SectionCode AS Section,
	c.PassingScore AS [Pass Mark],
	e.FinalScore AS Score,
	(e.FinalScore - c.PassingScore) AS Difference,
	CASE
		WHEN e.FinalScore IS NULL THEN 'Pending'
		WHEN e.FinalScore >= c.PassingScore THEN 'Passed'
		ELSE 'Failed'
	END AS Result
FROM [delivery].[Enrollments] AS e
INNER JOIN [delivery].[Sections] AS s
	ON e.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
	ON s.CourseId = c.Id
INNER JOIN [identity].[StudentProfiles] AS st
	ON e.StudentId = st.Id
INNER JOIN [identity].[Users] AS u
	ON st.UserId = u.Id
ORDER BY Course ASC, Score DESC



-- Task 12
SELECT 
	c.Title AS Course,
	s.SectionCode AS Section,
	s.Capacity,
	COUNT(*) AS [Seats Taken],
	s.Capacity - COUNT(*) AS [Seats Left],
	CASE
		WHEN S.Capacity = 0 THEN NULL
		ELSE CAST(COUNT(*)*1.0 / s.Capacity AS DECIMAL(5, 2)) 
	END AS Occupancy
FROM (SELECT * FROM [delivery].[Enrollments] WHERE EnrollmentStatusId = 2) AS e
INNER JOIN [delivery].[Sections] AS s
	ON e.SectionId = s.Id 
INNER JOIN [academic].[Courses] AS c
	ON c.Id = s.CourseId AND c.IsActive = 1
GROUP BY s.SectionCode, c.Title, s.Capacity 
HAVING COUNT(*) >= 20
ORDER BY Occupancy DESC, Section ASC


-- Task 13
SELECT 
	c.Code AS Code,
	c.Title AS Course,
	COUNT(e.FinalScore) AS Graded,
	MAX(e.FinalScore) AS Highest,
	MIN(e.FinalScore) AS Lowest,
	AVG(e.FinalScore) AS Average,
	SUM(
		CASE
			WHEN e.Finalscore >= c.PassingScore THEN 1
			ELSE 0
		END
	) AS Passed,
	SUM(
		CASE
			WHEN e.Finalscore >= c.PassingScore THEN 0
			ELSE 1
		END
	) AS Failed
FROM [delivery].[Enrollments] AS e
INNER JOIN [delivery].[Sections] AS s
	ON e.SectionId = s.Id
INNER JOIN [academic].[Courses] AS c
	ON s.CourseId = c.Id AND c.IsActive = 1
GROUP BY c.Code, c.Title
HAVING COUNT(e.FinalScore) >= 10 AND AVG(e.FinalScore) >= 85
ORDER BY Average DESC, Code ASC



-- Task 14
SELECT 
	YEAR(e.EnrolledAtUtc) AS [Year],
	MONTH(e.EnrolledAtUtc) AS Month#,
	DATENAME(MONTH, e.EnrolledAtUtc) AS [Month],
	COUNT(*) AS Enrollments,
	COUNT(DISTINCT e.StudentId) AS Students,
	COUNT(DISTINCT s.CourseId) As Courses
FROM [delivery].[Enrollments] AS e
INNER JOIN [delivery].[Sections] AS s
	ON e.SectionId = s.Id
WHERE YEAR(e.EnrolledAtUtc) = YEAR(SYSUTCDATETIME())
GROUP BY YEAR(e.EnrolledAtUtc), MONTH(e.EnrolledAtUtc), DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY Year ASC, Month# ASC



-- Task 15
SELECT 
	c1.Code,
	c1.Title,
	c1.Price
FROM [academic].[Courses] AS c1
WHERE c1.IsActive = 1 AND c1.Price > (SELECT AVG(
												CASE
													WHEN c2.IsActive = 0 THEN NULL
													ELSE c2.Price
												END
												) 
									  FROM [academic].[Courses] AS c2
									  )
ORDER BY c1.Price DESC, c1.Code ASC



-- Task 16
SELECT 
	c1.Code,
	c1.Title AS Course,
	c1.CreditHours,
	c1.Price
FROM [academic].[Courses] AS c1
WHERE c1.IsActive = 1 AND c1.CreditHours IN (SELECT DISTINCT TOP (2) c2.CreditHours 
												FROM [academic].[Courses] AS c2
												WHERE c2.IsActive = 1
												ORDER BY c2.CreditHours DESC)
ORDER BY c1.CreditHours DESC, c1.Price DESC, c1.Code ASC



-- Task 17
SELECT 
	c1.Code,
	c1.Title AS Course,
	c1.CreditHours,
	c1.Price
FROM [academic].[Courses] AS c1
WHERE c1.IsActive = 1 AND c1.Price != (SELECT MAX(c3.Price) FROM [academic].[Courses] AS c3 WHERE c3.IsActive = 1)
							AND c1.Price IN (SELECT DISTINCT TOP (2) c2.Price 
												FROM [academic].[Courses] AS c2
												WHERE c2.IsActive = 1
												ORDER BY c2.Price DESC)
ORDER BY c1.CreditHours DESC, c1.Title ASC, c1.Code ASC


-- Task 18
SELECT 
	d.Name AS [Department],
	c.Code AS [Course Code],
	c.Title AS [Course],
	c.Price
FROM [academic].[Departments] AS d
INNER JOIN [academic].[Courses] AS c
	ON c.DepartmentId = d.Id AND c.IsActive = 1
		AND c.Price = (SELECT MAX(c2.Price) 
							FROM [academic].[Courses] AS c2
							WHERE c2.IsActive = 1 AND c2.DepartmentId = c.DepartmentId)
ORDER BY Department ASC, Course ASC, [Course Code] ASC 


-- Task 19
SELECT
	it.Department,
	COUNT(*) AS [Graded Courses],
	CAST(AVG(it.[Course Average]) AS DECIMAL(5, 2)) AS [Department Average]
FROM (SELECT d.Name AS Department, c.Id AS Course, AVG(e.FinalScore) AS [Course Average]
		FROM [delivery].[Enrollments] AS e
		INNER JOIN [delivery].[Sections] AS s
			ON e.SectionId = s.Id
		INNER JOIN [academic].[Courses] AS c
			ON s.CourseId = c.Id
		INNER JOIN [academic].[Departments] AS d
			ON c.DepartmentId = d.Id
		GROUP BY d.Name, c.Id) AS it
GROUP BY it.Department
ORDER BY [Department Average] DESC, it.Department ASC