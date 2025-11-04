-- blogs id 8,9,10,11
------create submission
INSERT INTO Submission(userId,problemId,language,sourceCode,verdictId)
-- VALUES(1,1,'c++','hello world',1)

-----show submissions for user
SELECT
    s.Id AS SubmissionId,
    u.Handle AS UserHandle,
    p.Name AS ProblemName,
    c.name AS ContestName,
    v.Name AS Verdict,
    s.Language,
    s.Time
FROM Submission s
    JOIN [User] u ON s.UserId = u.Id
    JOIN Problem p ON s.ProblemId = p.Id
    JOIN Contest c ON p.ContestId = c.Id
    JOIN Verdict v ON s.VerdictId = v.Id
where u.Handle='Mohammed_Hassan.'
ORDER BY s.Time;

------show specific submission
SELECT
    s.Id AS SubmissionId,
    u.Handle AS UserHandle,
    p.Name AS ProblemName,
    c.name AS ContestName,
    v.Name AS Verdict,
    s.Language,
    s.SourceCode,
    s.Time
FROM Submission s
    JOIN [User] u ON s.UserId = u.Id
    JOIN Problem p ON s.ProblemId = p.Id
    JOIN Contest c ON p.ContestId = c.Id
    JOIN Verdict v ON s.VerdictId = v.Id
where s.Id=1
-----create problems

INSERT INTO Problem(name,description,rateId,timeLimit,memoryLimit,authorId,contestId)
VALUES('a','a',1,10,10,1,1)


----show problem
SELECT p.name problem_name ,
    p.DESCRIPTION [DESCRIPTION],
    p.timeLimit,
    p.memoryLimit ,
    e.input,
    (select [input] from Example),
    e.[order]
FROM Problem p
    INNER JOIN RateProblems r on r.id=p.rateId
    INNER JOIN ProblemTags pt on pt.problemId=p.id
    INNER JOIN example e on e.problemId=p.id
WHERE  p.id=1

SELECT * from Submission

-----show problems with rate
SELECT p.name problem_name , p.timeLimit, p.memoryLimit ,rp.number rate,sum(iif(v.id=1,1,0)) submissions
FROM
     Problem p LEFT JOIN RateProblems rp on rp.id=p.rateId JOIN Contest c
    on c.id=p.contestId
    LEFT join Submission s on s.problemId=p.id
    LEFT JOIN Verdict v on v.id=s.id
WHERE c.isPrivate=0 AND rp.id=1
GROUP BY p.name , p.timeLimit, p.memoryLimit ,rp.number

-----show all rates
SELECT * FROM RateProblems

-----show all tags
SELECT * FROM Tag

-----show tages problem 
SELECT p.name problem_name ,t.name tag
FROM
    Problem p INNER JOIN ProblemTags pt on pt.problemId=p.id
    INNER JOIN Tag t on t.id=pt.tagId
WHERE p.id=1 

-----create user
INSERT into [User](Handle,Email,HashedPassword,CountryId,OrganizationId)
VALUES('yhya1','yhya1@gmail.com','pass123',12,3)

SELECT * from [User]

SELECT * from Verdict

-----show user by handel
SELECT u.handle , title rank,color ,
u.rate,u.maxRate ,
ISNULL(co.name,'') country,ISNULL(org.name,'') organization,
(select COUNT(uf.friendId)from UserFriendship uf LEFT JOIN [User] u on u.Id=uf.userId WHERE u.id=1)[number of friends],--number of friends

(select COUNT(DISTINCT s.problemId)from Problem p LEFT JOIN Submission s on s.problemId=p.id 
left JOIN Verdict v on v.id=s.verdictId WHERE s.userId=1 and v.id=1) [number of solved problems]--number of problems

from [User] u left JOIN [RANK] r on u.RankId=r.id
left JOIN country co on u.CountryId=co.id
left JOIN organization org on org.id=u.OrganizationId
WHERE u.id=1

----- add friend
INSERT INTO UserFriendship(UserId,FriendId)
VALUES(5,4)

-----show friends
SELECT u.handle
FROM [User] u INNER JOIN UserFriendship uf on u.id=uf.friendId
WHERE uf.userId=1

----- create group 
insert into [Group](name,description,creatorId)
values('group1','description',1)

-----show groups
select g.name[group name],g.createTime [creation date],u.handle [OWNER]
from [Group] g inner join [User] u on u.id=g.creatorId
where g.isPrivate=0

------show group
SELECT 
    g.id AS GroupId,
    g.name AS GroupName,
    c.id AS ContestId,
    c.name AS ContestName,
    COUNT(p.id) AS NumberOfProblems
FROM [Group] g
JOIN Contest c ON g.id = c.groupId
LEFT JOIN Problem p ON p.contestId = c.id
GROUP BY g.id, g.name, c.id, c.name
ORDER BY g.id, c.id;

------create manger
INSERT into MangersGroup 
VALUES (1,3)

------create members
INSERT into MangersGroup 
VALUES (8,1)

------show mangers and members for contest 
SELECT * from
(select u.handle , 'manger' role From
MangersGroup mg INNER JOIN [User] u on u.Id=mg.mangerId
INNER JOIN [Group] g on mg.groupId=g.id
WHERE g.id=1 ------id
UNION ALL
SELECT u.handle ,'participant' role FROM
[User] u INNER JOIN MembersGroup m on u.Id=m.memberId
INNER JOIN [Group] g on m.groupId=g.id
WHERE g.id=1 --------id 
) as t 
ORDER BY NEWID()

----------create contest 
INSERT into Contest (name,[type],startTime,endTime,creatorId,isPrivate,groupId)
VALUES ('cnontest fager','div 3','2025-01-11 18:00:00.000','2025-01-11 20:00:00.000',22,1,1)

----------show contests
SELECT [name] ,[type],startTime,
CAST(DATEDIFF(HOUR, c.startTime, c.endTime) AS VARCHAR(10)) + ':' +
CAST(DATEDIFF(MINUTE, c.startTime, c.endTime) % 60 AS VARCHAR(10)) 
duration,
Handle ,
isPrivate
from Contest c,
[User] u,
ContestWriters cw
where 
c.creatorId=u.Id 
and 
u.Id=cw.writerId 

----------set writers 
insert into ContestWriters (contestId,writerId)
VALUEs(2,24);

--------show contest by id 
SELECT p.name , p.timeLimit , p.memoryLimit ,count(s.id) [participant solved the problem]
from
Contest c INNER JOIN Problem p on p.contestId=c.id
INNER JOIN Submission s on s.problemId=p.id
WHERE c.id=1 ----id 
GROUP BY p.name,p.timeLimit,p.memoryLimit 

------------create blog
INSERT into Blog (userId,contestId,title,content)
VALUES(1,12,'got to hell',
'What is this competition? Its really ridiculous. Its for the weak-minded and villagers.')

----------show blogs
SELECT u.handle ,b.title, c.name,
-------this format from gpt 
-------this format from gpt 
-------this format from gpt 
-------this format from gpt 
CASE 
WHEN DATEDIFF(MINUTE, b.createDateTime, GETDATE()) < 60 
THEN CAST(DATEDIFF(MINUTE, b.createDateTime, GETDATE()) AS VARCHAR(10)) + ' minute(s)'
WHEN DATEDIFF(HOUR, b.createDateTime, GETDATE()) < 24 
THEN CAST(DATEDIFF(HOUR, b.createDateTime, GETDATE()) AS VARCHAR(10)) + ' hour(s) '
WHEN DATEDIFF(DAY, b.createDateTime, GETDATE()) <= 30 
THEN CAST(DATEDIFF(DAY, b.createDateTime, GETDATE()) AS VARCHAR(10)) + ' day(s)'
ELSE CAST(DATEDIFF(MONTH, b.createDateTime, GETDATE()) AS VARCHAR(10)) + ' month(s)'
END AS ago
,b.content ,
b.votingRate
from Blog b 
INNER JOIN [User] u on u.Id=b.userId 
INNER JOIN Contest c on c.id=b.contestId

-------vote i like it (blog)
UPDATE Blog set votingRate= votingRate+1 WHERE id=1

------vote i dont like it (blog)
UPDATE Blog set votingRate= votingRate-1 WHERE id=1

------create comment 
INSERT into Comment (userId,blogId,content)
VALUES (1,1,'yes its nice')

-------vote i like it (comment)
UPDATE Blog set votingRate= votingRate+1 WHERE id=1

------vote i dont like it (comment)
UPDATE Blog set votingRate= votingRate-1 WHERE id=1