----Rank
CREATE TABLE RANK
(
    id TINYINT PRIMARY KEY,
    title VARCHAR(25),
    color VARCHAR(25),
    minRate SMALLINT,
    maxRate SMALLINT
);
------country
CREATE TABLE country
(
    id TINYINT PRIMARY KEY,
    name VARCHAR(50)
)
----organization
CREATE TABLE organization
(
    id TINYINT PRIMARY KEY IDENTITY(1,1) ,
    name VARCHAR(50)
)
-----user

CREATE TABLE [User]
(
    Id INT PRIMARY KEY IDENTITY(1,1),
    Email VARCHAR(100) NOT NULL UNIQUE,
    HashedPassword VARCHAR(50) NOT NULL,
    OrganizationId TINYINT NULL,
    CountryId TINYINT NULL,
    Rate INT DEFAULT 0,
    MaxRate INT DEFAULT 0,
    Photo NVARCHAR(50) NULL,
    RankId TINYINT NULL,
    Handle VARCHAR(50) NOT NULL UNIQUE,
    CONSTRAINT FK_User_Organization FOREIGN KEY (organizationId) REFERENCES organization(Id),
    CONSTRAINT FK_User_Country FOREIGN KEY (CountryId) REFERENCES Country(Id),
    CONSTRAINT FK_User_Rank FOREIGN KEY (RankId) REFERENCES Rank(Id)
);
----group
CREATE TABLE [Group]
(
    id int PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(50),
    photo VARCHAR(200),
    description VARCHAR(500),
    isPrivate BIT DEFAULT 0 ,
    createTime DATETIME DEFAULT GETDATE(),
    creatorId INT NOT NULL,
    CONSTRAINT groupCreator FOREIGN KEY (creatorId) REFERENCES [User](id)
)
-----members
CREATE TABLE MembersGroup
(
    groupId INT,
    memberId INT,
    PRIMARY KEY (groupId,memberId),
    CONSTRAINT GroupMembers_group FOREIGN KEY (groupId) REFERENCES [Group](id),
    CONSTRAINT GroupMembers_user FOREIGN KEY (memberId) REFERENCES [User](id)
)
-----mangers group
CREATE TABLE MangersGroup
(
    groupId INT,
    mangerId INT,
    PRIMARY KEY (groupId,mangerId),
    CONSTRAINT mangerGroup_group FOREIGN KEY (groupId) REFERENCES [Group](id),
    CONSTRAINT mangerGroupFK_user FOREIGN KEY (mangerId) REFERENCES [User](id)
)
----contest
CREATE TABLE Contest
(
    id INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(30),
    type VARCHAR(30),
    startTime DATETIME,
    endTime DATETIME,
    groupId INT,
    creatorId INT,
    CONSTRAINT contestGroup_FK FOREIGN KEY (groupId) REFERENCES [Group](id),
    CONSTRAINT contestCreator_FK FOREIGN KEY (creatorId) REFERENCES [User](id)
)

-----contest Mangers
CREATE TABLE ContestWriters
(
    contestId INT,
    writerId INT,
    PRIMARY KEY (contestId,writerId),
    CONSTRAINT writerContest_Contest FOREIGN KEY (contestId) REFERENCES Contest(id),
    CONSTRAINT writerContest_User FOREIGN KEY (writerId) REFERENCES [User](id)
)
-----contest Registrants
CREATE TABLE ContestRegistrants
(
    contestId INT,
    participantId INT,
    PRIMARY KEY (contestId,participantId),
    CONSTRAINT participantContest_Contest FOREIGN KEY (contestId) REFERENCES Contest(id),
    CONSTRAINT participantContest_User FOREIGN KEY (participantId) REFERENCES [User](id)
)
-----verdict
CREATE TABLE Verdict
(
    id TINYINT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(30)
)
------rateProblem
CREATE TABLE RateProblems
(
    id TINYINT PRIMARY KEY,
    [number] SMALLINT NOT NULL
)
-----problem
CREATE TABLE Problem
(
    id INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(50) NOT NULL,
    description VARCHAR(1000) NOT NULL,
    rateId TINYINT NULL,
    timeLimit SMALLINT NOT NULL,
    memoryLimit SMALLINT NOT NULL,
    authorId INT NOT NULL,
    contestId INT NOT NULL,
    CONSTRAINT Problem_Rate FOREIGN KEY (rateId) REFERENCES RateProblems(id),
    CONSTRAINT Problem_Author FOREIGN KEY (AuthorId) REFERENCES [User](Id),
    CONSTRAINT Problem_Contest FOREIGN KEY (ContestId) REFERENCES Contest(Id)
);

------submission
CREATE TABLE Submission
(
    id INT PRIMARY KEY IDENTITY(1,1),
    userId INT,
    problemId INT,
    [language] VARCHAR(30),
    sourceCode VARCHAR(1000),
    [time] DATETIME DEFAULT GETDATE(),
    verdictId TINYINT,
    CONSTRAINT submissionProblem FOREIGN KEY (problemId) REFERENCES Problem(id),
    CONSTRAINT submissionUser FOREIGN KEY (userId) REFERENCES [User](id),
    CONSTRAINT submissionVerdict FOREIGN KEY (verdictId) REFERENCES Verdict(id)
)
------tag
CREATE TABLE Tag
(
    id TINYINT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(60)
)
------tagProblem
CREATE TABLE ProblemTags
(
    problemId INT,
    tagId TINYINT,
    PRIMARY KEY (problemId,tagId),
    FOREIGN KEY (problemId) REFERENCES Problem(id),
    FOREIGN KEY (tagId) REFERENCES Tag(id)
)
------example
CREATE TABLE Example
(
    [order] INT,
    problemId INT,
    PRIMARY KEY (problemId,[order]),
    input VARCHAR(200),
    [output] VARCHAR(200),
    CONSTRAINT examplesProblem FOREIGN KEY (problemId) REFERENCES Problem(id)
)
------user friendShip
CREATE TABLE UserFriendship
(
    userId INT NOT NULL,
    friendId INT NOT NULL,
    PRIMARY KEY (UserId, FriendId),
    CONSTRAINT FK_UserFriendshipFk FOREIGN KEY (UserId) REFERENCES [User](Id),
    CONSTRAINT FK_UserFriendship_Friend FOREIGN KEY (FriendId) REFERENCES [User](Id)
)
------blog
CREATE TABLE Blog
(
    id INT PRIMARY KEY IDENTITY(1,1),
    userId INT,
    title VARCHAR(20),
    content VARCHAR(1000),
    contestId INT,
    votingRate INT DEFAULT 0,
    createDateTime DATETIME DEFAULT GETDATE(),
    CONSTRAINT blogContest FOREIGN KEY (contestId) REFERENCES Contest(id),
    CONSTRAINT blogAuthor FOREIGN KEY (userId) REFERENCES [User](id)
)

------comment
CREATE TABLE Comment
(
    id INT PRIMARY KEY IDENTITY(1,1),
    userId INT NOT NULL,
    blogId INT NOT NULL,
    content VARCHAR(1000),
    votingRate INT DEFAULT 0,
    createDateTime DATETIME DEFAULT GETDATE(),
    CONSTRAINT commentUser FOREIGN KEY (userId) REFERENCES [User](id),
    CONSTRAINT commentBlog FOREIGN KEY (blogId) REFERENCES Blog(id)
)
-------------------------------------------------------------------------------------END TABLES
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
    p.memoryLimit 
    -- t.name tag,
    -- e.input
    -- e.[output],
    -- e.[order]
FROM Problem p
    -- INNER JOIN RateProblems r on r.id=p.rateId
    -- INNER JOIN ProblemTags pt on pt.problemId=p.id
    -- INNER JOIN Tag t on t.id=pt.tagId
WHERE  p.id=1

SELECT * from Submission

-----show problems with rate
SELECT p.name problem_name , p.timeLimit, p.memoryLimit ,rp.number rate,sum(iif(v.id=1,1,0))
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



-----show user by handel
SELECT u.id ,handle , title rank,color ,COUNT(DISTINCT Uf.friendId) friends,
u.rate,u.maxRate ,
ISNULL(co.name,'') country,ISNULL(org.name,'') organization,
sum(IIF(v.name ='Accepted',1,0)) [solved problems]
from [User] u left JOIN [RANK] r on u.RankId=r.id
left JOIN UserFriendship uf on uf.userId=u.Id
left JOIN country co on u.CountryId=co.id
left JOIN organization org on org.id=u.OrganizationId
LEFT JOIN Submission s on s.userId=u.Id 
left JOIN Verdict v on s.verdictId=v.id
WHERE u.id=1
-- GROUP BY Handle,title,color,Rate,u.MaxRate,co.name,org.name ,u.id

----- add friend
INSERT INTO UserFriendship(UserId,FriendId)
VALUES(1,4)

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
SELECT name ,type,startTime,
CAST(DATEDIFF(HOUR, c.startTime, c.endTime) AS VARCHAR(10)) + ':' +
CAST(DATEDIFF(MINUTE, c.startTime, c.endTime) % 60 AS VARCHAR(10)) 
duration,
Handle ,
isPrivate
from Contest c ,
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