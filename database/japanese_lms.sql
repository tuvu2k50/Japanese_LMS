-- Chay trong database japanese_lms

_status
        CHECK (account_status IN ('PENDING', 'APPROVED', 'REJECTED')),

    CONSTRAINT CK_users_review_pair
        CHECK (
            (reviewed_by IS NULL AND reviewed_at IS NULL)
            OR
            (reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL)
        ),

    CONSTRAINT FK_users_reviewed_by
CREATE TABLE dbo.users (
    user_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,

    role VARCHAR(20) NOT NULL,
    account_status VARCHAR(20) NOT NULL
        CONSTRAINT DF_users_account_status DEFAULT 'PENDING',

    phone VARCHAR(20) NULL,
    avatar_path VARCHAR(500) NULL,

    reviewed_by BIGINT NULL,
    reviewed_at DATETIME2 NULL,
    review_note NVARCHAR(500) NULL,

    is_active BIT NOT NULL
        CONSTRAINT DF_users_is_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT DF_users_created_at DEFAULT SYSDATETIME(),
    updated_at DATETIME2 NOT NULL
        CONSTRAINT DF_users_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT CK_users_role
        CHECK (role IN ('STUDENT', 'INSTRUCTOR', 'ADMIN')),

    CONSTRAINT CK_users_account        FOREIGN KEY (reviewed_by) REFERENCES dbo.users(user_id)
);

CREATE TABLE dbo.courses (
    course_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    course_name NVARCHAR(200) NOT NULL,
    description NVARCHAR(MAX) NULL,
    jlpt_level VARCHAR(2) NOT NULL,
    instructor_id BIGINT NOT NULL,
    course_status VARCHAR(20) NOT NULL
        CONSTRAINT DF_courses_status DEFAULT 'ACTIVE',
    created_at DATETIME2 NOT NULL
        CONSTRAINT DF_courses_created_at DEFAULT SYSDATETIME(),
    updated_at DATETIME2 NOT NULL
        CONSTRAINT DF_courses_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT CK_courses_level
        CHECK (jlpt_level IN ('N5', 'N4', 'N3')),
    CONSTRAINT CK_courses_status
        CHECK (course_status IN ('ACTIVE', 'INACTIVE')),
    CONSTRAINT FK_courses_instructor
        FOREIGN KEY (instructor_id) REFERENCES dbo.users(user_id)
);

CREATE TABLE dbo.enrollments (
    enrollment_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    student_id BIGINT NOT NULL,
    course_id BIGINT NOT NULL,
    enrolled_at DATETIME2 NOT NULL
        CONSTRAINT DF_enrollments_enrolled_at DEFAULT SYSDATETIME(),

    CONSTRAINT UQ_enrollments_student_course
        UNIQUE (student_id, course_id),
    CONSTRAINT FK_enrollments_student
        FOREIGN KEY (student_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_enrollments_course
        FOREIGN KEY (course_id) REFERENCES dbo.courses(course_id)
);

CREATE TABLE dbo.lessons (
    lesson_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    course_id BIGINT NOT NULL,
    lesson_title NVARCHAR(200) NOT NULL,
    lesson_description NVARCHAR(MAX) NULL,
    lesson_order INT NOT NULL,
    lesson_status VARCHAR(20) NOT NULL
        CONSTRAINT DF_lessons_status DEFAULT 'ACTIVE',
    created_at DATETIME2 NOT NULL
        CONSTRAINT DF_lessons_created_at DEFAULT SYSDATETIME(),
    updated_at DATETIME2 NOT NULL
        CONSTRAINT DF_lessons_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT CK_lessons_order CHECK (lesson_order > 0),
    CONSTRAINT CK_lessons_status
        CHECK (lesson_status IN ('ACTIVE', 'INACTIVE')),
    CONSTRAINT UQ_lessons_course_order
        UNIQUE (course_id, lesson_order),
    CONSTRAINT FK_lessons_course
        FOREIGN KEY (course_id) REFERENCES dbo.courses(course_id)
);

CREATE TABLE dbo.learning_materials (
    material_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    lesson_id BIGINT NOT NULL,
    material_name NVARCHAR(200) NOT NULL,
    material_type VARCHAR(20) NOT NULL,
    storage_path VARCHAR(500) NULL,
    original_file_name NVARCHAR(255) NULL,
    external_url VARCHAR(1000) NULL,
    uploaded_by BIGINT NOT NULL,
    created_at DATETIME2 NOT NULL
        CONSTRAINT DF_materials_created_at DEFAULT SYSDATETIME(),

    CONSTRAINT CK_materials_type
        CHECK (material_type IN ('PDF', 'MP3', 'YOUTUBE')),

    CONSTRAINT CK_materials_location
        CHECK (
            (
                material_type = 'YOUTUBE'
                AND external_url IS NOT NULL
                AND storage_path IS NULL
            )
            OR
            (
                material_type IN ('PDF', 'MP3')
                AND storage_path IS NOT NULL
                AND external_url IS NULL
            )
        ),

    CONSTRAINT FK_materials_lesson
        FOREIGN KEY (lesson_id) REFERENCES dbo.lessons(lesson_id),
    CONSTRAINT FK_materials_uploader
        FOREIGN KEY (uploaded_by) REFERENCES dbo.users(user_id)
);

CREATE TABLE dbo.assignments (
    assignment_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    course_id BIGINT NOT NULL,
    lesson_id BIGINT NULL,
    title NVARCHAR(200) NOT NULL,
    instructions NVARCHAR(MAX) NULL,
    due_at DATETIME2 NULL,
    created_by BIGINT NOT NULL,
    assignment_status VARCHAR(20) NOT NULL
        CONSTRAINT DF_assignments_status DEFAULT 'ACTIVE',
    created_at DATETIME2 NOT NULL
        CONSTRAINT DF_assignments_created_at DEFAULT SYSDATETIME(),
    updated_at DATETIME2 NOT NULL
        CONSTRAINT DF_assignments_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT CK_assignments_status
        CHECK (assignment_status IN ('ACTIVE', 'INACTIVE')),
    CONSTRAINT FK_assignments_course
        FOREIGN KEY (course_id) REFERENCES dbo.courses(course_id),
    CONSTRAINT FK_assignments_lesson
        FOREIGN KEY (lesson_id) REFERENCES dbo.lessons(lesson_id),
    CONSTRAINT FK_assignments_creator
        FOREIGN KEY (created_by) REFERENCES dbo.users(user_id)
);

CREATE TABLE dbo.submissions (
    submission_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    assignment_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,

    response_text NVARCHAR(MAX) NULL,
    storage_path VARCHAR(500) NULL,
    original_file_name NVARCHAR(255) NULL,
    file_type VARCHAR(20) NULL,

    submitted_at DATETIME2 NOT NULL
        CONSTRAINT DF_submissions_submitted_at DEFAULT SYSDATETIME(),

    grade DECIMAL(3,1) NULL,
    feedback NVARCHAR(MAX) NULL,
    graded_by BIGINT NULL,
    graded_at DATETIME2 NULL,

    CONSTRAINT UQ_submissions_assignment_student
        UNIQUE (assignment_id, student_id),

    CONSTRAINT CK_submissions_file_type
        CHECK (
            file_type IS NULL
            OR file_type IN ('PDF', 'DOCX', 'PNG', 'MP3')
        ),

    CONSTRAINT CK_submissions_has_content
        CHECK (
            (
                response_text IS NOT NULL
                AND LEN(LTRIM(RTRIM(response_text))) > 0
            )
            OR
            (
                storage_path IS NOT NULL
                AND LEN(LTRIM(RTRIM(storage_path))) > 0
            )
        ),

    CONSTRAINT CK_submissions_grade
        CHECK (grade IS NULL OR grade BETWEEN 0 AND 10),

    CONSTRAINT CK_submissions_grading_pair
        CHECK (
            (grade IS NULL AND graded_by IS NULL AND graded_at IS NULL)
            OR
            (grade IS NOT NULL AND graded_by IS NOT NULL
             AND graded_at IS NOT NULL)
        ),

    CONSTRAINT FK_submissions_assignment
        FOREIGN KEY (assignment_id)
        REFERENCES dbo.assignments(assignment_id),

    CONSTRAINT FK_submissions_student
        FOREIGN KEY (student_id) REFERENCES dbo.users(user_id),

    CONSTRAINT FK_submissions_grader
        FOREIGN KEY (graded_by) REFERENCES dbo.users(user_id)
);
