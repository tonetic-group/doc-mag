DELETE FROM dbinfo WHERE keytype = 'dbversion_LMSWarehousePlugin';

/* ---------------------------------------------------
 Structure of table "wh_measures"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_measures_id_seq;
CREATE SEQUENCE wh_measures_id_seq;
DROP TABLE IF EXISTS wh_measures CASCADE;
CREATE TABLE wh_measures (
	id                     integer      DEFAULT nextval('wh_measures_id_seq'::text) NOT NULL,
	name                   varchar(100) NOT NULL,
	description            text         DEFAULT NULL,
	PRIMARY KEY (id),
	UNIQUE (name)
);

INSERT INTO wh_measures(name, description) VALUES ('szt.', 'Sztuka');

/* ---------------------------------------------------
 Structure of table "wh_prefixes"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_prefixes_id_seq;
CREATE SEQUENCE wh_prefixes_id_seq;
DROP TABLE IF EXISTS wh_prefixes CASCADE;
CREATE TABLE wh_prefixes (
    id                     integer      DEFAULT nextval('wh_prefixes_id_seq'::text) NOT NULL,
    prefix                 varchar(100) NOT NULL,
    description            text         DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE (prefix)
);

/* ---------------------------------------------------
 Structure of table "wh_products_groups"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_groups_id_seq;
CREATE SEQUENCE wh_products_groups_id_seq;
DROP TABLE IF EXISTS wh_products_groups CASCADE;
CREATE TABLE wh_products_groups (
	id                     integer      DEFAULT nextval('wh_products_groups_id_seq'::text) NOT NULL,
	name                   varchar(100) NOT NULL,
	description            text         DEFAULT NULL,
	PRIMARY KEY (id),
	UNIQUE (name)
);

INSERT INTO wh_products_groups(name, description) VALUES ('Sieciowe', 'Urządzenia sieciowe');
/* ---------------------------------------------------
 Structure of table "wh_producers"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_producers_id_seq;
CREATE SEQUENCE wh_producers_id_seq;
DROP TABLE IF EXISTS wh_producers CASCADE;
CREATE TABLE wh_producers (
	id                     integer      DEFAULT nextval('wh_producers_id_seq'::text) NOT NULL,
	name                   varchar(100) NOT NULL,
	description            text         DEFAULT NULL,
	netdeviceproducer_id   integer      DEFAULT NULL
		REFERENCES netdeviceproducers (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	PRIMARY KEY (id),
	UNIQUE (name)
);
/* ---------------------------------------------------
 Structure of table "wh_products"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_id_seq;
CREATE SEQUENCE wh_products_id_seq;
DROP TABLE IF EXISTS wh_products CASCADE;
CREATE TABLE wh_products (
	id                     integer      DEFAULT nextval('wh_products_id_seq'::text) NOT NULL,
	symbol                 varchar(100) NOT NULL,
-- symbol = name from netdevicesmodels if connected to netdevice
	name                   varchar(255) NOT NULL,
-- name = name from netdevicesmodels if connected to netdevice
	type                   smallint     NOT NULL DEFAULT 1,
-- type = 1 for product, 2 for service
	description            text         DEFAULT NULL,
	netdevicemodel_id      integer      DEFAULT NULL
		REFERENCES netdevicemodels (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	producer_id            integer      DEFAULT NULL
		REFERENCES wh_producers (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	tax_id                 integer      NOT NULL
		REFERENCES taxes (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	measure_id             integer      NOT NULL
		REFERENCES wh_measures (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	group_id               integer      DEFAULT NULL
		REFERENCES wh_products_groups (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	prefix_id               integer      DEFAULT NULL
		REFERENCES wh_prefixes (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	pkwiu                  varchar(100) DEFAULT NULL,
	sww                    varchar(100) DEFAULT NULL,
    taxcategory            smallint     NOT NULL DEFAULT 0,
    guaranteeperiod        smallint     NOT NULL DEFAULT 0,
    barcode                varchar(13)  DEFAULT NULL,
	PRIMARY KEY (id),
    CONSTRAINT wh_products_barcode_ukey UNIQUE (barcode),
    UNIQUE (symbol),
	UNIQUE (name)
);
/* ---------------------------------------------------
 Structure of table "wh_products_items"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_items_id_seq;
CREATE SEQUENCE wh_products_items_id_seq;
DROP TABLE IF EXISTS wh_products_items CASCADE;
CREATE TABLE wh_products_items (
	id                     integer      DEFAULT nextval('wh_products_items_id_seq'::text) NOT NULL,
	item_name              varchar(100) NOT NULL,
	product_id             integer      NOT NULL
		REFERENCES wh_products (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	netdev_id              integer      DEFAULT NULL
		REFERENCES netdevices (id) ON DELETE RESTRICT ON UPDATE CASCADE,
-- netdev_id only for connected netdevices
	sn                     varchar(100) NOT NULL,
-- sn is duplicated from netdevices if connected to netdevices
    multipack_code         varchar(100) DEFAULT NULL,
    description            text         DEFAULT NULL,
	PRIMARY KEY (id),
	UNIQUE (sn)
);
/* ---------------------------------------------------
 Structure of table "wh_products_items_macs"
----------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_items_macs_id_seq;
CREATE SEQUENCE wh_products_items_macs_id_seq;
DROP TABLE IF EXISTS wh_products_items_macs CASCADE;
CREATE TABLE wh_products_items_macs (
    id               integer     DEFAULT nextval('wh_products_items_macs_id_seq'::text) NOT NULL,
    product_item_id  integer     NOT NULL
        CONSTRAINT wh_products_items_macs_product_item_id_fkey REFERENCES wh_products_items (id) ON DELETE CASCADE ON UPDATE CASCADE,
    netdev_mac_id    integer     DEFAULT NULL
        CONSTRAINT wh_products_items_macs_netdev_mac_id_fkey REFERENCES netdevicemacs (id) ON DELETE CASCADE ON UPDATE CASCADE,
    label            varchar(30) NOT NULL,
    mac              varchar(17) NOT NULL,
    main             smallint    DEFAULT 0 NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT wh_products_items_macs_mac_ukey UNIQUE (mac),
    CONSTRAINT wh_products_items_macs_product_item_id_label_ukey UNIQUE (product_item_id, label)
);
CREATE INDEX wh_products_items_macs_product_item_id_idx ON wh_products_items_macs (product_item_id);
CREATE INDEX wh_products_items_macs_netdev_mac_id_idx ON wh_products_items_macs (netdev_mac_id);
CREATE INDEX wh_products_items_macs_label_idx ON wh_products_items_macs (label);
/* ---------------------------------------------------
 Structure of table "wh_prices"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_prices_id_seq;
CREATE SEQUENCE wh_prices_id_seq;
DROP TABLE IF EXISTS wh_prices CASCADE;
CREATE TABLE wh_prices (
	id                     integer      DEFAULT nextval('wh_prices_id_seq'::text) NOT NULL,
	name                   varchar(100) NOT NULL,
	description            text         DEFAULT NULL,
	PRIMARY KEY (id),
	UNIQUE (name)
);

INSERT INTO wh_prices(name, description) VALUES ('Detaliczna', 'Cena sprzedaży Detaliczna');
/* ---------------------------------------------------
 Structure of table "wh_products_prices"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_prices_id_seq;
CREATE SEQUENCE wh_products_prices_id_seq;
DROP TABLE IF EXISTS wh_products_prices CASCADE;
CREATE TABLE wh_products_prices (
	id                     integer       DEFAULT nextval('wh_products_prices_id_seq'::text) NOT NULL,
	product_id             integer       NOT NULL
		REFERENCES wh_products (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	price_id               integer       NOT NULL
		REFERENCES wh_prices (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	net_price              numeric(21,2) NOT NULL,
	gross_price            numeric(21,2) NOT NULL,
	is_default             smallint      NOT NULL DEFAULT 0,
-- default = 1 -> default sale price
	PRIMARY KEY (id),
	UNIQUE (product_id, price_id)
);
/* ---------------------------------------------------
 Structure of table "wh_warehouses"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_warehouses_id_seq;
CREATE SEQUENCE wh_warehouses_id_seq;
DROP TABLE IF EXISTS wh_warehouses CASCADE;
CREATE TABLE wh_warehouses (
	id                     integer       DEFAULT nextval('wh_warehouses_id_seq'::text) NOT NULL,
	symbol                 varchar(100)  NOT NULL,
	name                   varchar(100)  NOT NULL,
	description            text          DEFAULT NULL,
	forsales               smallint      NOT NULL DEFAULT 0,
-- forsales = 1->warehouse for sale, 0->not for sales
	main                   smallint      NOT NULL DEFAULT 0,
-- main = 1->main warehouse
-- main can be for sales or not
    virtual                smallint      NOT NULL DEFAULT 0,
-- virtual = 1->virtual warehouse
    division_id            integer       NOT NULL
	   REFERENCES divisions (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	PRIMARY KEY (id),
	UNIQUE (symbol),
	UNIQUE (name)
);
/* ---------------------------------------------------
 Structure of table "wh_documents"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_documents_id_seq;
CREATE SEQUENCE wh_documents_id_seq;
DROP TABLE IF EXISTS wh_documents CASCADE;
CREATE TABLE wh_documents (
	id                     integer       DEFAULT nextval('wh_documents_id_seq'::text) NOT NULL,
	document_id            integer       NOT NULL
		REFERENCES documents (id) ON DELETE CASCADE ON UPDATE CASCADE,
	warehouse_id           integer       NOT NULL
		REFERENCES wh_warehouses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	towarehouse_id         integer       DEFAULT NULL
		REFERENCES wh_warehouses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	wdreference            integer       DEFAULT NULL
		REFERENCES documents (id) ON DELETE RESTRICT ON UPDATE CASCADE, --reference to warehouse documents
	fdreference            integer       DEFAULT NULL
		REFERENCES documents (id) ON DELETE RESTRICT ON UPDATE CASCADE, --reference to finance documents
	pdreference            integer       DEFAULT NULL
        CONSTRAINT wh_documents_pdreference_fkey REFERENCES documents (id) ON DELETE SET NULL ON UPDATE CASCADE, --reference to protocol documents
	recipt_date            integer       DEFAULT NULL,
	spec_number            varchar(100)  DEFAULT NULL,
	spec_date              integer       DEFAULT NULL,
    iw_filled              smallint      DEFAULT NULL,
    iw_zerostates          smallint      DEFAULT NULL,
    PRIMARY KEY (id)
);
/* ---------------------------------------------------
 Structure of table "wh_products_transactions"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_transactions_id_seq;
CREATE SEQUENCE wh_products_transactions_id_seq;
DROP TABLE IF EXISTS wh_products_transactions CASCADE;
CREATE TABLE wh_products_transactions (
	id                     integer       DEFAULT nextval('wh_products_transactions_id_seq'::text) NOT NULL,
	warehouse_id           integer       NOT NULL
		REFERENCES wh_warehouses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	document_id            integer       NOT NULL
		REFERENCES documents (id) ON DELETE CASCADE ON UPDATE CASCADE,
	product_id             integer       NOT NULL
		REFERENCES wh_products (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	transdate              integer       NOT NULL, -- data transakcji pochodzi z daty zatwierdzenia dokumntu
	in_unit_value          numeric(31,12) NOT NULL,
	in_units               numeric(21,6) NOT NULL,
	in_total_value         numeric(21,2) NOT NULL,
	out_unit_value         numeric(31,12) NOT NULL,
	out_units              numeric(21,6) NOT NULL,
	out_total_value        numeric(21,2) NOT NULL,
	balance_units          numeric(21,6) NOT NULL,
	balance_total_value    numeric(21,2) NOT NULL,
	remained_units         numeric(21,6) DEFAULT NULL,
	trans_conflict         smallint      DEFAULT 0, -- 0=no conflict, 1=conflict
	trans_reference        integer       DEFAULT NULL
		REFERENCES wh_products_transactions (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    sale_unit_value        numeric(21,2) DEFAULT 0,
    sale_total_value       numeric(21,2) DEFAULT 0,
    approved               smallint      DEFAULT 0, -- 0=not approved, 1=approved
	PRIMARY KEY (id)
);
CREATE INDEX wh_products_transactions_transdate_idx ON wh_products_transactions (transdate);
CREATE INDEX wh_products_transactions_product_id_idx ON wh_products_transactions (product_id);
CREATE INDEX wh_products_transactions_warehouse_id_idx ON wh_products_transactions (warehouse_id);
CREATE INDEX wh_products_transactions_document_id_idx ON wh_products_transactions (document_id);
/* ---------------------------------------------------
 Structure of table "wh_products_items_transactions"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_products_items_transactions_id_seq;
CREATE SEQUENCE wh_products_items_transactions_id_seq;
DROP TABLE IF EXISTS wh_products_items_transactions CASCADE;
CREATE TABLE wh_products_items_transactions (
	id                     integer       DEFAULT nextval('wh_products_items_transactions_id_seq'::text) NOT NULL,
	product_trans_id       integer       NOT NULL
		REFERENCES wh_products_transactions (id) ON DELETE CASCADE ON UPDATE CASCADE,
	product_item_id        integer       NOT NULL
		REFERENCES wh_products_items (id) ON DELETE RESTRICT ON UPDATE CASCADE,
	transdate              integer       NOT NULL, -- transaction date coms from date of document approvemnt
	balance_units          smallint      NOT NULL,
	trans_conflict         smallint      DEFAULT 0, -- 0=no conflict, 1=conflict
	approved               smallint      DEFAULT 0, -- 0=not approved, 1=approved
	PRIMARY KEY (id),
	UNIQUE (product_trans_id, product_item_id)
);
CREATE INDEX wh_products_items_transactions_product_item_id_idx ON wh_products_items_transactions (product_item_id);
/* ---------------------------------------------------
 Structure of table "wh_warehouse_rights"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_warehouse_rights_id_seq;
CREATE SEQUENCE wh_warehouse_rights_id_seq;
DROP TABLE IF EXISTS wh_warehouse_rights CASCADE;
CREATE TABLE wh_warehouse_rights (
	id                     integer      DEFAULT nextval('wh_warehouse_rights_id_seq'::text) NOT NULL,
	user_id                integer      NOT NULL
		REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
	warehouse_id           integer      NOT NULL
		REFERENCES wh_warehouses (id) ON DELETE CASCADE ON UPDATE CASCADE,
	rights  			   integer      NOT NULL DEFAULT 0,
	PRIMARY KEY (id),
	UNIQUE (user_id, warehouse_id)
);
/* ---------------------------------------------------
 Structure of table "wh_iw_products_transactions"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_iw_products_transactions_id_seq;
CREATE SEQUENCE wh_iw_products_transactions_id_seq;
DROP TABLE IF EXISTS wh_iw_products_transactions CASCADE;
CREATE TABLE wh_iw_products_transactions (
    id                     integer       DEFAULT nextval('wh_iw_products_transactions_id_seq'::text) NOT NULL,
    warehouse_id           integer       NOT NULL
      REFERENCES wh_warehouses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    document_id            integer       NOT NULL
      REFERENCES documents (id) ON DELETE CASCADE ON UPDATE CASCADE,
    product_id             integer       NOT NULL
      REFERENCES wh_products (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    current_units          numeric(21,6) DEFAULT NULL,
    sheet_units            numeric(21,6) DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE (warehouse_id, document_id, product_id)
);
/* ---------------------------------------------------
 Structure of table "wh_iw_products_items_transactions"
------------------------------------------------------*/
DROP SEQUENCE IF EXISTS wh_iw_products_items_transactions_id_seq;
CREATE SEQUENCE wh_iw_products_items_transactions_id_seq;
DROP TABLE IF EXISTS wh_iw_products_items_transactions CASCADE;
CREATE TABLE wh_iw_products_items_transactions (
    id                     integer       DEFAULT nextval('wh_iw_products_items_transactions_id_seq'::text) NOT NULL,
    iw_product_trans_id       integer       NOT NULL
        REFERENCES wh_iw_products_transactions (id) ON DELETE CASCADE ON UPDATE CASCADE,
    product_item_id        integer       NOT NULL
        REFERENCES wh_products_items (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    current_units          smallint      DEFAULT NULL,
    sheet_units            smallint      DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE (iw_product_trans_id, product_item_id)
);
/* ---------------------------------------------------
 Set configuration
------------------------------------------------------*/
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','netdevicelist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy urządzeń sieciowych.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','modellist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy modeli.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','default_taxrate', '23.00','Domyślna wartość podatku',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','default_measure','szt.','Domyślna wartość jednostki miary.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','grouplist_pagelimit','10','Limit wyświetlanych rekordów na jednej stronie listy grup.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','measurelist_pagelimit','10','Limit wyświetlanych rekordów na jednej stronie listy jednostek miar.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','pricelist_pagelimit','10','Limit wyświetlanych rekordów na jednej stronie listy rodzajów cen.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','producerlist_pagelimit','10','Limit wyświetlanych rekordów na jednej stronie listy producentów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','productitemlist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy egzemplarzy produktu.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','productlist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy produktów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','documentlist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy dokumentów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','warehouselist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy magazynów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','template_file','whdocumentprint.html','Plik szablonu wydruków dokumentów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','default_printpage','original,copy','Lista oddzielonych przecinkiem nazw stron wydruku dokumentu. Można użyć ciągi "original", "copy". Domyślnie: "original,copy".',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','hide_ssn','true','Pokazywanie numeru pesel klienta na wydrukach dokumentów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','prefixlist_pagelimit','10','Limit wyświetlanych rekordów na jednej stronie listy prefiksów.',0);
INSERT INTO uiconfig (section, var, value, description, disabled) VALUES ('warehouse','servicelist_pagelimit','100','Limit wyświetlanych rekordów na jednej stronie listy usług.',0);

INSERT INTO dbinfo (keytype, keyvalue) VALUES ('dbversion_LMSWarehousePlugin', '2023011500');
