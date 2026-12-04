const fs = require('fs');
const path = require('path');

const ROOT_DIR = process.cwd();
const OUTPUT_DIR = path.join(ROOT_DIR, 'ai_study_docs');

// Các pattern file sinh tự động cần loại bỏ (bao gồm cả Dart gen và Protobuf gen)
const IGNORED_FILE_PATTERNS = [
  /\.g\.dart$/,
  /\.freezed\.dart$/,
  /\.gr\.dart$/,
  /\.config\.dart$/,
  /\.mocks\.dart$/,
  /\.gen\.dart$/,
  /\.pb\.dart$/,
  /\.pbenum\.dart$/,
  /\.pbjson\.dart$/,
  /\.pbserver\.dart$/,
];

// Các thư mục sinh tự động hoặc không cần thiết
const IGNORED_DIRS = new Set(['.git', '.dart_tool', 'build', '.g', 'generated']);

// Định nghĩa các nhóm (Block) theo đúng kiến trúc của Repo 2
const FEATURE_GROUPS = [
  {
    fileName: '01_CORE_APP_AND_NETWORK.md',
    title: 'Tầng Ứng Dụng, Điều Hướng, Services & API Requests',
    description: 'Chứa cấu hình ứng dụng (app), định tuyến (routes), các dịch vụ nền tảng (services) và tầng giao tiếp API/mạng (requests).',
    targetPaths: [
      'lib/app',
      'lib/routes',
      'lib/services',
      'lib/requests',
    ],
  },
  {
    fileName: '02_DATA_MODELS.md',
    title: 'Tầng Dữ Liệu & Models (Data Models & DB)',
    description: 'Chứa toàn bộ cấu trúc dữ liệu (models) cho user, comic, novel, news, comment, database (db), version_model và proto.',
    targetPaths: [
      'lib/models',
    ],
  },
  {
    fileName: '03_SHARED_WIDGETS_AND_COMMON.md',
    title: 'UI Dùng Chung & Module Nền Tảng (Widgets, Common, Index)',
    description: 'Các widget giao diện tái sử dụng toàn app (widgets), module dùng chung (modules/common) và trang chủ/điều hướng chính (modules/index).',
    targetPaths: [
      'lib/widgets',
      'lib/modules/common',
      'lib/modules/index',
    ],
  },
  {
    fileName: '04_MODULES_CONTENT_READERS.md',
    title: 'Các Module Nội Dung & Trình Đọc (Novel, Comic, Hitomi, News)',
    description: 'Nhóm nghiệp vụ hiển thị và đọc nội dung chính của ứng dụng: tiểu thuyết (novel), truyện tranh (comic, hitomi) và tin tức (news).',
    targetPaths: [
      'lib/modules/novel',
      'lib/modules/comic',
      'lib/modules/hitomi',
      'lib/modules/news',
    ],
  },
  {
    fileName: '05_MODULES_USER_AND_BOOKSHELF.md',
    title: 'Module Người Dùng & Tủ Sách (User & Bookshelf)',
    description: 'Nhóm nghiệp vụ quản lý tài khoản cá nhân (user) và lưu trữ/theo dõi truyện (bookshelf).',
    targetPaths: [
      'lib/modules/user',
      'lib/modules/bookshelf',
    ],
  },
];

// Kiểm tra file hợp lệ (loại bỏ file ẩn, file gen, và chỉ lấy file code/config quan trọng)
function isValidFile(fileName) {
  if (fileName.startsWith('.')) return false;
  return !IGNORED_FILE_PATTERNS.some((pattern) => pattern.test(fileName));
}

// Quét đệ quy toàn bộ thư mục con sâu bên trong
function collectFiles(dirPath, fileList = []) {
  if (!fs.existsSync(dirPath)) return fileList;

  const stat = fs.statSync(dirPath);
  if (stat.isFile()) {
    if (isValidFile(path.basename(dirPath))) fileList.push(dirPath);
    return fileList;
  }

  const entries = fs.readdirSync(dirPath, { withFileTypes: true });
  // Sắp xếp thư mục trước, file sau
  entries.sort((a, b) => {
    if (a.isDirectory() && !b.isDirectory()) return -1;
    if (!a.isDirectory() && b.isDirectory()) return 1;
    return a.name.localeCompare(b.name);
  });

  for (const entry of entries) {
    if (IGNORED_DIRS.has(entry.name)) continue;

    const fullPath = path.join(dirPath, entry.name);
    if (entry.isDirectory()) {
      collectFiles(fullPath, fileList);
    } else if (entry.isFile() && isValidFile(entry.name)) {
      fileList.push(fullPath);
    }
  }
  return fileList;
}

// Tạo cây thư mục ASCII cho toàn bộ lib/ (bao gồm cả các cấp thư mục con)
function generateProjectTree(dirPath, prefix = '') {
  if (!fs.existsSync(dirPath)) return '';
  const entries = fs.readdirSync(dirPath, { withFileTypes: true })
    .filter((entry) => {
      if (entry.isDirectory()) return !IGNORED_DIRS.has(entry.name);
      return isValidFile(entry.name);
    })
    .sort((a, b) => {
      if (a.isDirectory() && !b.isDirectory()) return -1;
      if (!a.isDirectory() && b.isDirectory()) return 1;
      return a.name.localeCompare(b.name);
    });

  let treeStr = '';
  entries.forEach((entry, index) => {
    const isLast = index === entries.length - 1;
    const connector = isLast ? '└── ' : '├── ';
    treeStr += `${prefix}${connector}${entry.name}${entry.isDirectory() ? '/' : ''}\n`;

    if (entry.isDirectory()) {
      const nextPrefix = prefix + (isLast ? '    ' : '│   ');
      treeStr += generateProjectTree(path.join(dirPath, entry.name), nextPrefix);
    }
  });
  return treeStr;
}

// Phân tích metadata nhanh cho từng file để AI Agent nắm bắt cấu trúc class/dependencies
function extractFileOverview(content, ext) {
  if (ext !== '.dart') return `- **Loại file:** Cấu hình / Tài nguyên (\`${ext || 'text'}\`)`;

  const lines = content.split('\n');
  const imports = [];
  const declarations = [];

  for (const line of lines) {
    const trimmed = line.trim();
    if (trimmed.startsWith('import ')) {
      const match = trimmed.match(/import\s+['"]([^'"]+)['"]/);
      if (match && !match[1].startsWith('package:flutter/') && !match[1].startsWith('dart:')) {
        imports.push(match[1]);
      }
    } else if (/^(abstract\s+)?(class|mixin|enum|extension|typedef)\s+\w+/.test(trimmed)) {
      declarations.push(trimmed.replace(/\{.*$/, '').trim());
    }
  }

  let overview = `- **Số dòng code:** ${lines.length}\n`;
  if (declarations.length > 0) {
    overview += `- **Thành phần chính:** \`${declarations.join('`, `')}\`\n`;
  }
  if (imports.length > 0) {
    overview += `- **Imports nội bộ / package:** ${imports.slice(0, 8).map((i) => `\`${i}\``).join(', ')}${imports.length > 8 ? ' ...' : ''}\n`;
  }
  return overview.trim();
}

// Format nội dung 1 file thành block Markdown chuẩn
function formatFileBlock(fullPath) {
  const relPath = path.relative(ROOT_DIR, fullPath).replace(/\\/g, '/');
  const ext = path.extname(fullPath);
  const lang = ext === '.dart' ? 'dart' : ext === '.yaml' ? 'yaml' : ext === '.proto' ? 'protobuf' : '';
  const content = fs.readFileSync(fullPath, 'utf8');
  const overview = extractFileOverview(content, ext);

  return [
    `### File: \`${relPath}\``,
    `**Overview:**`,
    overview,
    '',
    `\`\`\`${lang}`,
    content.trim(),
    `\`\`\``,
    '',
    '---',
    '',
  ].join('\n');
}

function buildMarkdownDocs() {
  if (!fs.existsSync(OUTPUT_DIR)) {
    fs.mkdirSync(OUTPUT_DIR, { recursive: true });
  } else {
    for (const file of fs.readdirSync(OUTPUT_DIR)) {
      fs.unlinkSync(path.join(OUTPUT_DIR, file));
    }
  }

  const coveredFiles = new Set();

  // 1. Tạo 00_PROJECT_OVERVIEW.md
  let overviewMd = `# Tổng Quan Kiến Trúc Dự Án (Project Overview)\n\n`;
  overviewMd += `> Tài liệu được sinh tự động cho AI Agent nghiên cứu mã nguồn. Chỉ bao gồm \`pubspec.yaml\` và thư mục \`lib/\` (đã loại bỏ các file sinh tự động như \`.g.dart\`, \`.freezed.dart\`, \`.pb.dart\` và các thư mục nền tảng).\n\n`;

  overviewMd += `## 1. Bản Đồ Tài Liệu (Study Guide Index)\n\n`;
  overviewMd += `| Tên File | Phạm Vi Module | Mô Tả Chức Năng |\n`;
  overviewMd += `| :--- | :--- | :--- |\n`;
  overviewMd += `| \`00_PROJECT_OVERVIEW.md\` | \`pubspec.yaml\`, \`lib/main.dart\` | Cấu trúc thư mục toàn dự án, dependencies và điểm khởi chạy |\n`;
  for (const group of FEATURE_GROUPS) {
    overviewMd += `| \`${group.fileName}\` | ${group.targetPaths.map((p) => `\`${p}\``).join(', ')} | ${group.description} |\n`;
  }
  overviewMd += `\n`;

  overviewMd += `## 2. Cây Thư Mục Mã Nguồn (\`lib/\`)\n\n`;
  overviewMd += `\`\`\`text\nproject_root/\n├── pubspec.yaml\n└── lib/\n`;
  overviewMd += generateProjectTree(path.join(ROOT_DIR, 'lib'), '    ');
  overviewMd += `\`\`\`\n\n---\n\n`;

  overviewMd += `## 3. Cấu Hình Dự Án & Điểm Khởi Chạy\n\n`;
  const rootFiles = ['pubspec.yaml', 'lib/main.dart'];
  for (const relFile of rootFiles) {
    const fullPath = path.join(ROOT_DIR, relFile);
    if (fs.existsSync(fullPath)) {
      coveredFiles.add(fullPath);
      overviewMd += formatFileBlock(fullPath);
    }
  }
  fs.writeFileSync(path.join(OUTPUT_DIR, '00_PROJECT_OVERVIEW.md'), overviewMd, 'utf8');
  console.log(`Đã tạo: 00_PROJECT_OVERVIEW.md`);

  // 2. Tạo từng file nhóm module
  for (const group of FEATURE_GROUPS) {
    let groupMd = `# ${group.title}\n\n`;
    groupMd += `**Mô tả:** ${group.description}\n\n`;

    let groupFiles = [];
    for (const targetRelPath of group.targetPaths) {
      const targetFullPath = path.join(ROOT_DIR, targetRelPath);
      groupFiles = groupFiles.concat(collectFiles(targetFullPath));
    }

    groupMd += `## Danh Sách File Trong Nhóm (${groupFiles.length} files)\n\n`;
    for (const f of groupFiles) {
      const rel = path.relative(ROOT_DIR, f).replace(/\\/g, '/');
      groupMd += `- \`${rel}\`\n`;
    }
    groupMd += `\n---\n\n`;

    for (const f of groupFiles) {
      coveredFiles.add(f);
      groupMd += formatFileBlock(f);
    }

    fs.writeFileSync(path.join(OUTPUT_DIR, group.fileName), groupMd, 'utf8');
    console.log(`Đã tạo: ${group.fileName} (${groupFiles.length} files)`);
  }

  // 3. Gom các file phát sinh mới ngoài cấu hình (nếu có)
  const allLibFiles = collectFiles(path.join(ROOT_DIR, 'lib'));
  const uncoveredFiles = allLibFiles.filter((f) => !coveredFiles.has(f));

  if (uncoveredFiles.length > 0) {
    let extraMd = `# Các Module Bổ Sung (Uncategorized Files)\n\n`;
    extraMd += `**Mô tả:** Các file trong \`lib/\` chưa nằm trong danh sách phân nhóm cố định.\n\n---\n\n`;
    for (const f of uncoveredFiles) {
      extraMd += formatFileBlock(f);
    }
    fs.writeFileSync(path.join(OUTPUT_DIR, '99_OTHER_MODULES.md'), extraMd, 'utf8');
    console.log(`Đã tạo: 99_OTHER_MODULES.md (${uncoveredFiles.length} files bổ sung)`);
  }

  console.log(`\nHoàn tất! Toàn bộ tài liệu cho AI Agent đã được lưu tại: ${OUTPUT_DIR}`);
}

buildMarkdownDocs();