CREATE EXTENSION IF NOT EXISTS btree_gist@@
DO $migration$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='approved_room_slot' AND conrelid='bookings'::regclass) THEN
    ALTER TABLE bookings ADD CONSTRAINT approved_room_slot EXCLUDE USING gist (
      room_id WITH =, date WITH =,
      numrange((split_part(start_time, ':', 1)::int * 3600 + split_part(start_time, ':', 2)::int * 60 + coalesce(nullif(split_part(start_time, ':', 3), ''), '0')::numeric), (split_part(end_time, ':', 1)::int * 3600 + split_part(end_time, ':', 2)::int * 60 + coalesce(nullif(split_part(end_time, ':', 3), ''), '0')::numeric), '[)') WITH &&
    ) WHERE (status = 'APPROVED');
  END IF;
END
$migration$@@

CREATE TABLE IF NOT EXISTS lnmiit_directory (name text primary key, kind text not null, parent_name text references lnmiit_directory(name), description text)@@
CREATE TABLE IF NOT EXISTS lnmiit_directory_roles (organization text references lnmiit_directory(name), person text, role text, primary key(organization,person,role))@@
INSERT INTO lnmiit_directory VALUES ('Student Gymkhana', 'Student government', NULL, NULL),
('Presidential Council', 'Council grouping', 'Student Gymkhana', NULL),
('Cultural Council', 'Council', 'Presidential Council', NULL),
('Science & Technology Council', 'Council', 'Presidential Council', 'Coordinates student technical clubs, scientific inquiry, innovation and hands-on technical skill development.'),
('Sports Council', 'Council', 'Presidential Council', 'Promotes student fitness, competitive sport, perseverance and teamwork.'),
('COSHA Committee', 'Committee', 'Presidential Council', 'Committee of Students for Hostel Affairs. Represents student concerns about hostels, mess menus and canteen services. Meetings are chaired by the President and include the convenor, hall representatives and wardens.'),
('Badminton', 'Club or group', 'Sports Council', NULL),
('Basketball', 'Club or group', 'Sports Council', NULL),
('Chess', 'Club or group', 'Sports Council', NULL),
('Cricket', 'Club or group', 'Sports Council', NULL),
('Football', 'Club or group', 'Sports Council', NULL),
('Kabaddi', 'Club or group', 'Sports Council', NULL),
('Lawn Tennis', 'Club or group', 'Sports Council', NULL),
('Squash', 'Club or group', 'Sports Council', NULL),
('Table Tennis', 'Club or group', 'Sports Council', NULL),
('Volleyball', 'Club or group', 'Sports Council', NULL),
('Astronomy', 'Club or group', 'Science & Technology Council', NULL),
('Cipher', 'Club or group', 'Science & Technology Council', 'Cyber security and blockchain club.'),
('Cybros', 'Club or group', 'Science & Technology Council', NULL),
('Debsoc', 'Club or group', 'Science & Technology Council', 'Debate society.'),
('E Cell', 'Club or group', 'Science & Technology Council', NULL),
('Phoenix', 'Club or group', 'Science & Technology Council', NULL),
('Quizzinga', 'Club or group', 'Science & Technology Council', 'LNMIIT quiz club.'),
('Eminence', 'Club or group', 'Cultural Council', NULL),
('Fundoo', 'Club or group', 'Cultural Council', NULL),
('Imagination', 'Club or group', 'Cultural Council', NULL),
('Insignia', 'Club or group', 'Cultural Council', NULL),
('Literary Committee', 'Club or group', 'Cultural Council', NULL),
('Media Cell', 'Club or group', 'Cultural Council', NULL),
('Rendition', 'Club or group', 'Cultural Council', 'Theatre society.'),
('Sankalp', 'Club or group', 'Cultural Council', NULL),
('Vignette', 'Club or group', 'Cultural Council', NULL),
('Vivacity', 'Festival', NULL, 'Three-day cultural festival founded in 2007. Its student-led programme includes dance, music, theatre, fashion, street plays, band battles, open mics and poetry slams.'),
('Plinth', 'Festival', NULL, 'Annual techno-management festival. The 2025 profile describes three days of robotics, AI, cybersecurity, talks, workshops, startup showcases, management contests and literary events.'),
('Desportivos', 'Festival', 'Sports Council', 'Annual three-day sports festival hosted by the Sports Council. Indoor and outdoor competitions include cricket, football, basketball, volleyball, badminton, table tennis, chess and carrom.') ON CONFLICT (name) DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Student Gymkhana', 'Hamendra Yadav', 'President'),
('Student Gymkhana', 'Priyanshu Kumar', 'Vice-President'),
('Student Gymkhana', 'Adarsh Mishra', 'Finance Convener'),
('Sports Council', 'Arihant Bhura', 'General Secretary'),
('Sports Council', 'Priyal Maheshwari', 'Associate General Secretary'),
('Sports Council', 'Raghav Khandelwal', 'Finance Convener'),
('Science & Technology Council', 'Tushar Agrawal', 'General Secretary'),
('Science & Technology Council', 'Anmol Adwani', 'Associate General Secretary'),
('Science & Technology Council', 'Devashish Tripathi', 'Finance Convener'),
('COSHA Committee', 'Rishi Raj', 'COSHA Head'),
('Vivacity', 'Vedang Dixit', 'Fest Head'),
('Vivacity', 'Vedant Wadhwa', 'Fest Head'),
('Plinth', 'Akshansh Singh', 'Fest Head'),
('Plinth', 'Jayant Singhal', 'Fest Head'),
('Desportivos', 'Abhas Chaudhary', 'Fest Head'),
('Desportivos', 'Arnav Rinawa', 'Fest Head') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Insignia','Club or group','Cultural Council','LNMIIT''s dance club develops choreography and performance through rhythm, practice and teamwork.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Insignia','Harita Paliwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Insignia','Khushi Tyagi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Insignia','Pratham Gupta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Imagination','Club or group','Cultural Council','The photography and cinematography club explores visual storytelling through cameras, editing and creative collaboration.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Imagination','Dhairya Chhabra','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Imagination','Kartikeya Singh Gaur','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Imagination','Kriti Jindal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Imagination','Prasoon Agrawal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Aaveg','Club or group','Cultural Council','A street theatre troupe of 20–25 students performs Nukkad Natak on social issues, including at inter-college events and public flash mobs.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Aaveg','Hitesh Shee','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Aaveg','Prachi Saxena','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Aaveg','Shaurya Agarwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Aaveg','Shravan Goyal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Eminence','Club or group','Cultural Council','The fashion club brings models, stylists and designers together for choreographed ramp walks and fashion-themed events.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Eminence','Gagan Gaur','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Eminence','Manasvi Methi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Eminence','Shivam Agarwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Capriccio','Club or group','Cultural Council','Singers, instrumentalists and producers meet to jam, create music and learn together.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Capriccio','Atharva Chhaparwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Capriccio','Ayush Verma','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Capriccio','Shyamsundar Paramasivam','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Fundoo','Club or group','Cultural Council','Organises campus celebrations, including Diwali nights and Holi gatherings, with dance, food and shared traditions.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Fundoo','Ansh Dubey','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Fundoo','Sanvi Mittal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Fundoo','Satvik Gupta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Fundoo','Yuvika Gupta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Vignette','Club or group','Cultural Council','The art and craft club creates campus artwork, from sketches and fabric pieces to painted walls.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Vignette','Tanay Singhvi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Vignette','Amritanshu Kumar Shandilya','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Vignette','Manasvi Agrawal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Vignette','Titiksha Gupta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Sankalp','Club or group','Cultural Council','Students support children in nearby villages through education and run literacy and clothing-distribution initiatives for mess workers.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Sankalp','Anshika Agarwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Sankalp','Garvit Jain','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Sankalp','Kushagra Garg','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Sankalp','Paramveer Singh','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Sankalp','Rithvik Bansal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Rendition','Club or group','Cultural Council','The theatre club stages mime, monologues and plays and gives students experience in live performance.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Rendition','Devansh Pareek','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Rendition','Harshita Devnani','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Rendition','Rahul Sharma','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Literary Committee','Club or group','Cultural Council','The committee brings together students interested in writing, wordplay, creative expression and the literary side of campus culture.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Literary Committee','Atharv Shah','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Literary Committee','Alakshendra Bhardwaj','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Media Cell','Club or group','Cultural Council','Students practise anchoring, public speaking and event hosting through festivals and interactive formats such as DoLoudge and Knockout Ads.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Media Cell','Abdul Hadi Siddiqui','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Media Cell','Anshika Agrawal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Media Cell','Parv Khandelwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Media Cell','Vihaan Malik','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Astronomy','Club or group','Science & Technology Council','The club organises stargazing nights, quizzes and activities exploring astronomy and space.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Astronomy','Mudit Choudhary','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Astronomy','Sirjan Singh','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Astronomy','Sunidhi Avasthi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Astronomy','Vibhu Bharadwaj','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('E Cell','Club or group','Science & Technology Council','The Entrepreneurship Club explores startups, finance, crypto and Web3 through founder interactions, funding events and collaborations with technical colleges.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('E Cell','Jimit Thakrar','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('E Cell','Shiviansh Yadav','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('E Cell','Sakasham Mewada','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('E Cell','Satyam Shukla','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Phoenix','Club or group','Science & Technology Council','The robotics club designs, builds and programs intelligent systems and represents LNMIIT in national competitions.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Phoenix','Akshat Mehta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Phoenix','Dhruv Gupta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Phoenix','Utkarsh Kumar','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Cybros','Club or group','Science & Technology Council','The competitive programming club runs coding contests and promotes algorithmic thinking. Members practise problem-solving together and share approaches to contest problems.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Cybros','Naman Jain','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Cybros','Romit Sovakar','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Cipher','Club or group','Science & Technology Council','The cybersecurity and blockchain club explores digital security and decentralized technologies through collaborative learning.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Cipher','Lakshya Singhal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Cipher','Amartya Vikram Singh','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Cipher','Siddhartha Swarnkar','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Debsoc','Club or group','Science & Technology Council','The Debate Society develops argumentation and public speaking through Model United Nations, parliamentary debates and extempore speaking.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Debsoc','Adarsh Dwivedi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Debsoc','Sukanya Singh Kirad','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Debsoc','Ujjawal Khatri','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Cricket','Club or group','Sports Council','Students across batches play cricket together, develop teamwork and build connections between senior and junior players.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Cricket','Akshat Tyagi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Cricket','Parth Pandey','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Cricket','Vijay Kumar Bijarnia','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Chess','Club or group','Sports Council','Open to players of all levels, the club encourages strategic thinking through friendly competition and shared practice.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Chess','Akshat Pandey','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Chess','Aditya Shukla','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Chess','Kapil Rajpurohit','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Chess','Kriti Bhambhani','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Basketball','Club or group','Sports Council','Players of all experience levels practise regularly and play matches together.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Basketball','Deepanshu Sharma','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Basketball','Hiitesh Gour','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Basketball','Shreyansh Agarwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Basketball','Umang Jindal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Quizzinga','Club or group','Science & Technology Council','LNMIIT''s quizzing club brings together trivia enthusiasts for quizzes, auctions and competitions.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Quizzinga','Akshit Bansal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Quizzinga','Shubh Shresth','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Quizzinga','Toshit P. Kumar','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Badminton','Club or group','Sports Council','Players train and compete through regular practice sessions and matches focused on improving performance.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Badminton','Naman Agrawal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Badminton','Raman Kumar Singh','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Badminton','Vanshika Garg','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Squash','Club or group','Sports Council','Members meet for regular squash practice, friendly matches and peer learning, from beginners to experienced players.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Squash','Prasann Dewan','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Squash','Rohit Bondada','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Table Tennis','Club or group','Sports Council','Members train, play friendly matches with other colleges and compete in tournaments. The profile mentions state-level players.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Table Tennis','Charu Arora','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Table Tennis','Pratham Kala','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Table Tennis','Soumya Jain','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Table Tennis','Urvi Salecha','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Lawn Tennis','Club or group','Sports Council','The club offers practice sessions, friendly matches and competitive tournaments for beginners and experienced players.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Lawn Tennis','Aditya Vyas','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Lawn Tennis','Krishna Prabhav','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Kabaddi','Club or group','Sports Council','The team trains and competes in kabaddi, with podium finishes at Despo and Udghosh mentioned in its profile.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Kabaddi','Arpit Singh','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Kabaddi','Bhavesh Rode','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Kabaddi','Ishan Bansal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Kabaddi','Naveen Kumawat','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Football','Club or group','Sports Council','LNMFC welcomes players and supporters, bringing students together for football and teamwork on and off the pitch.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Football','Anurag Tomar','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Football','Kartikeya Swami','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Football','Priyangshu Saha','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory(name,kind,parent_name,description) VALUES ('Volleyball','Club or group','Sports Council','The club holds practice sessions and friendly matches and participates in inter-college tournaments. Players of all experience levels are welcome.') ON CONFLICT(name) DO UPDATE SET description=excluded.description@@
INSERT INTO lnmiit_directory_roles VALUES ('Volleyball','Anisha Khandelwal','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Volleyball','Anvesh Gupta','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Volleyball','Priyanshi Kadian','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Volleyball','Saurav Rathi','Club contact') ON CONFLICT DO NOTHING@@
INSERT INTO lnmiit_directory_roles VALUES ('Volleyball','Vishesh Jain','Club contact') ON CONFLICT DO NOTHING@@
