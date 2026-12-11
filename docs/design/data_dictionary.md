# AgroMarket – Phase IV Data Dictionary & Table Justifications

* **Project:** AgroMarket
* **Student:** Claire (ID: `28855`)
* **Group:** C
* **Dataset:** `FAOSTAT_Rwanda_Agriculture_2022_2024.csv` (597 rows, Rwanda, 2022–2024)
* **Database:** Oracle 21c XE (`c_28855_claire_agromarket_db`)

---

## 1. Table Justifications, 3NF Normalization & Keys

### `COUNTRY`
* **Purpose:** Stores the geographic area/country associated with each agricultural observation (e.g., `Rwanda`).
* **3NF Normalization:** `country_name` depends solely on `country_id` with no repeating groups or transitive dependencies.
* **Keys:** Surrogate primary key `country_id` (`NUMBER(10)`) for clean numeric joins; `country_name` is enforced as `UNIQUE` to avoid duplicate country records.

### `ITEM`
* **Purpose:** Stores agricultural commodities/products (such as `Avocados`, `Bananas`, `Barley`, `Beans, dry`).
* **3NF Normalization:** `item_name` depends directly on `item_id` with no repeating or derived columns.
* **Keys:** Surrogate primary key `item_id` (`NUMBER(10)`) with `item_name` enforced as `UNIQUE`.

### `ELEMENT`
* **Purpose:** Stores measurement indicators/elements (such as `Area harvested`, `Yield`, `Production`, `Stocks`).
* **3NF Normalization:** `element_name` depends solely on `element_id` with no transitive dependencies.
* **Keys:** Surrogate primary key `element_id` (`NUMBER(10)`) with `element_name` enforced as `UNIQUE`.

### `UNIT`
* **Purpose:** Stores measurement units (such as `ha`, `kg/ha`, `t`, `No`, `An`).
* **3NF Normalization:** Moving unit names into a dedicated `UNIT` table eliminates repeating unit text across hundreds of observation rows and avoids transitive dependencies.
* **Keys:** Surrogate primary key `unit_id` (`NUMBER(10)`) with `unit_name` enforced as `UNIQUE`.

### `YEAR`
* **Purpose:** Stores statistical reporting years (`2022`, `2023`, `2024`).
* **3NF Normalization:** `year_value` depends solely on `year_id`, guarded by a `CHECK` constraint for valid year values.
* **Keys:** Surrogate primary key `year_id` (`NUMBER(10)`) with `year_value` enforced as `UNIQUE`.

### `OBSERVATION`
* **Purpose:** Stores each agricultural measurement record connecting a country, item, element, unit, and year.
* **3NF Normalization:** Each non-key `value` depends on the full observation key (`observation_id` / unique combination of dimension foreign keys), while descriptive labels remain in their respective dimension tables rather than repeating on every row.
* **Keys:** Surrogate primary key `observation_id` (`NUMBER(10)`), plus a composite `UNIQUE` constraint on `(country_id, item_id, element_id, unit_id, year_id)` so each dimension combination is recorded once cleanly.

---

## 2. Data Dictionary

### `COUNTRY`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `country_id` | `NUMBER(10)` | No | `PK` (`pk_country`) | Unique identifier for each country/area row. |
| `country_name` | `VARCHAR2(100)` | No | `NOT NULL`, `UQ` (`uq_country_name`) | Country name from CSV `Area`; must be present and unique. |

### `ITEM`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `item_id` | `NUMBER(10)` | No | `PK` (`pk_item`) | Unique identifier for each agricultural commodity. |
| `item_name` | `VARCHAR2(120)` | No | `NOT NULL`, `UQ` (`uq_item_name`) | Commodity name from CSV `Item`; must be present and unique. |

### `ELEMENT`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `element_id` | `NUMBER(10)` | No | `PK` (`pk_element`) | Unique identifier for each statistical measurement element. |
| `element_name` | `VARCHAR2(120)` | No | `NOT NULL`, `UQ` (`uq_element_name`) | Measurement indicator from CSV `Element`; must be present and unique. |

### `UNIT`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `unit_id` | `NUMBER(10)` | No | `PK` (`pk_unit`) | Unique identifier for each measurement unit. |
| `unit_name` | `VARCHAR2(50)` | No | `NOT NULL`, `UQ` (`uq_unit_name`) | Unit label from CSV `Unit`; must be present and unique. |

### `YEAR`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `year_id` | `NUMBER(10)` | No | `PK` (`pk_year`) | Unique identifier for each statistical year. |
| `year_value` | `NUMBER(4)` | No | `NOT NULL`, `UQ` (`uq_year_value`), `CK` (`ck_year_value`) | Year from CSV `Year` (`BETWEEN 1900 AND 2100`); unique per year. |

### `OBSERVATION`
| Column | Data type | Null? | Constraint | Why/description |
| :--- | :--- | :--- | :--- | :--- |
| `observation_id` | `NUMBER(10)` | No | `PK` (`pk_observation`) | Unique identifier for each observation record. |
| `country_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_observation_country`) -> `COUNTRY(country_id)` | Links observation to parent country (`NO ACTION` on delete). |
| `item_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_observation_item`) -> `ITEM(item_id)` | Links observation to parent item (`NO ACTION` on delete). |
| `element_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_observation_element`) -> `ELEMENT(element_id)` | Links observation to parent element (`NO ACTION` on delete). |
| `unit_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_observation_unit`) -> `UNIT(unit_id)` | Links observation to parent unit (`NO ACTION` on delete). |
| `year_id` | `NUMBER(10)` | No | `NOT NULL`, `FK` (`fk_observation_year`) -> `YEAR(year_id)` | Links observation to parent year (`NO ACTION` on delete). |
| `value` | `NUMBER(15,2)` | Yes | `CK` (`ck_observation_value`) | Numeric reading from CSV `Value` (`>= 0` when provided); nullable because 12 rows in the CSV have blank values. |
