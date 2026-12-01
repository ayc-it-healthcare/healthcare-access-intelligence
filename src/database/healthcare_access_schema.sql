--
-- PostgreSQL database dump
--

\restrict QeTUrGWE2Yl86nCnuMeMRFxkCoi4aXcyKsWZTcZpJlNm3YW5hT1OqGhrCs4YiWX

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-25 17:07:35

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 224 (class 1259 OID 16432)
-- Name: community_health_indicators; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.community_health_indicators (
    indicator_id integer NOT NULL,
    source_id integer NOT NULL,
    geography_type character varying(20) NOT NULL,
    geoid character varying(11) NOT NULL,
    boundary_vintage_year smallint,
    measure_code character varying(80) NOT NULL,
    measure_name character varying(255),
    measure_category character varying(100),
    release_year smallint NOT NULL,
    observation_year smallint,
    estimate_type character varying(20) NOT NULL,
    prevalence_pct numeric(5,2),
    lower_ci_pct numeric(5,2),
    upper_ci_pct numeric(5,2),
    CONSTRAINT community_health_indicators_estimate_type_check CHECK (((estimate_type)::text = ANY ((ARRAY['crude'::character varying, 'age_adjusted'::character varying])::text[]))),
    CONSTRAINT community_health_indicators_lower_ci_pct_check CHECK (((lower_ci_pct >= (0)::numeric) AND (lower_ci_pct <= (100)::numeric))),
    CONSTRAINT community_health_indicators_prevalence_pct_check CHECK (((prevalence_pct >= (0)::numeric) AND (prevalence_pct <= (100)::numeric))),
    CONSTRAINT community_health_indicators_upper_ci_pct_check CHECK (((upper_ci_pct >= (0)::numeric) AND (upper_ci_pct <= (100)::numeric)))
);


ALTER TABLE public.community_health_indicators OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16431)
-- Name: community_health_indicators_indicator_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.community_health_indicators ALTER COLUMN indicator_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.community_health_indicators_indicator_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 16389)
-- Name: data_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.data_sources (
    source_id integer NOT NULL,
    dataset_name character varying(255) NOT NULL,
    source_organization character varying(255) NOT NULL,
    source_url text,
    reporting_period character varying(100),
    geographic_level character varying(100),
    update_frequency character varying(100),
    download_date date,
    known_limitations text,
    geographic_coverage text,
    file_format character varying(100),
    key_fields text,
    dataset_description text,
    data_dictionary_url text,
    methodology_url text,
    data_type text,
    verification_status character varying(50)
);


ALTER TABLE public.data_sources OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16388)
-- Name: data_sources_source_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.data_sources ALTER COLUMN source_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.data_sources_source_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 221 (class 1259 OID 16399)
-- Name: geographic_areas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.geographic_areas (
    geography_type character varying(20) NOT NULL,
    geoid character varying(11) NOT NULL,
    boundary_vintage_year smallint NOT NULL,
    area_name character varying(255),
    state_fips character(2),
    county_geoid character(5),
    source_id integer,
    CONSTRAINT geographic_areas_geography_type_check CHECK (((geography_type)::text = ANY ((ARRAY['state'::character varying, 'county'::character varying, 'tract'::character varying, 'place'::character varying, 'zcta'::character varying])::text[]))),
    CONSTRAINT valid_geoid_format CHECK (((((geography_type)::text = 'state'::text) AND ((geoid)::text ~ '^[0-9]{2}$'::text)) OR (((geography_type)::text = ANY ((ARRAY['county'::character varying, 'zcta'::character varying])::text[])) AND ((geoid)::text ~ '^[0-9]{5}$'::text)) OR (((geography_type)::text = 'place'::text) AND ((geoid)::text ~ '^[0-9]{7}$'::text)) OR (((geography_type)::text = 'tract'::text) AND ((geoid)::text ~ '^[0-9]{11}$'::text))))
);


ALTER TABLE public.geographic_areas OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16414)
-- Name: healthcare_facilities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.healthcare_facilities (
    facid character varying(20) NOT NULL,
    source_id integer NOT NULL,
    facility_name character varying(150) NOT NULL,
    facility_type_code character varying(20),
    facility_type_description character varying(100),
    facility_status_code character varying(50),
    licensed_certified character varying(50),
    license_number character varying(30),
    license_status_description character varying(100),
    aspen_facid character varying(30),
    ccn character varying(20),
    npi character varying(20),
    hcai_id character varying(20),
    parent_facid character varying(20),
    capacity integer,
    address text,
    city character varying(100),
    zip_code character varying(5),
    county_name character varying(100),
    county_fips character(5),
    latitude numeric(10,7),
    longitude numeric(10,7),
    data_date date NOT NULL,
    isfacmain character varying(1),
    is_open boolean,
    license_active boolean,
    certified_only boolean,
    CONSTRAINT healthcare_facilities_capacity_check CHECK ((capacity >= 0))
);


ALTER TABLE public.healthcare_facilities OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16458)
-- Name: hrsa_shortage_areas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hrsa_shortage_areas (
    shortage_area_id integer NOT NULL,
    source_id integer NOT NULL,
    source_designation_id character varying(100),
    designation_name character varying(255),
    provider_category character varying(100),
    designation_type character varying(100),
    designation_status character varying(100),
    shortage_score numeric(5,2),
    designation_date date,
    reporting_period character varying(100),
    source_geographic_identifier character varying(100),
    geographic_description text,
    notes text,
    CONSTRAINT hrsa_shortage_areas_shortage_score_check CHECK ((shortage_score >= (0)::numeric))
);


ALTER TABLE public.hrsa_shortage_areas OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16457)
-- Name: hrsa_shortage_areas_shortage_area_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.hrsa_shortage_areas ALTER COLUMN shortage_area_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hrsa_shortage_areas_shortage_area_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 16499)
-- Name: staging_cdc_places_2025_ca; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.staging_cdc_places_2025_ca (
    year text,
    state_abbr text,
    state_desc text,
    county_name text,
    county_fips text,
    location_name text,
    data_source text,
    category text,
    measure text,
    data_value_unit text,
    data_value_type text,
    data_value text,
    data_value_footnote_symbol text,
    data_value_footnote text,
    low_confidence_limit text,
    high_confidence_limit text,
    total_population text,
    total_pop18plus text,
    geolocation text,
    location_id text,
    category_id text,
    measure_id text,
    data_value_type_id text,
    short_question_text text
);


ALTER TABLE public.staging_cdc_places_2025_ca OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16473)
-- Name: staging_cdph_facilities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.staging_cdph_facilities (
    licensed_certified text,
    flag text,
    t18_19 text,
    facid text,
    fac_status_type_code text,
    aspen_facid text,
    ccn text,
    terminat_sw text,
    participation_date text,
    approval_date text,
    npi text,
    can_be_deemed_fac_type text,
    can_be_certified_fac_type text,
    deemed text,
    ao_cd text,
    dmg_efctv_dt text,
    ao_trmntn_dt text,
    ao_name text,
    facname text,
    fac_type_code text,
    fac_fdr text,
    ltc text,
    capacity text,
    address text,
    city text,
    zip text,
    zip9 text,
    facadmin text,
    contact_email text,
    contact_fax text,
    contact_phone_number text,
    county_code text,
    county_name text,
    district_number text,
    district_name text,
    isfacmain text,
    parent_facid text,
    fac_fac_relationship_type_code text,
    start_date text,
    license_number text,
    business_name text,
    license_status_description text,
    initial_license_date text,
    license_effective_date text,
    license_expiration_date text,
    entity_type_description text,
    latitude text,
    longitude text,
    location text,
    hcai_id text,
    cclho_code text,
    cclho_name text,
    fips_county_code text,
    birthing_facility_flag text,
    trauma_ped_ctr text,
    trauma_ctr text,
    type_of_care text,
    critical_access_hospital text,
    data_date text
);


ALTER TABLE public.staging_cdph_facilities OWNER TO postgres;

--
-- TOC entry 4897 (class 2606 OID 16449)
-- Name: community_health_indicators community_health_indicators_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.community_health_indicators
    ADD CONSTRAINT community_health_indicators_pkey PRIMARY KEY (indicator_id);


--
-- TOC entry 4899 (class 2606 OID 16451)
-- Name: community_health_indicators community_health_indicators_source_id_geography_type_geoid__key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.community_health_indicators
    ADD CONSTRAINT community_health_indicators_source_id_geography_type_geoid__key UNIQUE (source_id, geography_type, geoid, release_year, measure_code, estimate_type);


--
-- TOC entry 4891 (class 2606 OID 16398)
-- Name: data_sources data_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.data_sources
    ADD CONSTRAINT data_sources_pkey PRIMARY KEY (source_id);


--
-- TOC entry 4893 (class 2606 OID 16408)
-- Name: geographic_areas geographic_areas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geographic_areas
    ADD CONSTRAINT geographic_areas_pkey PRIMARY KEY (geography_type, geoid, boundary_vintage_year);


--
-- TOC entry 4895 (class 2606 OID 16425)
-- Name: healthcare_facilities healthcare_facilities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.healthcare_facilities
    ADD CONSTRAINT healthcare_facilities_pkey PRIMARY KEY (facid);


--
-- TOC entry 4901 (class 2606 OID 16467)
-- Name: hrsa_shortage_areas hrsa_shortage_areas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hrsa_shortage_areas
    ADD CONSTRAINT hrsa_shortage_areas_pkey PRIMARY KEY (shortage_area_id);


--
-- TOC entry 4904 (class 2606 OID 16452)
-- Name: community_health_indicators community_health_indicators_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.community_health_indicators
    ADD CONSTRAINT community_health_indicators_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.data_sources(source_id);


--
-- TOC entry 4902 (class 2606 OID 16409)
-- Name: geographic_areas geographic_areas_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geographic_areas
    ADD CONSTRAINT geographic_areas_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.data_sources(source_id);


--
-- TOC entry 4903 (class 2606 OID 16426)
-- Name: healthcare_facilities healthcare_facilities_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.healthcare_facilities
    ADD CONSTRAINT healthcare_facilities_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.data_sources(source_id);


--
-- TOC entry 4905 (class 2606 OID 16468)
-- Name: hrsa_shortage_areas hrsa_shortage_areas_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hrsa_shortage_areas
    ADD CONSTRAINT hrsa_shortage_areas_source_id_fkey FOREIGN KEY (source_id) REFERENCES public.data_sources(source_id);


-- Completed on 2026-11-25 17:07:36

--
-- PostgreSQL database dump complete
--

\unrestrict QeTUrGWE2Yl86nCnuMeMRFxkCoi4aXcyKsWZTcZpJlNm3YW5hT1OqGhrCs4YiWX

