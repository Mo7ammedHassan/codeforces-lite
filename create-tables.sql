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