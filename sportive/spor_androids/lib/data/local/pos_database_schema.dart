class PosDatabaseSchema {
  const PosDatabaseSchema._();

  static const databaseName = 'nova_market_pos.db';
  static const databaseVersion = 1;

  static const createTables = [
    '''
    CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE
    );
    ''',
    '''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      barcode TEXT NOT NULL UNIQUE,
      category_id INTEGER NOT NULL,
      sale_price REAL NOT NULL,
      buy_price REAL NOT NULL,
      stock REAL NOT NULL,
      min_stock REAL NOT NULL,
      product_type TEXT NOT NULL CHECK(product_type IN ('piece', 'kilogram')),
      is_active INTEGER NOT NULL DEFAULT 1,
      is_favorite INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY(category_id) REFERENCES categories(id)
    );
    ''',
    '''
    CREATE TABLE cart_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      product_id INTEGER NOT NULL,
      quantity REAL NOT NULL,
      unit_type TEXT NOT NULL,
      price_snapshot REAL NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY(product_id) REFERENCES products(id)
    );
    ''',
    '''
    CREATE TABLE sales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sale_number TEXT NOT NULL UNIQUE,
      total_amount REAL NOT NULL,
      payment_method TEXT NOT NULL,
      cashier TEXT NOT NULL,
      created_at TEXT NOT NULL
    );
    ''',
    '''
    CREATE TABLE sale_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sale_id INTEGER NOT NULL,
      product_id INTEGER NOT NULL,
      quantity REAL NOT NULL,
      unit_price REAL NOT NULL,
      total_price REAL NOT NULL,
      unit_type TEXT NOT NULL,
      FOREIGN KEY(sale_id) REFERENCES sales(id),
      FOREIGN KEY(product_id) REFERENCES products(id)
    );
    ''',
    '''
    CREATE TABLE stock_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      product_id INTEGER NOT NULL,
      action_type TEXT NOT NULL CHECK(action_type IN ('sale', 'manual_add', 'manual_remove')),
      old_stock REAL NOT NULL,
      new_stock REAL NOT NULL,
      change_amount REAL NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY(product_id) REFERENCES products(id)
    );
    ''',
  ];

  static const createIndexes = [
    'CREATE INDEX idx_products_name ON products(name);',
    'CREATE INDEX idx_products_barcode ON products(barcode);',
    'CREATE INDEX idx_products_category ON products(category_id);',
    'CREATE INDEX idx_sales_created_at ON sales(created_at);',
    'CREATE INDEX idx_sale_items_sale_id ON sale_items(sale_id);',
    'CREATE INDEX idx_stock_logs_product_id ON stock_logs(product_id);',
    'CREATE INDEX idx_stock_logs_created_at ON stock_logs(created_at);',
  ];

  static const seedCategories = [
    "INSERT OR IGNORE INTO categories(id, name) VALUES(1, 'Temel Gida');",
    "INSERT OR IGNORE INTO categories(id, name) VALUES(2, 'Meyve Sebze');",
    "INSERT OR IGNORE INTO categories(id, name) VALUES(3, 'Icecek');",
    "INSERT OR IGNORE INTO categories(id, name) VALUES(4, 'Atistirmalik');",
  ];
}
