-- Register Drug Dealer Job
INSERT IGNORE INTO jobs (name, label) VALUES ('drugdealer', 'Drug Dealer');

-- Add job grades
INSERT IGNORE INTO job_grades (job_name, grade, name, payment, isboss) 
VALUES ('drugdealer', 0, 'Dealer', 500, 0);

INSERT IGNORE INTO job_grades (job_name, grade, name, payment, isboss) 
VALUES ('drugdealer', 1, 'Boss', 600, 1);