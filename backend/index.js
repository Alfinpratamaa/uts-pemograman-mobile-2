require("dotenv").config();
const express = require("express");
const cors = require("cors");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const Database = require("better-sqlite3");
const midtransClient = require("midtrans-client");
const sgMail = require("@sendgrid/mail");
const { S3Client, PutObjectCommand } = require("@aws-sdk/client-s3");
const multer = require("multer");
const { v4: uuidv4 } = require("uuid");
const crypto = require("crypto");

const app = express();
const PORT = process.env.PORT || 5000;
const JWT_SECRET = process.env.JWT_SECRET || "shopking_secret_key_2024";

// Middleware
app.use(cors());
app.use(express.json());

// ============ SENDGRID SETUP ============
sgMail.setApiKey(process.env.SENDGRID_API_KEY);

// ============ MIDTRANS SETUP ============
const snap = new midtransClient.Snap({
  isProduction: false,
  serverKey: process.env.MIDTRANS_SERVER_KEY,
  clientKey: process.env.MIDTRANS_CLIENT_KEY,
});

// ============ S3 SETUP (DigitalOcean Spaces) ============
const s3Client = new S3Client({
  endpoint: process.env.S3_ENDPOINT,
  region: process.env.S3_REGION,
  credentials: {
    accessKeyId: process.env.S3_ACCESS_KEY,
    secretAccessKey: process.env.S3_SECRET_KEY,
  },
  forcePathStyle: false,
});

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 }, // 5MB limit
});

// ============ DATABASE SETUP ============
const db = new Database("shopking.db");

// Create tables
db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    full_name TEXT,
    role TEXT DEFAULT 'user',
    email_verified INTEGER DEFAULT 0,
    verification_token TEXT,
    reset_token TEXT,
    reset_token_expires DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
  );

  CREATE TABLE IF NOT EXISTS products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    description TEXT,
    price REAL NOT NULL,
    image_url TEXT,
    category_id INTEGER REFERENCES categories(id),
    stock INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS wishlists (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER REFERENCES users(id),
    product_id INTEGER REFERENCES products(id),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id)
  );

  CREATE TABLE IF NOT EXISTS orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER REFERENCES users(id),
    total_amount REAL NOT NULL,
    status TEXT DEFAULT 'pending',
    payment_status TEXT DEFAULT 'unpaid',
    payment_token TEXT,
    payment_url TEXT,
    midtrans_order_id TEXT,
    shipping_address TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER REFERENCES orders(id),
    product_id INTEGER REFERENCES products(id),
    quantity INTEGER NOT NULL,
    price REAL NOT NULL
  );
`);

// Add new columns if they don't exist
try {
  db.exec(`ALTER TABLE users ADD COLUMN email_verified INTEGER DEFAULT 0`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE users ADD COLUMN verification_token TEXT`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE users ADD COLUMN reset_token TEXT`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE users ADD COLUMN reset_token_expires DATETIME`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE orders ADD COLUMN payment_status TEXT DEFAULT 'unpaid'`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE orders ADD COLUMN payment_token TEXT`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE orders ADD COLUMN payment_url TEXT`);
} catch (e) {}
try {
  db.exec(`ALTER TABLE orders ADD COLUMN midtrans_order_id TEXT`);
} catch (e) {}

// Seed default categories if empty
const categoryCount = db
  .prepare("SELECT COUNT(*) as count FROM categories")
  .get();
if (categoryCount.count === 0) {
  const insertCategory = db.prepare("INSERT INTO categories (name) VALUES (?)");
  ["Electronics", "Clothing", "Books", "Home & Garden", "Sports"].forEach(
    (cat) => {
      insertCategory.run(cat);
    },
  );
  console.log("✓ Default categories seeded");
}

// Seed users if empty
const userCount = db.prepare("SELECT COUNT(*) as count FROM users").get();
if (userCount.count === 0) {
  const hashedPassword = bcrypt.hashSync("admin123", 10);
  db.prepare(
    "INSERT INTO users (email, password, full_name, role, email_verified) VALUES (?, ?, ?, ?, ?)",
  ).run("admin@shopking.com", hashedPassword, "Admin", "admin", 1);
  console.log("✓ Admin user created (admin@shopking.com / admin123)");

  const customerPassword = bcrypt.hashSync("customer123", 10);
  db.prepare(
    "INSERT INTO users (email, password, full_name, role, email_verified) VALUES (?, ?, ?, ?, ?)",
  ).run("customer@shopking.com", customerPassword, "Customer", "user", 1);
  console.log("✓ Customer user created (customer@shopking.com / customer123)");
}

// Seed sample products if empty
const productCount = db.prepare("SELECT COUNT(*) as count FROM products").get();
if (productCount.count === 0) {
  const insertProduct = db.prepare(`
    INSERT INTO products (title, description, price, image_url, category_id, stock) 
    VALUES (?, ?, ?, ?, ?, ?)
  `);

  const sampleProducts = [
    [
      "iPhone 15 Pro",
      "Latest Apple smartphone with A17 chip",
      999.99,
      "https://picsum.photos/seed/iphone/400/400",
      1,
      50,
    ],
    [
      "Samsung Galaxy S24",
      "Flagship Android phone with AI features",
      899.99,
      "https://picsum.photos/seed/samsung/400/400",
      1,
      45,
    ],
    [
      "MacBook Pro M3",
      "Powerful laptop for professionals",
      1999.99,
      "https://picsum.photos/seed/macbook/400/400",
      1,
      30,
    ],
    [
      "Nike Air Max",
      "Comfortable running shoes",
      129.99,
      "https://picsum.photos/seed/nike/400/400",
      2,
      100,
    ],
    [
      "Adidas Ultraboost",
      "Premium sports footwear",
      149.99,
      "https://picsum.photos/seed/adidas/400/400",
      2,
      80,
    ],
    [
      "Levi's Jeans",
      "Classic denim jeans",
      79.99,
      "https://picsum.photos/seed/levis/400/400",
      2,
      120,
    ],
    [
      "JavaScript: The Good Parts",
      "Essential JS book by Douglas Crockford",
      29.99,
      "https://picsum.photos/seed/jsbook/400/400",
      3,
      200,
    ],
    [
      "Clean Code",
      "A handbook of agile software craftsmanship",
      39.99,
      "https://picsum.photos/seed/cleancode/400/400",
      3,
      150,
    ],
    [
      "Smart LED Lamp",
      "WiFi enabled desk lamp",
      49.99,
      "https://picsum.photos/seed/lamp/400/400",
      4,
      75,
    ],
    [
      "Yoga Mat",
      "Non-slip exercise mat",
      34.99,
      "https://picsum.photos/seed/yogamat/400/400",
      5,
      90,
    ],
  ];

  sampleProducts.forEach((p) => insertProduct.run(...p));
  console.log("✓ Sample products seeded");
}

// ============ HELPER FUNCTIONS ============
async function sendEmail(to, subject, html) {
  try {
    await sgMail.send({
      to,
      from: process.env.SENDGRID_FROM_EMAIL || "noreply@shopking.com",
      subject,
      html,
    });
    return true;
  } catch (error) {
    console.error("Email error:", error);
    return false;
  }
}

// ============ AUTH MIDDLEWARE ============
const authMiddleware = (req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({ error: "No token provided" });
  }

  const token = authHeader.split(" ")[1];
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ error: "Invalid token" });
  }
};

const adminMiddleware = (req, res, next) => {
  if (req.user.role !== "admin") {
    return res.status(403).json({ error: "Admin access required" });
  }
  next();
};

// ============ AUTH ROUTES ============
app.post("/api/auth/register", async (req, res) => {
  try {
    const { email, password, full_name } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: "Email and password required" });
    }

    const existing = db
      .prepare("SELECT id FROM users WHERE email = ?")
      .get(email);
    if (existing) {
      return res.status(400).json({ error: "Email already registered" });
    }

    const hashedPassword = bcrypt.hashSync(password, 10);
    const verificationToken = crypto.randomBytes(32).toString("hex");

    const result = db
      .prepare(
        "INSERT INTO users (email, password, full_name, verification_token) VALUES (?, ?, ?, ?)",
      )
      .run(email, hashedPassword, full_name || "", verificationToken);

    // Send verification email
    const verifyUrl = `${process.env.APP_URL || "http://localhost:3000"}/api/auth/verify-email/${verificationToken}`;
    await sendEmail(
      email,
      "Verify your ShopKing account",
      `
      <h2>Welcome to ShopKing!</h2>
      <p>Please click the link below to verify your email:</p>
      <a href="${verifyUrl}" style="background: #7c3aed; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px;">Verify Email</a>
      <p>Or copy this link: ${verifyUrl}</p>
      <p>This link will expire in 24 hours.</p>
      `,
    );

    const user = db
      .prepare(
        "SELECT id, email, full_name, role, email_verified FROM users WHERE id = ?",
      )
      .get(result.lastInsertRowid);
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: "7d" },
    );

    res.status(201).json({
      user,
      token,
      message:
        "Registration successful. Please check your email to verify your account.",
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get("/api/auth/verify-email/:token", (req, res) => {
  try {
    const { token } = req.params;
    const user = db
      .prepare("SELECT id FROM users WHERE verification_token = ?")
      .get(token);

    if (!user) {
      return res
        .status(400)
        .send("<h2>Invalid or expired verification link</h2>");
    }

    db.prepare(
      "UPDATE users SET email_verified = 1, verification_token = NULL WHERE id = ?",
    ).run(user.id);

    res.send(`
      <html>
        <body style="font-family: sans-serif; text-align: center; padding: 50px;">
          <h2 style="color: #7c3aed;">✓ Email Verified Successfully!</h2>
          <p>You can now close this page and login to ShopKing.</p>
        </body>
      </html>
    `);
  } catch (error) {
    res.status(500).send("<h2>Verification failed</h2>");
  }
});

app.post("/api/auth/forgot-password", async (req, res) => {
  try {
    const { email } = req.body;
    const user = db
      .prepare("SELECT id, email FROM users WHERE email = ?")
      .get(email);

    if (!user) {
      return res.json({ message: "If email exists, reset link will be sent" });
    }

    const resetToken = crypto.randomBytes(32).toString("hex");
    const expires = new Date(Date.now() + 3600000).toISOString(); // 1 hour

    db.prepare(
      "UPDATE users SET reset_token = ?, reset_token_expires = ? WHERE id = ?",
    ).run(resetToken, expires, user.id);

    const resetUrl = `${process.env.FRONTEND_URL || "http://localhost:3000"}/reset-password/${resetToken}`;
    await sendEmail(
      email,
      "Reset your ShopKing password",
      `
      <h2>Password Reset Request</h2>
      <p>Click the link below to reset your password:</p>
      <a href="${resetUrl}" style="background: #7c3aed; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px;">Reset Password</a>
      <p>Or copy this link: ${resetUrl}</p>
      <p>This link will expire in 1 hour.</p>
      <p>If you didn't request this, please ignore this email.</p>
      `,
    );

    res.json({ message: "If email exists, reset link will be sent" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/auth/reset-password", (req, res) => {
  try {
    const { token, password } = req.body;
    const user = db
      .prepare(
        "SELECT id FROM users WHERE reset_token = ? AND reset_token_expires > datetime('now')",
      )
      .get(token);

    if (!user) {
      return res.status(400).json({ error: "Invalid or expired reset token" });
    }

    const hashedPassword = bcrypt.hashSync(password, 10);
    db.prepare(
      "UPDATE users SET password = ?, reset_token = NULL, reset_token_expires = NULL WHERE id = ?",
    ).run(hashedPassword, user.id);

    res.json({ message: "Password reset successful" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/auth/login", (req, res) => {
  try {
    const { email, password } = req.body;

    const user = db.prepare("SELECT * FROM users WHERE email = ?").get(email);
    if (!user) {
      return res.status(401).json({ error: "Invalid email or password" });
    }

    const validPassword = bcrypt.compareSync(password, user.password);
    if (!validPassword) {
      return res.status(401).json({ error: "Invalid email or password" });
    }

    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: "7d" },
    );

    res.json({
      user: {
        id: user.id,
        email: user.email,
        full_name: user.full_name,
        role: user.role,
        email_verified: user.email_verified,
      },
      token,
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/auth/resend-verification", authMiddleware, async (req, res) => {
  try {
    const user = db
      .prepare("SELECT * FROM users WHERE id = ?")
      .get(req.user.id);

    if (user.email_verified) {
      return res.json({ message: "Email already verified" });
    }

    const verificationToken = crypto.randomBytes(32).toString("hex");
    db.prepare("UPDATE users SET verification_token = ? WHERE id = ?").run(
      verificationToken,
      user.id,
    );

    const verifyUrl = `${process.env.APP_URL || "http://localhost:3000"}/api/auth/verify-email/${verificationToken}`;
    await sendEmail(
      user.email,
      "Verify your ShopKing account",
      `
      <h2>Verify Your Email</h2>
      <p>Click the link below to verify your email:</p>
      <a href="${verifyUrl}" style="background: #7c3aed; color: white; padding: 12px 24px; text-decoration: none; border-radius: 8px;">Verify Email</a>
      `,
    );

    res.json({ message: "Verification email sent" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get("/api/auth/profile", authMiddleware, (req, res) => {
  try {
    const user = db
      .prepare(
        "SELECT id, email, full_name, role, email_verified, created_at FROM users WHERE id = ?",
      )
      .get(req.user.id);
    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }
    res.json(user);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ============ CATEGORIES ROUTES ============
app.get("/api/categories", (req, res) => {
  try {
    const categories = db
      .prepare("SELECT * FROM categories ORDER BY name")
      .all();
    res.json(categories);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/categories", authMiddleware, adminMiddleware, (req, res) => {
  try {
    const { name } = req.body;
    if (!name) {
      return res.status(400).json({ error: "Category name required" });
    }

    const result = db
      .prepare("INSERT INTO categories (name) VALUES (?)")
      .run(name);
    const category = db
      .prepare("SELECT * FROM categories WHERE id = ?")
      .get(result.lastInsertRowid);
    res.status(201).json(category);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put("/api/categories/:id", authMiddleware, adminMiddleware, (req, res) => {
  try {
    const { name } = req.body;
    db.prepare("UPDATE categories SET name = ? WHERE id = ?").run(
      name,
      req.params.id,
    );
    const category = db
      .prepare("SELECT * FROM categories WHERE id = ?")
      .get(req.params.id);
    res.json(category);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete(
  "/api/categories/:id",
  authMiddleware,
  adminMiddleware,
  (req, res) => {
    try {
      db.prepare("DELETE FROM categories WHERE id = ?").run(req.params.id);
      res.json({ message: "Category deleted" });
    } catch (error) {
      console.error("Delete category error:", error);
      res.status(500).json({ error: error.message });
    }
  },
);

// ============ PRODUCTS ROUTES ============
app.get("/api/products", (req, res) => {
  try {
    const { category_id, search } = req.query;
    let query = `
      SELECT p.*, c.name as category_name 
      FROM products p 
      LEFT JOIN categories c ON p.category_id = c.id 
      WHERE 1=1
    `;
    const params = [];

    if (category_id) {
      query += " AND p.category_id = ?";
      params.push(category_id);
    }

    if (search) {
      query += " AND (p.title LIKE ? OR p.description LIKE ?)";
      params.push(`%${search}%`, `%${search}%`);
    }

    query += " ORDER BY p.created_at DESC";

    const products = db.prepare(query).all(...params);
    res.json(products);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get("/api/products/:id", (req, res) => {
  try {
    const product = db
      .prepare(
        `
      SELECT p.*, c.name as category_name 
      FROM products p 
      LEFT JOIN categories c ON p.category_id = c.id 
      WHERE p.id = ?
    `,
      )
      .get(req.params.id);

    if (!product) {
      return res.status(404).json({ error: "Product not found" });
    }
    res.json(product);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/products", authMiddleware, adminMiddleware, (req, res) => {
  try {
    const { title, description, price, image_url, category_id, stock } =
      req.body;

    if (!title || !price) {
      return res.status(400).json({ error: "Title and price required" });
    }

    const result = db
      .prepare(
        `
      INSERT INTO products (title, description, price, image_url, category_id, stock) 
      VALUES (?, ?, ?, ?, ?, ?)
    `,
      )
      .run(
        title,
        description || "",
        price,
        image_url || "",
        category_id || null,
        stock || 0,
      );

    const product = db
      .prepare("SELECT * FROM products WHERE id = ?")
      .get(result.lastInsertRowid);
    res.status(201).json(product);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put("/api/products/:id", authMiddleware, adminMiddleware, (req, res) => {
  try {
    const { title, description, price, image_url, category_id, stock } =
      req.body;

    db.prepare(
      `
      UPDATE products 
      SET title = ?, description = ?, price = ?, image_url = ?, category_id = ?, stock = ?
      WHERE id = ?
    `,
    ).run(
      title,
      description,
      price,
      image_url,
      category_id,
      stock,
      req.params.id,
    );

    const product = db
      .prepare("SELECT * FROM products WHERE id = ?")
      .get(req.params.id);
    res.json(product);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete("/api/products/:id", authMiddleware, adminMiddleware, (req, res) => {
  try {
    db.prepare("DELETE FROM products WHERE id = ?").run(req.params.id);
    res.json({ message: "Product deleted" });
  } catch (error) {
    console.error("Delete product error:", error);
    res.status(500).json({ error: error.message });
  }
});

// ============ IMAGE UPLOAD ROUTE ============
app.post(
  "/api/upload",
  authMiddleware,
  adminMiddleware,
  upload.single("image"),
  async (req, res) => {
    try {
      if (!req.file) {
        return res.status(400).json({ error: "No file uploaded" });
      }

      const fileExtension = req.file.originalname.split(".").pop();
      const fileName = `products/${uuidv4()}.${fileExtension}`;

      const command = new PutObjectCommand({
        Bucket: process.env.S3_BUCKET_NAME,
        Key: fileName,
        Body: req.file.buffer,
        ContentType: req.file.mimetype,
        ACL: "public-read",
      });

      await s3Client.send(command);

      const imageUrl = `${process.env.S3_ENDPOINT}/${process.env.S3_BUCKET_NAME}/${fileName}`;
      res.json({ url: imageUrl });
    } catch (error) {
      console.error("Upload error:", error);
      res.status(500).json({ error: "Failed to upload image" });
    }
  },
);

// ============ WISHLIST ROUTES ============
app.get("/api/wishlist", authMiddleware, (req, res) => {
  try {
    const wishlist = db
      .prepare(
        `
      SELECT w.id, w.created_at, p.* 
      FROM wishlists w 
      JOIN products p ON w.product_id = p.id 
      WHERE w.user_id = ?
      ORDER BY w.created_at DESC
    `,
      )
      .all(req.user.id);
    res.json(wishlist);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/wishlist/:productId", authMiddleware, (req, res) => {
  try {
    const productId = req.params.productId;

    const product = db
      .prepare("SELECT id FROM products WHERE id = ?")
      .get(productId);
    if (!product) {
      return res.status(404).json({ error: "Product not found" });
    }

    const existing = db
      .prepare("SELECT id FROM wishlists WHERE user_id = ? AND product_id = ?")
      .get(req.user.id, productId);
    if (existing) {
      return res.status(400).json({ error: "Product already in wishlist" });
    }

    db.prepare("INSERT INTO wishlists (user_id, product_id) VALUES (?, ?)").run(
      req.user.id,
      productId,
    );
    res.status(201).json({ message: "Added to wishlist" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete("/api/wishlist/:productId", authMiddleware, (req, res) => {
  try {
    db.prepare(
      "DELETE FROM wishlists WHERE user_id = ? AND product_id = ?",
    ).run(req.user.id, req.params.productId);
    res.json({ message: "Removed from wishlist" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get("/api/wishlist/check/:productId", authMiddleware, (req, res) => {
  try {
    const item = db
      .prepare("SELECT id FROM wishlists WHERE user_id = ? AND product_id = ?")
      .get(req.user.id, req.params.productId);
    res.json({ inWishlist: !!item });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ============ ORDERS ROUTES ============
app.get("/api/orders", authMiddleware, (req, res) => {
  try {
    const orders = db
      .prepare(
        `
      SELECT * FROM orders 
      WHERE user_id = ? 
      ORDER BY created_at DESC
    `,
      )
      .all(req.user.id);

    const ordersWithItems = orders.map((order) => {
      const items = db
        .prepare(
          `
        SELECT oi.*, p.title, p.image_url 
        FROM order_items oi 
        JOIN products p ON oi.product_id = p.id 
        WHERE oi.order_id = ?
      `,
        )
        .all(order.id);
      return { ...order, items };
    });

    res.json(ordersWithItems);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get("/api/orders/:id", authMiddleware, (req, res) => {
  try {
    const order = db
      .prepare("SELECT * FROM orders WHERE id = ? AND user_id = ?")
      .get(req.params.id, req.user.id);

    if (!order) {
      return res.status(404).json({ error: "Order not found" });
    }

    const items = db
      .prepare(
        `
      SELECT oi.*, p.title, p.image_url, p.description 
      FROM order_items oi 
      JOIN products p ON oi.product_id = p.id 
      WHERE oi.order_id = ?
    `,
      )
      .all(order.id);

    res.json({ ...order, items });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post("/api/orders", authMiddleware, async (req, res) => {
  try {
    const { items, shipping_address } = req.body;

    if (!items || items.length === 0) {
      return res.status(400).json({ error: "Order items required" });
    }

    // Calculate total
    let totalAmount = 0;
    const validatedItems = items.map((item) => {
      const product = db
        .prepare("SELECT id, price, title FROM products WHERE id = ?")
        .get(item.product_id);
      if (!product) {
        throw new Error(`Product ${item.product_id} not found`);
      }
      const itemTotal = product.price * item.quantity;
      totalAmount += itemTotal;
      return { ...item, price: product.price, title: product.title };
    });

    // Create order
    const midtransOrderId = `SHOPKING-${Date.now()}-${req.user.id}`;
    const orderResult = db
      .prepare(
        `
      INSERT INTO orders (user_id, total_amount, shipping_address, midtrans_order_id) 
      VALUES (?, ?, ?, ?)
    `,
      )
      .run(req.user.id, totalAmount, shipping_address || "", midtransOrderId);

    const orderId = orderResult.lastInsertRowid;

    // Create order items
    const insertItem = db.prepare(`
      INSERT INTO order_items (order_id, product_id, quantity, price) 
      VALUES (?, ?, ?, ?)
    `);

    validatedItems.forEach((item) => {
      insertItem.run(orderId, item.product_id, item.quantity, item.price);
    });

    // Create Midtrans transaction
    const user = db
      .prepare("SELECT email, full_name FROM users WHERE id = ?")
      .get(req.user.id);

    const parameter = {
      transaction_details: {
        order_id: midtransOrderId,
        gross_amount: Math.round(totalAmount * 15000), // Convert to IDR (approximate)
      },
      customer_details: {
        email: user.email,
        first_name: user.full_name || "Customer",
      },
      item_details: validatedItems.map((item) => ({
        id: item.product_id.toString(),
        price: Math.round(item.price * 15000),
        quantity: item.quantity,
        name: item.title.substring(0, 50),
      })),
    };

    const transaction = await snap.createTransaction(parameter);

    // Update order with payment info
    db.prepare(
      "UPDATE orders SET payment_token = ?, payment_url = ? WHERE id = ?",
    ).run(transaction.token, transaction.redirect_url, orderId);

    const order = db.prepare("SELECT * FROM orders WHERE id = ?").get(orderId);
    const orderItems = db
      .prepare(
        `
      SELECT oi.*, p.title, p.image_url 
      FROM order_items oi 
      JOIN products p ON oi.product_id = p.id 
      WHERE oi.order_id = ?
    `,
      )
      .all(orderId);

    res.status(201).json({
      ...order,
      items: orderItems,
      payment_token: transaction.token,
      payment_url: transaction.redirect_url,
    });
  } catch (error) {
    console.error("Order error:", error);
    res.status(500).json({ error: error.message });
  }
});

// Midtrans Webhook
app.post("/api/payment/notification", async (req, res) => {
  try {
    const notification = req.body;
    const orderId = notification.order_id;
    const transactionStatus = notification.transaction_status;
    const fraudStatus = notification.fraud_status;

    let paymentStatus = "unpaid";
    let orderStatus = "pending";

    if (transactionStatus === "capture") {
      if (fraudStatus === "challenge") {
        paymentStatus = "challenge";
      } else if (fraudStatus === "accept") {
        paymentStatus = "paid";
        orderStatus = "processing";
      }
    } else if (transactionStatus === "settlement") {
      paymentStatus = "paid";
      orderStatus = "processing";
    } else if (
      transactionStatus === "cancel" ||
      transactionStatus === "deny" ||
      transactionStatus === "expire"
    ) {
      paymentStatus = "failed";
      orderStatus = "cancelled";
    } else if (transactionStatus === "pending") {
      paymentStatus = "pending";
    }

    db.prepare(
      "UPDATE orders SET payment_status = ?, status = ? WHERE midtrans_order_id = ?",
    ).run(paymentStatus, orderStatus, orderId);

    res.json({ status: "OK" });
  } catch (error) {
    console.error("Webhook error:", error);
    res.status(500).json({ error: error.message });
  }
});

// Check payment status
app.get("/api/orders/:id/payment-status", authMiddleware, async (req, res) => {
  try {
    const order = db
      .prepare("SELECT * FROM orders WHERE id = ? AND user_id = ?")
      .get(req.params.id, req.user.id);

    if (!order) {
      return res.status(404).json({ error: "Order not found" });
    }

    if (order.midtrans_order_id) {
      try {
        const status = await snap.transaction.status(order.midtrans_order_id);
        res.json({
          order_id: order.id,
          payment_status: order.payment_status,
          midtrans_status: status,
        });
      } catch (e) {
        res.json({
          order_id: order.id,
          payment_status: order.payment_status,
          midtrans_status: null,
        });
      }
    } else {
      res.json({
        order_id: order.id,
        payment_status: order.payment_status,
      });
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ============ ADMIN - GET ALL ORDERS ============
app.get("/api/admin/orders", authMiddleware, adminMiddleware, (req, res) => {
  try {
    const orders = db
      .prepare(
        `
      SELECT o.*, u.email, u.full_name 
      FROM orders o 
      JOIN users u ON o.user_id = u.id 
      ORDER BY o.created_at DESC
    `,
      )
      .all();

    const ordersWithItems = orders.map((order) => {
      const items = db
        .prepare(
          `
        SELECT oi.*, p.title, p.image_url 
        FROM order_items oi 
        JOIN products p ON oi.product_id = p.id 
        WHERE oi.order_id = ?
      `,
        )
        .all(order.id);
      return { ...order, items };
    });

    res.json(ordersWithItems);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put(
  "/api/admin/orders/:id/status",
  authMiddleware,
  adminMiddleware,
  (req, res) => {
    try {
      const { status } = req.body;
      const validStatuses = [
        "pending",
        "processing",
        "shipped",
        "completed",
        "cancelled",
      ];

      if (!validStatuses.includes(status)) {
        return res.status(400).json({ error: "Invalid status" });
      }

      db.prepare("UPDATE orders SET status = ? WHERE id = ?").run(
        status,
        req.params.id,
      );
      const order = db
        .prepare("SELECT * FROM orders WHERE id = ?")
        .get(req.params.id);
      res.json(order);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },
);

// ============ START SERVER ============
app.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════════════════════════╗
║              ShopKing API Server Running!                  ║
╠════════════════════════════════════════════════════════════╣
║  URL: http://localhost:${PORT}                                ║
║                                                            ║
║  Features:                                                 ║
║  ✓ Authentication (JWT + Email Verification)              ║
║  ✓ Password Reset via Email                               ║
║  ✓ Midtrans Payment Gateway (Sandbox)                     ║
║  ✓ DigitalOcean Spaces Image Upload                       ║
║  ✓ Product & Category Management                          ║
║  ✓ Wishlist & Orders                                      ║
║                                                            ║
║  Default Accounts:                                         ║
║  Admin: admin@shopking.com / admin123                      ║
║  Customer: customer@shopking.com / customer123             ║
╚════════════════════════════════════════════════════════════╝
  `);
});
