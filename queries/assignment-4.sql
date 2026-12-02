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

