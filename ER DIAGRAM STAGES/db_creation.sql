--
-- PostgreSQL database dump
--

-- Dumped from database version 14.5
-- Dumped by pg_dump version 14.5

-- Started on 2024-01-03 16:56:23 CET

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 980 (class 1247 OID 17714)
-- Name: eventday; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.eventday AS ENUM (
    'Day 1',
    'Day 2',
    'Day 3'
);


ALTER TYPE public.eventday OWNER TO postgres;

--
-- TOC entry 977 (class 1247 OID 17695)
-- Name: task_state; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.task_state AS ENUM (
    'backlog',
    'in progress',
    'completed'
);


ALTER TYPE public.task_state OWNER TO postgres;

--
-- TOC entry 248 (class 1255 OID 17709)
-- Name: check_normal_helper_shifts(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_normal_helper_shifts() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF (
    SELECT COUNT(*)
    FROM HasShorter
    WHERE NormalHelperName = NEW.NormalHelperName
  ) NOT BETWEEN 0 AND 3 THEN
    RAISE EXCEPTION 'A normal helper must have 0 to 3 shifts';
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.check_normal_helper_shifts() OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 17711)
-- Name: check_normal_helper_super_helper(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_normal_helper_super_helper() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF (
    SELECT COUNT(*)
    FROM NormalHelper
    WHERE Name = NEW.Name AND LastName = NEW.LastName AND Telephone = NEW.Telephone
  ) > 0 THEN
    RAISE EXCEPTION 'A Normal Helper cannot be a Super Helper';
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.check_normal_helper_super_helper() OWNER TO postgres;

--
-- TOC entry 247 (class 1255 OID 17707)
-- Name: check_team_size(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_team_size() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF (
    SELECT COUNT(*)
    FROM Belong
    WHERE TeamName = NEW.TeamName
  ) NOT BETWEEN 3 AND 5 THEN
    RAISE EXCEPTION 'A team must have 3 to 5 staff members';
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.check_team_size() OWNER TO postgres;

--
-- TOC entry 261 (class 1255 OID 17688)
-- Name: insert_superhelper_and_work(character varying, character varying, character varying); Type: PROCEDURE; Schema: public; Owner: postgres
--

CREATE PROCEDURE public.insert_superhelper_and_work(IN p_name character varying, IN p_lastname character varying, IN p_telephone character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Insert or update SuperHelper
    INSERT INTO SuperHelper(Name, LastName, Telephone)
    VALUES (p_name, p_lastname, p_telephone)
    ON CONFLICT ON CONSTRAINT superhelper_pkey
    DO UPDATE SET Name = EXCLUDED.Name;

    -- Insert or update Work
    INSERT INTO Work(SuperHelperName, SuperHelperLastName, SuperHelperTelephone)
    VALUES (p_name, p_lastname, p_telephone)
    ON CONFLICT ON CONSTRAINT work_pkey
    DO UPDATE SET SuperHelperName = EXCLUDED.SuperHelperName;
END;
$$;


ALTER PROCEDURE public.insert_superhelper_and_work(IN p_name character varying, IN p_lastname character varying, IN p_telephone character varying) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 209 (class 1259 OID 17200)
-- Name: alert; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alert (
    alertid integer NOT NULL,
    description text
);


ALTER TABLE public.alert OWNER TO postgres;

--
-- TOC entry 210 (class 1259 OID 17205)
-- Name: analyze_proposal; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.analyze_proposal (
    proposalid integer NOT NULL,
    teamname character varying(255)
);


ALTER TABLE public.analyze_proposal OWNER TO postgres;

--
-- TOC entry 211 (class 1259 OID 17208)
-- Name: assignedto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.assignedto (
    teamname character varying(255) NOT NULL,
    taskid integer NOT NULL
);


ALTER TABLE public.assignedto OWNER TO postgres;

--
-- TOC entry 212 (class 1259 OID 17211)
-- Name: belong; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.belong (
    staffmember_name character varying(255) NOT NULL,
    staffmember_lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    teamname character varying(255) NOT NULL
);


ALTER TABLE public.belong OWNER TO postgres;

--
-- TOC entry 213 (class 1259 OID 17216)
-- Name: contain; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.contain (
    shiftid integer NOT NULL,
    finalprogram character varying(255) NOT NULL
);


ALTER TABLE public.contain OWNER TO postgres;

--
-- TOC entry 214 (class 1259 OID 17219)
-- Name: create_task; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.create_task (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    taskid integer NOT NULL
);


ALTER TABLE public.create_task OWNER TO postgres;

--
-- TOC entry 215 (class 1259 OID 17227)
-- Name: externalstakeholder; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.externalstakeholder (
    stakeholdername character varying(255) NOT NULL
);


ALTER TABLE public.externalstakeholder OWNER TO postgres;

--
-- TOC entry 216 (class 1259 OID 17230)
-- Name: finalprogram; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.finalprogram (
    excellink character varying(255) NOT NULL
);


ALTER TABLE public.finalprogram OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 17233)
-- Name: financial; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.financial (
    supportid integer NOT NULL,
    amount numeric(10,2)
);


ALTER TABLE public.financial OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 17241)
-- Name: haslonger; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.haslonger (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    shiftid integer NOT NULL
);


ALTER TABLE public.haslonger OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 17246)
-- Name: hasshorter; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hasshorter (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    shiftid integer NOT NULL
);


ALTER TABLE public.hasshorter OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 17251)
-- Name: location; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.location (
    supportid integer NOT NULL,
    street character varying(255),
    number integer,
    zipcode integer
);


ALTER TABLE public.location OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 17254)
-- Name: maincoordinator; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.maincoordinator (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL
);


ALTER TABLE public.maincoordinator OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 17259)
-- Name: material; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material (
    supportid integer NOT NULL,
    itemnr integer,
    materialdescription character varying(255)
);


ALTER TABLE public.material OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 17262)
-- Name: meeting; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.meeting (
    meetingid integer NOT NULL,
    date date,
    purpose text,
    report text
);


ALTER TABLE public.meeting OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 17267)
-- Name: message; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.message (
    messageid integer NOT NULL,
    text text
);


ALTER TABLE public.message OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 17272)
-- Name: normalhelper; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.normalhelper (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL
);


ALTER TABLE public.normalhelper OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 17277)
-- Name: operationalteam; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.operationalteam (
    teamname character varying(255) NOT NULL,
    email character varying(255)
);


ALTER TABLE public.operationalteam OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 17282)
-- Name: organize; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.organize (
    meetingid integer NOT NULL,
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL
);


ALTER TABLE public.organize OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 17287)
-- Name: participate; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.participate (
    meetingid integer NOT NULL,
    teamname character varying(255) NOT NULL
);


ALTER TABLE public.participate OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 17290)
-- Name: proposal; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.proposal (
    proposalid integer NOT NULL,
    text text,
    outcome text
);


ALTER TABLE public.proposal OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 17295)
-- Name: provide; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provide (
    supportid integer,
    stakeholdername character varying(255) NOT NULL
);


ALTER TABLE public.provide OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 17298)
-- Name: publish; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.publish (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    finalprogram character varying(255) NOT NULL
);


ALTER TABLE public.publish OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 17303)
-- Name: receive; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.receive (
    messageid integer NOT NULL,
    externalstakeholder character varying(255) NOT NULL
);


ALTER TABLE public.receive OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 17306)
-- Name: send; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.send (
    messageid integer NOT NULL,
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL
);


ALTER TABLE public.send OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 17311)
-- Name: sent_to; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sent_to (
    teamname character varying(255) NOT NULL,
    alertid integer NOT NULL
);


ALTER TABLE public.sent_to OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 17314)
-- Name: shift; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shift (
    shiftid integer NOT NULL,
    duration integer,
    location character varying(255),
    description text,
    day text,
    CONSTRAINT check_valid_day_values CHECK ((day = ANY (ARRAY['Day 1'::text, 'Day 2'::text, 'Day 3'::text])))
);


ALTER TABLE public.shift OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 17319)
-- Name: staffmember; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.staffmember (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL
);


ALTER TABLE public.staffmember OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 17324)
-- Name: stakeholder; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stakeholder (
    stakeholdername character varying(255) NOT NULL,
    vatnr character varying(20),
    telephone character varying(20),
    address character varying(255),
    referencepersonname character varying(255),
    referencepersonlastname character varying(255)
);


ALTER TABLE public.stakeholder OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 17329)
-- Name: student; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.student (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    gender character(1),
    birthdate date,
    degreecourse character varying(255),
    graduationdate date,
    email character varying(255)
);


ALTER TABLE public.student OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 17334)
-- Name: submit; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.submit (
    proposalid integer NOT NULL,
    stakeholdername character varying(255)
);


ALTER TABLE public.submit OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 17337)
-- Name: superhelper; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.superhelper (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL
);


ALTER TABLE public.superhelper OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 17342)
-- Name: support; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.support (
    supportid integer NOT NULL
);


ALTER TABLE public.support OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 17345)
-- Name: task; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.task (
    taskid integer NOT NULL,
    startdate date,
    deadline date,
    description text,
    platformname character varying(255),
    state public.task_state
);


ALTER TABLE public.task OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 17350)
-- Name: team; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.team (
    teamname character varying(255) NOT NULL,
    teamdescription text,
    assignedbudget numeric(10,2),
    telephone character varying(20)
);


ALTER TABLE public.team OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 17355)
-- Name: triggers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.triggers (
    taskid integer NOT NULL,
    alertid integer NOT NULL
);


ALTER TABLE public.triggers OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 17358)
-- Name: volounteer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.volounteer (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    teamname character varying(255) NOT NULL
);


ALTER TABLE public.volounteer OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 17363)
-- Name: work; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.work (
    name character varying(255) NOT NULL,
    lastname character varying(255) NOT NULL,
    telephone character varying(20) NOT NULL,
    teamname character varying(255) NOT NULL
);


ALTER TABLE public.work OWNER TO postgres;

--
-- TOC entry 3852 (class 0 OID 17200)
-- Dependencies: 209
-- Data for Name: alert; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3853 (class 0 OID 17205)
-- Dependencies: 210
-- Data for Name: analyze_proposal; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3854 (class 0 OID 17208)
-- Dependencies: 211
-- Data for Name: assignedto; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.assignedto (teamname, taskid) VALUES ('Sport', 1);
INSERT INTO public.assignedto (teamname, taskid) VALUES ('Catering', 4);
INSERT INTO public.assignedto (teamname, taskid) VALUES ('Logistics', 8);
INSERT INTO public.assignedto (teamname, taskid) VALUES ('Party', 4);


--
-- TOC entry 3855 (class 0 OID 17211)
-- Dependencies: 212
-- Data for Name: belong; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Arianna', 'Calderara', '1234', 'Sport');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Emanuele', 'Signore', '1234', 'Sport');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Luca', 'Pedrotti', '1234', 'Sport');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Isotta', 'Vazzoler', '1234', 'Catering');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Cecilia', 'Castagnetti', '1234', 'Catering');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Lavinia', 'Pagliarin', '1234', 'Catering');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Melany', 'Brianese', '1234', 'Contacts-Accomodation');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Carlotta', 'Rudari', '1234', 'Contacts-Accomodation');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Simone', 'Rosace', '1234', 'Contacts-Accomodation');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Mattia', 'Badano', '1234', 'Party');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Irene', 'Avezzù', '1234', 'Party');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Giacomo', 'Longo', '1234', 'Party');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Theresa', 'Handig', '1234', 'Graphics');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Lara', 'Farkas', '1234', 'Graphics');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Gabriele', 'Armani', '1234', 'Graphics');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Soki', 'Logistica', '1234', 'Logistics');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Sveva', 'Tecchia', '1234', 'Logistics');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Emily', 'York', '1234', 'PR-Media');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Daniel', 'Favaro', '1234', 'PR-Media');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Mattia', 'Benedetti', '1234', 'PR-Media');
INSERT INTO public.belong (staffmember_name, staffmember_lastname, telephone, teamname) VALUES ('Matteo', 'Valerio', '1234', 'Sponsor');


--
-- TOC entry 3856 (class 0 OID 17216)
-- Dependencies: 213
-- Data for Name: contain; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3857 (class 0 OID 17219)
-- Dependencies: 214
-- Data for Name: create_task; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3858 (class 0 OID 17227)
-- Dependencies: 215
-- Data for Name: externalstakeholder; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3859 (class 0 OID 17230)
-- Dependencies: 216
-- Data for Name: finalprogram; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3860 (class 0 OID 17233)
-- Dependencies: 217
-- Data for Name: financial; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.financial (supportid, amount) VALUES (1, 1000.00);
INSERT INTO public.financial (supportid, amount) VALUES (2, 2000.00);
INSERT INTO public.financial (supportid, amount) VALUES (3, 3000.00);
INSERT INTO public.financial (supportid, amount) VALUES (4, 4000.00);
INSERT INTO public.financial (supportid, amount) VALUES (5, 5000.00);


--
-- TOC entry 3861 (class 0 OID 17241)
-- Dependencies: 218
-- Data for Name: haslonger; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.haslonger (name, lastname, telephone, shiftid) VALUES ('Annalisa', 'Alberto', '3888142605', 1);
INSERT INTO public.haslonger (name, lastname, telephone, shiftid) VALUES ('Annalisa', 'Alberto', '3888142605', 2);


--
-- TOC entry 3862 (class 0 OID 17246)
-- Dependencies: 219
-- Data for Name: hasshorter; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3863 (class 0 OID 17251)
-- Dependencies: 220
-- Data for Name: location; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3864 (class 0 OID 17254)
-- Dependencies: 221
-- Data for Name: maincoordinator; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3865 (class 0 OID 17259)
-- Dependencies: 222
-- Data for Name: material; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3866 (class 0 OID 17262)
-- Dependencies: 223
-- Data for Name: meeting; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3867 (class 0 OID 17267)
-- Dependencies: 224
-- Data for Name: message; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3868 (class 0 OID 17272)
-- Dependencies: 225
-- Data for Name: normalhelper; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Melany', 'Brianese', '3888142605');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Avery', 'Perez', '6677');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Ethan', 'Nguyen', '2233');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Scarlett', 'Fernandez', '8899');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('James', 'Lopez', '3322');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Lily', 'Gutierrez', '5544');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Henry', 'Tran', '7788');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Natalie', 'Turner', '1122');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Logan', 'Cooper', '3344');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Aria', 'Flores', '5566');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Owen', 'Hill', '7799');
INSERT INTO public.normalhelper (name, lastname, telephone) VALUES ('Aiden', 'Jackson', '2233');


--
-- TOC entry 3869 (class 0 OID 17277)
-- Dependencies: 226
-- Data for Name: operationalteam; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.operationalteam (teamname, email) VALUES ('Sport', 'sports@snowdays.it');
INSERT INTO public.operationalteam (teamname, email) VALUES ('Party', 'party@snowdays.it');
INSERT INTO public.operationalteam (teamname, email) VALUES ('Logistics', 'logistics@snowdays.it');
INSERT INTO public.operationalteam (teamname, email) VALUES ('Sponsor', 'sponsor@snowdays.it');
INSERT INTO public.operationalteam (teamname, email) VALUES ('Contacts-Accomodation', 'c_and_a@snowdays.it');


--
-- TOC entry 3870 (class 0 OID 17282)
-- Dependencies: 227
-- Data for Name: organize; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3871 (class 0 OID 17287)
-- Dependencies: 228
-- Data for Name: participate; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3872 (class 0 OID 17290)
-- Dependencies: 229
-- Data for Name: proposal; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3873 (class 0 OID 17295)
-- Dependencies: 230
-- Data for Name: provide; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.provide (supportid, stakeholdername) VALUES (2, 'Zero Rh+');
INSERT INTO public.provide (supportid, stakeholdername) VALUES (1, 'CMP');
INSERT INTO public.provide (supportid, stakeholdername) VALUES (3, 'Kronplatz');
INSERT INTO public.provide (supportid, stakeholdername) VALUES (4, 'Carezza Ski');


--
-- TOC entry 3874 (class 0 OID 17298)
-- Dependencies: 231
-- Data for Name: publish; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3875 (class 0 OID 17303)
-- Dependencies: 232
-- Data for Name: receive; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3876 (class 0 OID 17306)
-- Dependencies: 233
-- Data for Name: send; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3877 (class 0 OID 17311)
-- Dependencies: 234
-- Data for Name: sent_to; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3878 (class 0 OID 17314)
-- Dependencies: 235
-- Data for Name: shift; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (1, 4, 'Main Hall', 'Event Setup', 'Day 1');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (2, 6, 'Conference Room', 'Catering Coordination', 'Day 2');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (3, 5, 'Outdoor Area', 'Guest Assistance', 'Day 3');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (4, 3, 'Lounge Area', 'Registration Desk', 'Day 1');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (5, 4, 'Exhibition Hall', 'Booth Setup', 'Day 2');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (6, 5, 'Main Hall', 'Security Patrol', 'Day 3');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (7, 6, 'Outdoor Stage', 'Entertainment Management', 'Day 1');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (8, 4, 'VIP Lounge', 'VIP Guest Assistance', 'Day 2');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (9, 3, 'Main Hall', 'Photography Coverage', 'Day 3');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (10, 5, 'Registration Area', 'Attendee Check-In', 'Day 1');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (11, 4, 'Exhibition Hall', 'Booth Assistance', 'Day 2');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (12, 6, 'Main Stage', 'Speaker Support', 'Day 3');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (13, 5, 'VIP Lounge', 'VIP Guest Reception', 'Day 1');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (14, 3, 'Outdoor Area', 'Event Security', 'Day 2');
INSERT INTO public.shift (shiftid, duration, location, description, day) VALUES (15, 4, 'Main Hall', 'Clean-up', 'Day 3');


--
-- TOC entry 3879 (class 0 OID 17319)
-- Dependencies: 236
-- Data for Name: staffmember; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Arianna', 'Calderara', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Emanuele', 'Signore', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Luca', 'Pedrotti', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Isotta', 'Vazzoler', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Cecilia', 'Castagnetti', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Lavinia', 'Pagliarin', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Melany', 'Brianese', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Carlotta', 'Rudari', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Simone', 'Rosace', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Mattia', 'Badano', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Irene', 'Avezzù', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Giacomo', 'Longo', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Theresa', 'Handig', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Lara', 'Farkas', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Gabriele', 'Armani', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Emily', 'York', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Daniel', 'Favaro', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Mattia', 'Benedetti', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Soki', 'Logistica', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Sveva', 'Tecchia', '1234');
INSERT INTO public.staffmember (name, lastname, telephone) VALUES ('Matteo', 'Valerio', '1234');


--
-- TOC entry 3880 (class 0 OID 17324)
-- Dependencies: 237
-- Data for Name: stakeholder; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.stakeholder (stakeholdername, vatnr, telephone, address, referencepersonname, referencepersonlastname) VALUES ('Kronplatz', '0000', '1234', 'Via Brunico 1', 'Thomas', 'Reitner');
INSERT INTO public.stakeholder (stakeholdername, vatnr, telephone, address, referencepersonname, referencepersonlastname) VALUES ('Carezza Ski', '0000', '1234', 'Sport Hotel 2', 'Maria', 'Hofer');
INSERT INTO public.stakeholder (stakeholdername, vatnr, telephone, address, referencepersonname, referencepersonlastname) VALUES ('Forst Group', '0000', '1234', 'Via Bolzano 1', 'Andrea', 'Rossi');
INSERT INTO public.stakeholder (stakeholdername, vatnr, telephone, address, referencepersonname, referencepersonlastname) VALUES ('Allianz Bank', '0000', '1234', 'Via Carducci 13', 'Francesco', 'Trerè');
INSERT INTO public.stakeholder (stakeholdername, vatnr, telephone, address, referencepersonname, referencepersonlastname) VALUES ('Zero Rh+', '0000', '1234', 'Via Bolzano 12', 'Andrea', 'Pizzi');
INSERT INTO public.stakeholder (stakeholdername, vatnr, telephone, address, referencepersonname, referencepersonlastname) VALUES ('CMP', '0000', '1234', 'Via Bolzano 13', 'Elena', 'Bianchi');


--
-- TOC entry 3881 (class 0 OID 17329)
-- Dependencies: 238
-- Data for Name: student; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Melany', 'Brianese', '3888142605', 'F', '2001-09-03', 'Business Informatics', '2024-03-21', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Annalisa', 'Alberto', '3888142605', 'F', '2001-04-15', 'Economics', '2024-03-18', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Chiara', 'Dercoli', '1234', 'F', '2001-06-09', 'BI', '2024-09-12', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Chiara', 'Marabini', '1234', 'F', '2001-04-05', 'Education', '2024-05-31', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Martina', 'Monterisi', '1234', 'F', '2001-03-17', 'Arts', '2024-03-20', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('John', 'Doe', '5678', 'M', '2000-05-25', 'Computer Science', '2023-12-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Alice', 'Johnson', '9101', 'F', '2002-08-12', 'Engineering', '2025-05-18', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Carlos', 'Gomez', '2345', 'M', '1999-11-03', 'Business Administration', '2023-06-30', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Emily', 'Smith', '6789', 'F', '2003-02-19', 'Psychology', '2024-08-10', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('David', 'Anderson', '3456', 'M', '2000-07-08', 'Biology', '2023-09-22', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Sophia', 'Chang', '7890', 'F', '2002-01-14', 'Mathematics', '2024-04-05', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Michael', 'Brown', '1122', 'M', '2001-09-30', 'Chemistry', '2023-11-12', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Emma', 'Miller', '4455', 'F', '2003-04-27', 'History', '2024-07-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Ethan', 'Taylor', '9988', 'M', '2000-12-10', 'Physics', '2023-10-08', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Olivia', 'Martinez', '6677', 'F', '2002-06-14', 'Political Science', '2024-05-30', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Mia', 'Ramirez', '8899', 'F', '2003-09-22', 'Sociology', '2024-11-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Liam', 'Garcia', '3322', 'M', '2000-04-18', 'English Literature', '2023-08-12', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Isabella', 'Hernandez', '5544', 'F', '2002-11-27', 'Economics', '2024-09-05', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Noah', 'Lopez', '7788', 'M', '1999-07-03', 'Communication Studies', '2023-10-18', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Ava', 'Williams', '1122', 'F', '2003-02-10', 'Computer Engineering', '2024-06-20', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Lucas', 'Adams', '3344', 'M', '2000-08-15', 'Psychiatry', '2023-12-02', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Sophie', 'Baker', '5566', 'F', '2002-04-30', 'Electrical Engineering', '2024-08-08', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Jackson', 'Fisher', '7799', 'M', '1999-12-05', 'Biochemistry', '2023-09-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Chloe', 'Wang', '4433', 'F', '2001-07-18', 'Civil Engineering', '2024-06-10', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Elijah', 'Nguyen', '9900', 'M', '2000-02-25', 'Art History', '2023-11-30', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Zoe', 'Kim', '1122', 'F', '2002-09-08', 'Political Science', '2024-07-20', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Caleb', 'Chen', '6655', 'M', '1999-04-12', 'Mechanical Engineering', '2023-10-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Grace', 'Gordon', '8899', 'F', '2003-01-23', 'Public Health', '2024-08-25', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Mason', 'OConnor', '3344', 'M', '2000-06-17', 'Computer Science', '2023-09-12', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Hannah', 'Liu', '5566', 'F', '2002-03-30', 'Finance', '2024-04-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Landon', 'Evans', '7788', 'M', '1999-08-05', 'Psychology', '2023-12-18', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Aria', 'Park', '0011', 'F', '2003-11-12', 'Chemical Engineering', '2024-05-28', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Leo', 'Miller', '2233', 'M', '2000-12-28', 'Biology', '2023-08-02', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Avery', 'Perez', '6677', 'F', '2002-05-14', 'Computer Engineering', '2024-05-30', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Ethan', 'Nguyen', '2233', 'M', '2001-01-18', 'Political Science', '2023-07-25', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Scarlett', 'Fernandez', '8899', 'F', '2003-08-22', 'Economics', '2024-11-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('James', 'Lopez', '3322', 'M', '2000-03-18', 'Business Administration', '2023-08-12', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Lily', 'Gutierrez', '5544', 'F', '2002-10-27', 'Mechanical Engineering', '2024-09-05', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Henry', 'Tran', '7788', 'M', '1999-06-03', 'Biomedical Sciences', '2023-10-18', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Natalie', 'Turner', '1122', 'F', '2003-01-10', 'Computer Science', '2024-06-20', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Logan', 'Cooper', '3344', 'M', '2000-07-15', 'Environmental Science', '2023-12-02', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Aria', 'Flores', '5566', 'F', '2002-04-29', 'Chemistry', '2024-08-08', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Owen', 'Hill', '7799', 'M', '1999-11-05', 'Psychology', '2023-09-15', NULL);
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Aiden', 'Jackson', '2233', 'M', '2001-01-08', 'Environmental Science', '2023-07-25', 'default@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Arianna', 'Calderara', '1234', 'F', '2001-05-26', 'Business Informatics', '2024-03-21', 'acalderara@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Melany', 'Brianese', '1234', 'F', '2000-09-03', 'Business Informatics', '2024-03-21', 'mbrianese@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Carlotta', 'Rudari', '1234', 'F', '2000-02-12', 'Design', '2025-09-10', 'crduari@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Matteo', 'Valerio', '1234', 'M', '2000-01-20', 'Economics', '2024-03-21', 'mvalerio@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Luca', 'Pedrotti', '1234', 'M', '2000-11-12', 'Economics', '2023-03-21', 'lpedrotti@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Emanuele', 'Signore', '1234', 'M', '1999-03-29', 'Mechanical Engineering', '2024-03-21', 'esignore@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Mattia', 'Badano', '1234', 'M', '2000-02-10', 'Economics', '2023-03-21', 'mbadano@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Irene', 'Avezzù', '1234', 'F', '2002-10-29', 'Computer Science', '2025-03-21', 'iavezzu@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Giacomo', 'Longo', '1234', 'M', '2002-10-09', 'Economics', '2025-03-21', 'glongo@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Isotta', 'Vazzoler', '1234', 'F', '2000-03-07', 'Finance', '2024-09-20', 'ivazzoler@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Cecilia', 'Castagnetti', '1234', 'F', '2000-03-27', 'Finance', '2024-09-20', 'ccastagnettiunibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Lavinia', 'Pagliarin', '1234', 'F', '2000-03-27', 'Finance', '2024-09-20', 'lpagliarin@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Soki', 'Logistica', '1234', 'F', '1997-03-27', 'Electrical Engineering', '2024-09-20', 'schroukate@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Sveva', 'Tecchia', '1234', 'F', '1999-04-12', 'Finance', '2024-09-20', 'stecchia@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Simone', 'Rosace', '1234', 'M', '1998-04-12', 'Engineering', '2024-09-20', 'srosace@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Theresa', 'Handig', '1234', 'F', '2000-03-27', 'Design', '2024-09-20', 'thandig@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Luca', 'Pini', '1234', 'M', '2000-03-27', 'Economics', '2024-09-20', 'lpini@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Gabriele', 'Fantozzi', '1234', 'M', '2000-03-27', 'Economics', '2023-09-20', 'gfantozzi@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Gabriele', 'Armani', '1234', 'M', '2001-09-04', 'Design', '2024-09-20', 'garmani@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Lara', 'Farkas', '1234', 'F', '2001-09-04', 'Design', '2024-09-20', 'lfarkas@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Emily', 'York', '1234', 'F', '2001-09-04', 'Life Sciences', '2024-09-20', 'eyork@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Daniel', 'Favaro', '1234', 'M', '2001-09-04', 'Economics', '2024-09-20', 'dfavaro@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Mattia', 'Benedetti', '1234', 'M', '2001-09-04', 'Engineering', '2023-09-20', 'mbenedetti@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Andrea', 'Pasetto', '1234', 'M', '2001-09-04', 'Design', '2024-09-20', 'apasetto@unibz.it');
INSERT INTO public.student (name, lastname, telephone, gender, birthdate, degreecourse, graduationdate, email) VALUES ('Salome', 'Grandinger', '1234', 'F', '2001-09-04', 'Design', '2024-09-20', 'garmani@unibz.it');


--
-- TOC entry 3882 (class 0 OID 17334)
-- Dependencies: 239
-- Data for Name: submit; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3883 (class 0 OID 17337)
-- Dependencies: 240
-- Data for Name: superhelper; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.superhelper (name, lastname, telephone) VALUES ('Michael', 'Brown', '1122');
INSERT INTO public.superhelper (name, lastname, telephone) VALUES ('Annalisa', 'Alberto', '3888142605');
INSERT INTO public.superhelper (name, lastname, telephone) VALUES ('Emma', 'Miller', '4455');
INSERT INTO public.superhelper (name, lastname, telephone) VALUES ('Elijah', 'Nguyen', '9900');
INSERT INTO public.superhelper (name, lastname, telephone) VALUES ('Zoe', 'Kim', '1122');
INSERT INTO public.superhelper (name, lastname, telephone) VALUES ('Caleb', 'Chen', '6655');


--
-- TOC entry 3884 (class 0 OID 17342)
-- Dependencies: 241
-- Data for Name: support; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.support (supportid) VALUES (1);
INSERT INTO public.support (supportid) VALUES (2);
INSERT INTO public.support (supportid) VALUES (3);
INSERT INTO public.support (supportid) VALUES (4);
INSERT INTO public.support (supportid) VALUES (5);
INSERT INTO public.support (supportid) VALUES (6);
INSERT INTO public.support (supportid) VALUES (7);
INSERT INTO public.support (supportid) VALUES (8);
INSERT INTO public.support (supportid) VALUES (9);
INSERT INTO public.support (supportid) VALUES (10);
INSERT INTO public.support (supportid) VALUES (11);
INSERT INTO public.support (supportid) VALUES (12);
INSERT INTO public.support (supportid) VALUES (13);
INSERT INTO public.support (supportid) VALUES (14);
INSERT INTO public.support (supportid) VALUES (15);


--
-- TOC entry 3885 (class 0 OID 17345)
-- Dependencies: 242
-- Data for Name: task; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (3, '2023-02-05', '2023-02-20', 'Finalize Rentals Lists', 'Trello', 'in progress');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (4, '2023-03-10', '2023-03-25', 'Contact DJs and Videographers', 'Google Drive', 'completed');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (5, '2023-04-15', '2023-04-30', 'Analyze Commercialist contract', 'Trello', 'backlog');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (6, '2023-05-20', '2023-06-05', 'Coordinate Catering Services', 'Slack', 'in progress');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (7, '2023-06-25', '2023-07-10', 'Design and Print Event Flyers', 'Google Drive', 'completed');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (8, '2023-07-30', '2023-08-14', 'Arrange Transportation for Participants', 'Trello', 'backlog');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (9, '2023-08-19', '2023-09-03', 'Negotiate jackets sponsors proposals', 'Slack', 'in progress');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (10, '2023-09-10', '2023-09-25', 'Plan Entertainment Program', 'Google Drive', 'completed');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (11, '2023-10-01', '2023-10-15', 'Set Up Audio-Visual Equipment', 'Slack', 'backlog');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (12, '2023-11-05', '2023-11-20', 'Finalize Sponsorship Brochures', 'Google Drive', 'in progress');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (13, '2023-12-10', '2023-12-25', 'Execute Social Media Promotion', 'Google Drive', 'completed');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (14, '2024-01-01', '2024-01-15', 'Pre sets for photos', 'Google Drive', 'backlog');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (15, '2024-02-05', '2024-02-20', 'Prepare Final Program Schedule', 'Trello', 'in progress');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (16, '2024-03-10', '2024-03-25', 'Arrange VIP Guest Accommodations', 'Google Drive', 'completed');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (2, '2023-01-01', '2023-01-15', 'Press Conference Roadmap', 'Slack', 'completed');
INSERT INTO public.task (taskid, startdate, deadline, description, platformname, state) VALUES (1, '2023-09-12', '2023-10-12', 'Location Scouting Kronplatz', 'Trello', 'completed');


--
-- TOC entry 3886 (class 0 OID 17350)
-- Dependencies: 243
-- Data for Name: team; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Sport', 'tournaments, rentals, basecamp', 300.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Party', 'opening ceremony, parties, drink management', 3000.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('IT', 'website, database, nfc bracelets', 100.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Contacts-Accomodation', 'enrolment and accomodatiion allocation', 100.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Sponsor', 'sponsor deals, sponsorship packages', 20000.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Logistics', 'buses and materials', 20.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('PR-Media', 'event campaign, promotion, social media', 500.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Graphics', 'merchandise, social media, material branding', 900.00, '3888142605');
INSERT INTO public.team (teamname, teamdescription, assignedbudget, telephone) VALUES ('Catering', 'food', 7000.00, '1234567891');


--
-- TOC entry 3887 (class 0 OID 17355)
-- Dependencies: 244
-- Data for Name: triggers; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3888 (class 0 OID 17358)
-- Dependencies: 245
-- Data for Name: volounteer; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.volounteer (name, lastname, telephone, teamname) VALUES ('Melany', 'Brianese', '3888142605', 'IT');
INSERT INTO public.volounteer (name, lastname, telephone, teamname) VALUES ('Owen', 'Hill', '7799', 'Sponsor');


--
-- TOC entry 3889 (class 0 OID 17363)
-- Dependencies: 246
-- Data for Name: work; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 3589 (class 2606 OID 17369)
-- Name: alert alert_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert
    ADD CONSTRAINT alert_pkey PRIMARY KEY (alertid);


--
-- TOC entry 3591 (class 2606 OID 17371)
-- Name: analyze_proposal analyze_proposal_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analyze_proposal
    ADD CONSTRAINT analyze_proposal_pkey PRIMARY KEY (proposalid);


--
-- TOC entry 3593 (class 2606 OID 17373)
-- Name: assignedto assignedto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignedto
    ADD CONSTRAINT assignedto_pkey PRIMARY KEY (teamname, taskid);


--
-- TOC entry 3595 (class 2606 OID 17375)
-- Name: belong belong_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.belong
    ADD CONSTRAINT belong_pkey PRIMARY KEY (staffmember_name, staffmember_lastname, telephone, teamname);


--
-- TOC entry 3597 (class 2606 OID 17377)
-- Name: contain contain_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.contain
    ADD CONSTRAINT contain_pkey PRIMARY KEY (shiftid, finalprogram);


--
-- TOC entry 3599 (class 2606 OID 17379)
-- Name: create_task create_task_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.create_task
    ADD CONSTRAINT create_task_pkey PRIMARY KEY (name, lastname, telephone, taskid);


--
-- TOC entry 3601 (class 2606 OID 17383)
-- Name: externalstakeholder externalstakeholder_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.externalstakeholder
    ADD CONSTRAINT externalstakeholder_pkey PRIMARY KEY (stakeholdername);


--
-- TOC entry 3603 (class 2606 OID 17385)
-- Name: finalprogram finalprogram_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.finalprogram
    ADD CONSTRAINT finalprogram_pkey PRIMARY KEY (excellink);


--
-- TOC entry 3605 (class 2606 OID 17387)
-- Name: financial financial_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.financial
    ADD CONSTRAINT financial_pkey PRIMARY KEY (supportid);


--
-- TOC entry 3607 (class 2606 OID 17391)
-- Name: haslonger haslonger_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.haslonger
    ADD CONSTRAINT haslonger_pkey PRIMARY KEY (name, lastname, telephone, shiftid);


--
-- TOC entry 3609 (class 2606 OID 17393)
-- Name: hasshorter hasshorter_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hasshorter
    ADD CONSTRAINT hasshorter_pkey PRIMARY KEY (name, lastname, telephone, shiftid);


--
-- TOC entry 3611 (class 2606 OID 17395)
-- Name: location location_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT location_pkey PRIMARY KEY (supportid);


--
-- TOC entry 3613 (class 2606 OID 17397)
-- Name: maincoordinator maincoordinator_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maincoordinator
    ADD CONSTRAINT maincoordinator_pkey PRIMARY KEY (name, lastname, telephone);


--
-- TOC entry 3615 (class 2606 OID 17399)
-- Name: material material_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material
    ADD CONSTRAINT material_pkey PRIMARY KEY (supportid);


--
-- TOC entry 3617 (class 2606 OID 17401)
-- Name: meeting meeting_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT meeting_pkey PRIMARY KEY (meetingid);


--
-- TOC entry 3619 (class 2606 OID 17403)
-- Name: message message_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.message
    ADD CONSTRAINT message_pkey PRIMARY KEY (messageid);


--
-- TOC entry 3621 (class 2606 OID 17405)
-- Name: normalhelper normalhelper_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.normalhelper
    ADD CONSTRAINT normalhelper_pkey PRIMARY KEY (name, lastname, telephone);


--
-- TOC entry 3623 (class 2606 OID 17407)
-- Name: operationalteam operationalteam_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.operationalteam
    ADD CONSTRAINT operationalteam_pkey PRIMARY KEY (teamname);


--
-- TOC entry 3625 (class 2606 OID 17409)
-- Name: organize organize_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organize
    ADD CONSTRAINT organize_pkey PRIMARY KEY (meetingid, name, lastname, telephone);


--
-- TOC entry 3627 (class 2606 OID 17411)
-- Name: participate participate_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.participate
    ADD CONSTRAINT participate_pkey PRIMARY KEY (meetingid, teamname);


--
-- TOC entry 3629 (class 2606 OID 17413)
-- Name: proposal proposal_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.proposal
    ADD CONSTRAINT proposal_pkey PRIMARY KEY (proposalid);


--
-- TOC entry 3631 (class 2606 OID 17415)
-- Name: provide provide_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provide
    ADD CONSTRAINT provide_pkey PRIMARY KEY (stakeholdername);


--
-- TOC entry 3633 (class 2606 OID 17417)
-- Name: publish publish_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publish
    ADD CONSTRAINT publish_pkey PRIMARY KEY (name, lastname, telephone, finalprogram);


--
-- TOC entry 3635 (class 2606 OID 17419)
-- Name: receive receive_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.receive
    ADD CONSTRAINT receive_pkey PRIMARY KEY (messageid, externalstakeholder);


--
-- TOC entry 3637 (class 2606 OID 17421)
-- Name: send send_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.send
    ADD CONSTRAINT send_pkey PRIMARY KEY (messageid, name, lastname, telephone);


--
-- TOC entry 3639 (class 2606 OID 17423)
-- Name: sent_to sent_to_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sent_to
    ADD CONSTRAINT sent_to_pkey PRIMARY KEY (teamname, alertid);


--
-- TOC entry 3641 (class 2606 OID 17425)
-- Name: shift shift_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shift
    ADD CONSTRAINT shift_pkey PRIMARY KEY (shiftid);


--
-- TOC entry 3643 (class 2606 OID 17427)
-- Name: staffmember staffmember_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staffmember
    ADD CONSTRAINT staffmember_pkey PRIMARY KEY (name, lastname, telephone);


--
-- TOC entry 3645 (class 2606 OID 17429)
-- Name: stakeholder stakeholder_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stakeholder
    ADD CONSTRAINT stakeholder_pkey PRIMARY KEY (stakeholdername);


--
-- TOC entry 3647 (class 2606 OID 17431)
-- Name: student student_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.student
    ADD CONSTRAINT student_pkey PRIMARY KEY (name, lastname, telephone);


--
-- TOC entry 3649 (class 2606 OID 17433)
-- Name: submit submit_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.submit
    ADD CONSTRAINT submit_pkey PRIMARY KEY (proposalid);


--
-- TOC entry 3651 (class 2606 OID 17435)
-- Name: superhelper superhelper_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.superhelper
    ADD CONSTRAINT superhelper_pkey PRIMARY KEY (name, lastname, telephone);


--
-- TOC entry 3653 (class 2606 OID 17437)
-- Name: support support_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support
    ADD CONSTRAINT support_pkey PRIMARY KEY (supportid);


--
-- TOC entry 3655 (class 2606 OID 17439)
-- Name: task task_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT task_pkey PRIMARY KEY (taskid);


--
-- TOC entry 3657 (class 2606 OID 17441)
-- Name: team team_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.team
    ADD CONSTRAINT team_pkey PRIMARY KEY (teamname);


--
-- TOC entry 3659 (class 2606 OID 17443)
-- Name: triggers triggers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.triggers
    ADD CONSTRAINT triggers_pkey PRIMARY KEY (taskid, alertid);


--
-- TOC entry 3661 (class 2606 OID 17445)
-- Name: volounteer volounteer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.volounteer
    ADD CONSTRAINT volounteer_pkey PRIMARY KEY (name, lastname, telephone, teamname);


--
-- TOC entry 3663 (class 2606 OID 17447)
-- Name: work work_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work
    ADD CONSTRAINT work_pkey PRIMARY KEY (name, lastname, telephone, teamname);


--
-- TOC entry 3710 (class 2620 OID 17710)
-- Name: hasshorter check_normal_helper_shifts_trigger; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER check_normal_helper_shifts_trigger BEFORE INSERT OR UPDATE ON public.hasshorter FOR EACH ROW EXECUTE FUNCTION public.check_normal_helper_shifts();


--
-- TOC entry 3711 (class 2620 OID 17712)
-- Name: superhelper check_normal_helper_super_helper_trigger; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER check_normal_helper_super_helper_trigger BEFORE INSERT ON public.superhelper FOR EACH ROW EXECUTE FUNCTION public.check_normal_helper_super_helper();


--
-- TOC entry 3709 (class 2620 OID 17708)
-- Name: belong check_team_size_trigger; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER check_team_size_trigger BEFORE INSERT OR UPDATE ON public.belong FOR EACH ROW EXECUTE FUNCTION public.check_team_size();

ALTER TABLE public.belong DISABLE TRIGGER check_team_size_trigger;


--
-- TOC entry 3664 (class 2606 OID 17448)
-- Name: analyze_proposal analyze_proposal_proposalid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analyze_proposal
    ADD CONSTRAINT analyze_proposal_proposalid_fkey FOREIGN KEY (proposalid) REFERENCES public.proposal(proposalid);


--
-- TOC entry 3665 (class 2606 OID 17453)
-- Name: analyze_proposal analyze_proposal_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.analyze_proposal
    ADD CONSTRAINT analyze_proposal_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.operationalteam(teamname);


--
-- TOC entry 3666 (class 2606 OID 17458)
-- Name: assignedto assignedto_taskid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignedto
    ADD CONSTRAINT assignedto_taskid_fkey FOREIGN KEY (taskid) REFERENCES public.task(taskid);


--
-- TOC entry 3667 (class 2606 OID 17463)
-- Name: assignedto assignedto_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.assignedto
    ADD CONSTRAINT assignedto_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3668 (class 2606 OID 17468)
-- Name: belong belong_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.belong
    ADD CONSTRAINT belong_name_lastname_telephone_fkey FOREIGN KEY (staffmember_name, staffmember_lastname, telephone) REFERENCES public.staffmember(name, lastname, telephone);


--
-- TOC entry 3669 (class 2606 OID 17473)
-- Name: belong belong_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.belong
    ADD CONSTRAINT belong_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3670 (class 2606 OID 17478)
-- Name: contain contain_finalprogram_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.contain
    ADD CONSTRAINT contain_finalprogram_fkey FOREIGN KEY (finalprogram) REFERENCES public.finalprogram(excellink);


--
-- TOC entry 3671 (class 2606 OID 17483)
-- Name: contain contain_shiftid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.contain
    ADD CONSTRAINT contain_shiftid_fkey FOREIGN KEY (shiftid) REFERENCES public.shift(shiftid);


--
-- TOC entry 3672 (class 2606 OID 17488)
-- Name: create_task create_task_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.create_task
    ADD CONSTRAINT create_task_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.maincoordinator(name, lastname, telephone);


--
-- TOC entry 3673 (class 2606 OID 17493)
-- Name: create_task create_task_taskid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.create_task
    ADD CONSTRAINT create_task_taskid_fkey FOREIGN KEY (taskid) REFERENCES public.task(taskid);


--
-- TOC entry 3674 (class 2606 OID 17498)
-- Name: externalstakeholder externalstakeholder_stakeholdername_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.externalstakeholder
    ADD CONSTRAINT externalstakeholder_stakeholdername_fkey FOREIGN KEY (stakeholdername) REFERENCES public.stakeholder(stakeholdername);


--
-- TOC entry 3675 (class 2606 OID 17503)
-- Name: financial financial_supportid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.financial
    ADD CONSTRAINT financial_supportid_fkey FOREIGN KEY (supportid) REFERENCES public.support(supportid);


--
-- TOC entry 3676 (class 2606 OID 17518)
-- Name: haslonger haslonger_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.haslonger
    ADD CONSTRAINT haslonger_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.superhelper(name, lastname, telephone);


--
-- TOC entry 3677 (class 2606 OID 17523)
-- Name: haslonger haslonger_shiftid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.haslonger
    ADD CONSTRAINT haslonger_shiftid_fkey FOREIGN KEY (shiftid) REFERENCES public.shift(shiftid);


--
-- TOC entry 3678 (class 2606 OID 17528)
-- Name: hasshorter hasshorter_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hasshorter
    ADD CONSTRAINT hasshorter_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.normalhelper(name, lastname, telephone);


--
-- TOC entry 3679 (class 2606 OID 17533)
-- Name: hasshorter hasshorter_shiftid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hasshorter
    ADD CONSTRAINT hasshorter_shiftid_fkey FOREIGN KEY (shiftid) REFERENCES public.shift(shiftid);


--
-- TOC entry 3680 (class 2606 OID 17538)
-- Name: location location_supportid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.location
    ADD CONSTRAINT location_supportid_fkey FOREIGN KEY (supportid) REFERENCES public.support(supportid);


--
-- TOC entry 3681 (class 2606 OID 17543)
-- Name: maincoordinator maincoordinator_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maincoordinator
    ADD CONSTRAINT maincoordinator_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.student(name, lastname, telephone);


--
-- TOC entry 3682 (class 2606 OID 17548)
-- Name: material material_supportid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material
    ADD CONSTRAINT material_supportid_fkey FOREIGN KEY (supportid) REFERENCES public.support(supportid);


--
-- TOC entry 3683 (class 2606 OID 17553)
-- Name: normalhelper normalhelper_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.normalhelper
    ADD CONSTRAINT normalhelper_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.student(name, lastname, telephone);


--
-- TOC entry 3684 (class 2606 OID 17558)
-- Name: operationalteam operationalteam_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.operationalteam
    ADD CONSTRAINT operationalteam_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3685 (class 2606 OID 17563)
-- Name: organize organize_meetingid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organize
    ADD CONSTRAINT organize_meetingid_fkey FOREIGN KEY (meetingid) REFERENCES public.meeting(meetingid);


--
-- TOC entry 3686 (class 2606 OID 17568)
-- Name: organize organize_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organize
    ADD CONSTRAINT organize_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.maincoordinator(name, lastname, telephone);


--
-- TOC entry 3687 (class 2606 OID 17573)
-- Name: participate participate_meetingid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.participate
    ADD CONSTRAINT participate_meetingid_fkey FOREIGN KEY (meetingid) REFERENCES public.meeting(meetingid);


--
-- TOC entry 3688 (class 2606 OID 17578)
-- Name: participate participate_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.participate
    ADD CONSTRAINT participate_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3689 (class 2606 OID 17583)
-- Name: provide provide_stakeholdername_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provide
    ADD CONSTRAINT provide_stakeholdername_fkey FOREIGN KEY (stakeholdername) REFERENCES public.stakeholder(stakeholdername);


--
-- TOC entry 3690 (class 2606 OID 17588)
-- Name: provide provide_supportid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provide
    ADD CONSTRAINT provide_supportid_fkey FOREIGN KEY (supportid) REFERENCES public.support(supportid);


--
-- TOC entry 3691 (class 2606 OID 17593)
-- Name: publish publish_finalprogram_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publish
    ADD CONSTRAINT publish_finalprogram_fkey FOREIGN KEY (finalprogram) REFERENCES public.finalprogram(excellink);


--
-- TOC entry 3692 (class 2606 OID 17598)
-- Name: publish publish_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publish
    ADD CONSTRAINT publish_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.maincoordinator(name, lastname, telephone);


--
-- TOC entry 3693 (class 2606 OID 17603)
-- Name: receive receive_externalstakeholder_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.receive
    ADD CONSTRAINT receive_externalstakeholder_fkey FOREIGN KEY (externalstakeholder) REFERENCES public.externalstakeholder(stakeholdername);


--
-- TOC entry 3694 (class 2606 OID 17608)
-- Name: receive receive_messageid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.receive
    ADD CONSTRAINT receive_messageid_fkey FOREIGN KEY (messageid) REFERENCES public.message(messageid);


--
-- TOC entry 3695 (class 2606 OID 17613)
-- Name: send send_messageid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.send
    ADD CONSTRAINT send_messageid_fkey FOREIGN KEY (messageid) REFERENCES public.message(messageid);


--
-- TOC entry 3696 (class 2606 OID 17618)
-- Name: send send_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.send
    ADD CONSTRAINT send_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.maincoordinator(name, lastname, telephone);


--
-- TOC entry 3697 (class 2606 OID 17623)
-- Name: sent_to sent_to_alertid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sent_to
    ADD CONSTRAINT sent_to_alertid_fkey FOREIGN KEY (alertid) REFERENCES public.alert(alertid);


--
-- TOC entry 3698 (class 2606 OID 17628)
-- Name: sent_to sent_to_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sent_to
    ADD CONSTRAINT sent_to_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3699 (class 2606 OID 17633)
-- Name: staffmember staffmember_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.staffmember
    ADD CONSTRAINT staffmember_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.student(name, lastname, telephone);


--
-- TOC entry 3700 (class 2606 OID 17638)
-- Name: submit submit_proposalid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.submit
    ADD CONSTRAINT submit_proposalid_fkey FOREIGN KEY (proposalid) REFERENCES public.proposal(proposalid);


--
-- TOC entry 3701 (class 2606 OID 17643)
-- Name: submit submit_stakeholdername_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.submit
    ADD CONSTRAINT submit_stakeholdername_fkey FOREIGN KEY (stakeholdername) REFERENCES public.externalstakeholder(stakeholdername);


--
-- TOC entry 3702 (class 2606 OID 17648)
-- Name: superhelper superhelper_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.superhelper
    ADD CONSTRAINT superhelper_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.student(name, lastname, telephone);


--
-- TOC entry 3703 (class 2606 OID 17653)
-- Name: triggers triggers_alertid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.triggers
    ADD CONSTRAINT triggers_alertid_fkey FOREIGN KEY (alertid) REFERENCES public.alert(alertid);


--
-- TOC entry 3704 (class 2606 OID 17658)
-- Name: triggers triggers_taskid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.triggers
    ADD CONSTRAINT triggers_taskid_fkey FOREIGN KEY (taskid) REFERENCES public.task(taskid);


--
-- TOC entry 3705 (class 2606 OID 17663)
-- Name: volounteer volounteer_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.volounteer
    ADD CONSTRAINT volounteer_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.normalhelper(name, lastname, telephone);


--
-- TOC entry 3706 (class 2606 OID 17668)
-- Name: volounteer volounteer_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.volounteer
    ADD CONSTRAINT volounteer_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3707 (class 2606 OID 17673)
-- Name: work work_name_lastname_telephone_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work
    ADD CONSTRAINT work_name_lastname_telephone_fkey FOREIGN KEY (name, lastname, telephone) REFERENCES public.superhelper(name, lastname, telephone);


--
-- TOC entry 3708 (class 2606 OID 17678)
-- Name: work work_teamname_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work
    ADD CONSTRAINT work_teamname_fkey FOREIGN KEY (teamname) REFERENCES public.team(teamname);


--
-- TOC entry 3851 (class 6104 OID 17683)
-- Name: test; Type: PUBLICATION; Schema: -; Owner: pg_database_owner
--

CREATE PUBLICATION test FOR ALL TABLES WITH (publish = 'insert, update, delete, truncate');


ALTER PUBLICATION test OWNER TO pg_database_owner;

--
-- TOC entry 3895 (class 0 OID 0)
-- Dependencies: 209
-- Name: TABLE alert; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.alert TO pg_database_owner;


--
-- TOC entry 3896 (class 0 OID 0)
-- Dependencies: 210
-- Name: TABLE analyze_proposal; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.analyze_proposal TO pg_database_owner;


--
-- TOC entry 3897 (class 0 OID 0)
-- Dependencies: 211
-- Name: TABLE assignedto; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.assignedto TO pg_database_owner;


--
-- TOC entry 3898 (class 0 OID 0)
-- Dependencies: 212
-- Name: TABLE belong; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.belong TO pg_database_owner;


--
-- TOC entry 3899 (class 0 OID 0)
-- Dependencies: 213
-- Name: TABLE contain; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.contain TO pg_database_owner;


--
-- TOC entry 3900 (class 0 OID 0)
-- Dependencies: 214
-- Name: TABLE create_task; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.create_task TO pg_database_owner;


--
-- TOC entry 3901 (class 0 OID 0)
-- Dependencies: 215
-- Name: TABLE externalstakeholder; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.externalstakeholder TO pg_database_owner;


--
-- TOC entry 3902 (class 0 OID 0)
-- Dependencies: 216
-- Name: TABLE finalprogram; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.finalprogram TO pg_database_owner;


--
-- TOC entry 3903 (class 0 OID 0)
-- Dependencies: 217
-- Name: TABLE financial; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.financial TO pg_database_owner;


--
-- TOC entry 3904 (class 0 OID 0)
-- Dependencies: 218
-- Name: TABLE haslonger; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.haslonger TO pg_database_owner;


--
-- TOC entry 3905 (class 0 OID 0)
-- Dependencies: 219
-- Name: TABLE hasshorter; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.hasshorter TO pg_database_owner;


--
-- TOC entry 3906 (class 0 OID 0)
-- Dependencies: 220
-- Name: TABLE location; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.location TO pg_database_owner;


--
-- TOC entry 3907 (class 0 OID 0)
-- Dependencies: 221
-- Name: TABLE maincoordinator; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.maincoordinator TO pg_database_owner;


--
-- TOC entry 3908 (class 0 OID 0)
-- Dependencies: 222
-- Name: TABLE material; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.material TO pg_database_owner;


--
-- TOC entry 3909 (class 0 OID 0)
-- Dependencies: 223
-- Name: TABLE meeting; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.meeting TO pg_database_owner;


--
-- TOC entry 3910 (class 0 OID 0)
-- Dependencies: 224
-- Name: TABLE message; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.message TO pg_database_owner;


--
-- TOC entry 3911 (class 0 OID 0)
-- Dependencies: 225
-- Name: TABLE normalhelper; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.normalhelper TO pg_database_owner;


--
-- TOC entry 3912 (class 0 OID 0)
-- Dependencies: 226
-- Name: TABLE operationalteam; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.operationalteam TO pg_database_owner;


--
-- TOC entry 3913 (class 0 OID 0)
-- Dependencies: 227
-- Name: TABLE organize; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.organize TO pg_database_owner;


--
-- TOC entry 3914 (class 0 OID 0)
-- Dependencies: 228
-- Name: TABLE participate; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.participate TO pg_database_owner;


--
-- TOC entry 3915 (class 0 OID 0)
-- Dependencies: 229
-- Name: TABLE proposal; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.proposal TO pg_database_owner;


--
-- TOC entry 3916 (class 0 OID 0)
-- Dependencies: 230
-- Name: TABLE provide; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.provide TO pg_database_owner;


--
-- TOC entry 3917 (class 0 OID 0)
-- Dependencies: 231
-- Name: TABLE publish; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.publish TO pg_database_owner;


--
-- TOC entry 3918 (class 0 OID 0)
-- Dependencies: 232
-- Name: TABLE receive; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.receive TO pg_database_owner;


--
-- TOC entry 3919 (class 0 OID 0)
-- Dependencies: 233
-- Name: TABLE send; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.send TO pg_database_owner;


--
-- TOC entry 3920 (class 0 OID 0)
-- Dependencies: 234
-- Name: TABLE sent_to; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.sent_to TO pg_database_owner;


--
-- TOC entry 3921 (class 0 OID 0)
-- Dependencies: 235
-- Name: TABLE shift; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.shift TO pg_database_owner;


--
-- TOC entry 3922 (class 0 OID 0)
-- Dependencies: 236
-- Name: TABLE staffmember; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.staffmember TO pg_database_owner;


--
-- TOC entry 3923 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE stakeholder; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.stakeholder TO pg_database_owner;


--
-- TOC entry 3924 (class 0 OID 0)
-- Dependencies: 238
-- Name: TABLE student; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.student TO pg_database_owner;


--
-- TOC entry 3925 (class 0 OID 0)
-- Dependencies: 239
-- Name: TABLE submit; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.submit TO pg_database_owner;


--
-- TOC entry 3926 (class 0 OID 0)
-- Dependencies: 240
-- Name: TABLE superhelper; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.superhelper TO pg_database_owner;


--
-- TOC entry 3927 (class 0 OID 0)
-- Dependencies: 241
-- Name: TABLE support; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.support TO pg_database_owner;


--
-- TOC entry 3928 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE task; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.task TO pg_database_owner;


--
-- TOC entry 3929 (class 0 OID 0)
-- Dependencies: 243
-- Name: TABLE team; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.team TO pg_database_owner;


--
-- TOC entry 3930 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE triggers; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.triggers TO pg_database_owner;


--
-- TOC entry 3931 (class 0 OID 0)
-- Dependencies: 245
-- Name: TABLE volounteer; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.volounteer TO pg_database_owner;


--
-- TOC entry 3932 (class 0 OID 0)
-- Dependencies: 246
-- Name: TABLE work; Type: ACL; Schema: public; Owner: postgres
--

GRANT ALL ON TABLE public.work TO pg_database_owner;


-- Completed on 2024-01-03 16:56:24 CET

--
-- PostgreSQL database dump complete
--

